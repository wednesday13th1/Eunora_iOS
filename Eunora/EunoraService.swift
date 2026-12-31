import Foundation
import Security
import Observation

nonisolated struct PublicServiceConfiguration: Decodable, Sendable {
    let supabaseURL: String
    let anonKey: String
    let loginDomain: String
}
struct AuthSession: Codable, Sendable {
    var access_token: String
    var refresh_token: String
    var expires_at: Double?
    var user:AuthUser
    struct AuthUser:Codable,Sendable {
        struct Metadata:Codable,Sendable { let age_ok:Bool? }
        let id:String
        let user_metadata:Metadata?
    }
}
struct ServiceFailure: LocalizedError, Sendable {
    let message: String
    var code:String? = nil
    var errorDescription: String? { message }
}

// Read caching is separated from mutations. Only GETs are coalesced; no writes are retried.
nonisolated struct NetworkDiagnostics:Codable,Sendable {
    var physicalRequests=0
    var cacheHits=0
    var coalescedReads=0
    var routes:[String:Int]=[:]
}
actor EunoraService {
    static let shared = EunoraService()
    private let configuration: PublicServiceConfiguration
    private let session: URLSession
    private struct Flight { let id:UUID; let task:Task<Data,Error>; var waiters:Set<UUID> }
    private var inFlight: [String: Flight] = [:]
    private var generation=UUID()
    private var diagnostics=NetworkDiagnostics()
    func diagnosticsSnapshot()->NetworkDiagnostics { diagnostics }
    private var cached: [String: (Date, Data)] = [:]
    init() {
        let url = Bundle.main.url(forResource: "service", withExtension: "json")!
        configuration = try! JSONDecoder().decode(PublicServiceConfiguration.self, from: Data(contentsOf: url))
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.urlCache = nil // private responses must not be persisted in the HTTP cache
        session = URLSession(configuration: config)
    }
    func request(_ path: String, method: String = "GET", body: Data? = nil, token: String? = nil, ttl: TimeInterval = 60) async throws -> Data {
        guard let url = URL(string: configuration.supabaseURL + path) else { throw ServiceFailure(message: "Invalid server address.") }
        // Token is in memory only, and separates anonymous and authenticated response caches.
        let key = path + "|" + (token ?? "visitor")
        if method == "GET" {
            if let (date, data) = cached[key], Date().timeIntervalSince(date) < ttl { diagnostics.cacheHits += 1;return data }
            if var flight = inFlight[key] {
                diagnostics.coalescedReads += 1
                let waiter=UUID(); flight.waiters.insert(waiter); inFlight[key]=flight
                return try await awaitRead(flight,key:key,waiter:waiter,version:generation)
            }
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = body
        request.setValue(configuration.anonKey, forHTTPHeaderField: "apikey")
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("return=representation", forHTTPHeaderField: "Prefer")
        diagnostics.physicalRequests += 1
        let route=method+" "+String(path.split(separator:"?",maxSplits:1).first ?? "")
        diagnostics.routes[route,default:0] += 1
        let session = session
        let task = Task<Data, Error> {
            let (data, response) = try await session.data(for: request)
            guard let response = response as? HTTPURLResponse else { throw ServiceFailure(message: "No response from the server.") }
            guard (200..<300).contains(response.statusCode) else {
                let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
                let message = json?["msg"] as? String ?? json?["message"] as? String ?? json?["error_description"] as? String ?? "Request failed (\(response.statusCode)). Please try again."
                throw ServiceFailure(message:message,code:json?["code"] as? String)
            }
            return data
        }
        if method == "GET" {
            let waiter=UUID()
            let flight=Flight(id:UUID(),task:task,waiters:[waiter])
            inFlight[key]=flight
            return try await awaitRead(flight,key:key,waiter:waiter,version:generation)
        }
        return try await withTaskCancellationHandler {
            let data=try await task.value
            try Task.checkCancellation()
            return data
        } onCancel: { task.cancel() }
    }
    private func awaitRead(_ flight:Flight,key:String,waiter:UUID,version:UUID) async throws -> Data {
        try await withTaskCancellationHandler {
            do {
                let data=try await flight.task.value
                try Task.checkCancellation()
                if generation == version {
                    if cached.count >= 100,let oldest=cached.min(by:{ $0.value.0 < $1.value.0 })?.key { cached[oldest]=nil }
                    cached[key] = (.now,data)
                }
                release(key:key,flightID:flight.id,waiter:waiter)
                return data
            } catch {
                release(key:key,flightID:flight.id,waiter:waiter)
                throw error
            }
        } onCancel: {
            Task { await self.release(key:key,flightID:flight.id,waiter:waiter) }
        }
    }
    private func release(key:String,flightID:UUID,waiter:UUID) {
        guard var current=inFlight[key],current.id == flightID else { return }
        current.waiters.remove(waiter)
        if current.waiters.isEmpty { current.task.cancel(); inFlight[key]=nil }
        else { inFlight[key]=current }
    }
    func invalidate() {
        generation=UUID()
        for flight in inFlight.values { flight.task.cancel() }
        inFlight.removeAll()
        cached.removeAll()
    }
}

enum SessionKeychain {
    private static var query: [String: Any] { [kSecClass as String:kSecClassGenericPassword, kSecAttrService as String:"app.eunora.session", kSecAttrAccount as String:"supabase"] }
    static func load() -> AuthSession? {
        var q = query; q[kSecReturnData as String] = true; q[kSecMatchLimit as String] = kSecMatchLimitOne
        var value: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &value) == errSecSuccess, let data = value as? Data else { return nil }
        return try? JSONDecoder().decode(AuthSession.self, from: data)
    }
    static func save(_ session: AuthSession?) throws {
        guard let session else { SecItemDelete(query as CFDictionary); return }
        let data = try JSONEncoder().encode(session)
        let status = SecItemUpdate(query as CFDictionary, [kSecValueData as String:data] as CFDictionary)
        if status == errSecItemNotFound {
            var q = query; q[kSecValueData as String] = data
            q[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            guard SecItemAdd(q as CFDictionary, nil) == errSecSuccess else { throw ServiceFailure(message: "Could not securely save your login.") }
        } else if status != errSecSuccess { throw ServiceFailure(message: "Could not securely save your login.") }
    }
}

@MainActor @Observable final class AccountStore {
    private(set) var profile: SailorProfile?
    private(set) var session: AuthSession?
    var error: String?
    var busy = false
    private var generation = UUID()
    private var refreshTask: Task<AuthSession, Error>?
    var signedIn: Bool { session?.user.user_metadata?.age_ok == true && profile?.id == session?.user.id && profile != nil }

    func restore() async {
        guard session == nil, let saved = SessionKeychain.load() else { return }
        session = saved
        do {
            let token=try await accessToken()
            let data=try await EunoraService.shared.request("/auth/v1/user",token:token,ttl:0)
            let user=try JSONDecoder().decode(AuthSession.AuthUser.self,from:data)
            try requireAgeConfirmation(user)
            session?.user=user
            try SessionKeychain.save(session)
            try await loadProfile()
        } catch { self.error=error.localizedDescription }
    }
    func accessToken() async throws -> String {
        guard let session else { throw ServiceFailure(message: "Please log in first.") }
        if (session.expires_at ?? 0) > Date().timeIntervalSince1970 + 60 { return session.access_token }
        if let refreshTask { return try await refreshTask.value.access_token }
        let version = generation
        let task = Task<AuthSession, Error> {
            let body = try JSONEncoder().encode(["refresh_token":session.refresh_token])
            let data = try await EunoraService.shared.request("/auth/v1/token?grant_type=refresh_token", method:"POST", body:body)
            return try JSONDecoder().decode(AuthSession.self, from:data)
        }
        refreshTask = task
        do {
            let next = try await task.value
            guard generation == version else { throw CancellationError() }
            try requireAgeConfirmation(next.user)
            try SessionKeychain.save(next); self.session = next; refreshTask = nil
            return next.access_token
        } catch { refreshTask = nil; throw error }
    }
    func signIn(name: String, password: String) async throws {
        busy = true; defer { busy = false }
        let config: PublicServiceConfiguration = BundleData.load("service")
        let value = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let email = value.contains("@") ? value : value.lowercased() + "@" + config.loginDomain
        let body = try JSONEncoder().encode(["email":email,"password":password])
        let data = try await EunoraService.shared.request("/auth/v1/token?grant_type=password", method:"POST", body:body)
        let next = try JSONDecoder().decode(AuthSession.self, from:data)
        try Task.checkCancellation()
        try requireAgeConfirmation(next.user)
        try SessionKeychain.save(next)
        generation = UUID(); profile=nil; session = next
        try await loadProfile()
    }
    func loadProfile() async throws {
        let version = generation
        guard let user=session?.user else { return }
        try requireAgeConfirmation(user)
        let token = try await accessToken()
        let id=user.id
        let data:Data
        do {
            data=try await EunoraService.shared.request("/rest/v1/profiles?id=eq.\(id)&select=id,sailor_name,total_xp,completed_quests,quests_day,destination,voyage_start_xp,sailor_look",token:token,ttl:0)
        } catch let failure as ServiceFailure where failure.code == "42703" || failure.code == "PGRST204" {
            data=try await EunoraService.shared.request("/rest/v1/profiles?id=eq.\(id)&select=id,sailor_name,total_xp,completed_quests,quests_day",token:token,ttl:0)
        }
        let rows = try JSONDecoder().decode([SailorProfile].self, from:data)
        guard generation == version, !Task.isCancelled else { return }
        guard let profile = rows.first else { throw ServiceFailure(message:"No profile found for this account.") }
        self.profile = profile
    }
    private func requireAgeConfirmation(_ user:AuthSession.AuthUser) throws {
        guard user.user_metadata?.age_ok == true else {
            throw ServiceFailure(message:"Please confirm your age on the Eunora website, then log in again.")
        }
    }
    func saveLook(_ look: SailLook) async throws {
        guard let user=session?.user else { throw ServiceFailure(message:"Please log in first.") }
        try requireAgeConfirmation(user)
        let version = generation
        let token = try await accessToken()
        guard let id = session?.user.id else { return }
        let data = try JSONEncoder().encode(["sailor_look":look])
        _ = try await EunoraService.shared.request("/rest/v1/profiles?id=eq.\(id)",method:"PATCH",body:data,token:token)
        guard generation == version else { return }
        await EunoraService.shared.invalidate()
        try await loadProfile()
    }
    func signOut() async {
        let token = session?.access_token
        generation = UUID(); refreshTask?.cancel(); refreshTask = nil
        session = nil; profile = nil
        try? SessionKeychain.save(nil)
        await EunoraService.shared.invalidate()
        if let token { _ = try? await EunoraService.shared.request("/auth/v1/logout",method:"POST",token:token) }
    }
}

import Foundation

struct WebLetter: Codable, Identifiable, Sendable {
    let id: Int
    let name: String
    let preview: String
    let glassColor: String
    let text: String
    var translations:[String:String]? = nil
    var floatDelay:Double? = nil
    static let bundled:[WebLetter] = BundleData.load("letters")
}
struct WebQuest: Codable, Identifiable, Sendable {
    let id: String
    let text: String
    let xp: Int
}
struct QuestCategory: Codable, Identifiable, Sendable {
    let id: String
    let label: String
    let detail: String
    let asset: String
    let quests: [WebQuest]
}
struct NextReward:Decodable { let cost:Int;let label:String;static let all:[NextReward]=BundleData.load("next-rewards") }
struct CatalogItem: Codable, Identifiable, Sendable {
    let id: String
    let label: String
    let cost: Int
}
struct WebDestination: Codable, Identifiable, Sendable {
    let id: String
    let label: String
    let tagline: String
    let asset: String
    let color: String
    let accent: String
}
struct WebCatalog: Codable {
    let categories: [QuestCategory]
    let avatar: [String: [CatalogItem]]
    let decor: [CatalogItem]
    let destinations: [WebDestination]
    static let shared: WebCatalog = BundleData.load("catalog")
}
enum BundleData {
    static func load<T: Decodable>(_ name: String) -> T {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url), let result = try? JSONDecoder().decode(T.self, from: data) else {
            preconditionFailure("Missing or invalid bundled Web data: \(name)")
        }
        return result
    }
}
struct SailLook: Codable, Equatable, Sendable {
    var avatar: [String: String] = ["hat":"sailor", "jacket":"stripes", "accessory":"none", "aura":"sparkle", "companion":"none"]
    var placed: [String] = ["couch", "shelf", "teaset"]
    func validated(using catalog: WebCatalog) -> SailLook {
        var result = SailLook()
        for (category, key) in [("hats","hat"),("jackets","jacket"),("accessories","accessory"),("auras","aura"),("companions","companion")] {
            if let value = avatar[key], catalog.avatar[category]?.contains(where: { $0.id == value }) == true { result.avatar[key] = value }
        }
        result.placed = placed.filter { id in catalog.decor.contains { $0.id == id } }
        return result
    }
}
struct SailorProfile: Decodable, Sendable {
    let id: String
    let sailor_name: String
    let total_xp: Int
    let completed_quests: [String]
    let quests_day: String?
    let destination: String?
    let voyage_start_xp: Int?
    let sailor_look: SailLook?
}
struct CrewRoom: Decodable, Identifiable, Sendable {
    let id: String
    let name: String
    let description: String
    let emoji: String?
    let room_members:[MemberCount]?
    struct MemberCount:Decodable,Sendable { let count:Int }
    var members:Int { room_members?.first?.count ?? 0 }
}
struct CrewMessage: Decodable, Identifiable, Sendable {
    let id: Int
    let body: String
    let created_at: String
    let profiles: Author?
    struct Author: Decodable, Sendable { let sailor_name: String }
}

// Exact UInt32 overflow behavior from dailyQuests.ts (FNV-1a + mulberry32).
enum DailyRotation {
    static func today(_ date: Date = .now) -> String {
        let c = Calendar.current.dateComponents([.year,.month,.day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }
    static func pick(_ pool: [WebQuest], category: String, day: String) -> [WebQuest] {
        guard pool.count >= 3 else { return pool }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: day) else { return [] }
        let dayNumber = Int(floor(date.timeIntervalSince1970 / 86400))
        let rounds = max(1, pool.count / 3)
        let round = Int(floor(Double(dayNumber) / Double(rounds)))
        let position = dayNumber - round * rounds
        var order = Array(shuffle(pool, seed: "\(round):\(category)").prefix(rounds * 3))
        if rounds >= 3 {
            let previous = Array(shuffle(pool, seed: "\(round - 1):\(category)").prefix(rounds * 3))
            let last = Set(previous.suffix(3).map(\.id))
            for i in 0..<3 where last.contains(order[i].id) {
                if let j = (3..<((rounds - 1) * 3)).first(where: { !last.contains(order[$0].id) }) { order.swapAt(i, j) }
            }
        }
        return Array(order[(position * 3)..<(position * 3 + 3)])
    }
    private static func shuffle(_ pool: [WebQuest], seed: String) -> [WebQuest] {
        var state: UInt32 = 2166136261
        for c in seed.utf16 { state = (state ^ UInt32(c)) &* 16777619 }
        var result = pool
        for i in stride(from: result.count - 1, through: 1, by: -1) {
            state = state &+ 0x6D2B79F5
            var t = (state ^ (state >> 15)) &* (1 | state)
            t = (t &+ ((t ^ (t >> 7)) &* (61 | t))) ^ t
            let random = Double(t ^ (t >> 14)) / 4294967296
            result.swapAt(i, Int(floor(random * Double(i + 1))))
        }
        return result
    }
}

// Reserve the same 18 initial rows before the asynchronous server extras arrive.
enum QuestSnapshot {
    static let initial:[(QuestCategory,[WebQuest])] = {
        let day=DailyRotation.today()
        return WebCatalog.shared.categories.map { ($0,DailyRotation.pick($0.quests,category:$0.id,day:day)) }
    }()
}

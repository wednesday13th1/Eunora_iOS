//
//  EunoraApp.swift
//  Eunora
//
//  Created by Kirin Inoue on 2026/09/05.
//

import SwiftUI
import SwiftData

@main
struct EunoraApp: App {
    init() { EunoraTheme.registerFonts() }
    @Environment(\.scenePhase) private var scenePhase
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
        .onChange(of:scenePhase) { _,phase in
            guard phase != .active,ProcessInfo.processInfo.arguments.contains("--export-parity-metrics") else { return }
            Task {
                let metrics=await EunoraService.shared.diagnosticsSnapshot()
                if let data=try? JSONEncoder().encode(metrics),let directory=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask).first {
                    try? data.write(to:directory.appendingPathComponent("eunora-parity-client-metrics.json"),options:.atomic)
                }
            }
        }
    }
}

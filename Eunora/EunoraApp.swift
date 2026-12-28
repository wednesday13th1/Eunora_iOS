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
    }
}

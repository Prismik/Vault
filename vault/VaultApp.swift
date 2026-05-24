//
//  VaultApp.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI
import SwiftData

@main
struct VaultApp: App {
    var container: ModelContainer = {
        let schema = Schema([
            Console.self,
            Game.self,
            Maker.self,
            HardwareRevision.self,
            Publisher.self,
            Peripheral.self,
            Platform.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Unable to create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}

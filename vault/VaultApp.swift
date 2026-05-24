//
//  VaultApp.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI
import SwiftData

extension Schema {
    /// A single source of truth for all persistent model types in the app.
    /// Add any future models here, and they will be automatically registered
    /// and deleted during the clear operation.
    static let allModels: [any PersistentModel.Type] = [
        Console.self,
        Game.self,
        Maker.self,
        HardwareRevision.self,
        Publisher.self,
        Peripheral.self,
        Platform.self
    ]
    
    static var vault: Schema {
        Schema(allModels)
    }
}

@main
struct VaultApp: App {
    var container: ModelContainer = {
        let schema = Schema.vault
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Unable to create ModelContainer: \(error)")
        }
    }()

    init() {
        seedMakers()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
    
    @MainActor
    private func seedMakers() {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Maker>()
        guard let existingCount = try? context.fetchCount(descriptor), existingCount == 0 else { return }
        let defaultMakers = ["Sega", "Nintendo", "Atari", "Sony", "Microsoft", "SNK"]
        for makerName in defaultMakers {
            context.insert(Maker(name: makerName))
        }
        try? context.save()
    }
}

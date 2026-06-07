//
//  VaultApp.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI
import SwiftData

extension Notification.Name {
    static let didEraseDatabase = Notification.Name("didEraseDatabase")
}

extension Schema {
    /// A single source of truth for all persistent model types in the app.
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
    private let storage = LocalStorage()

    init() {
        seedMakers()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onReceive(NotificationCenter.default.publisher(for: .didEraseDatabase)) { _ in
                    // Re-seed default entries in the newly created database container
                    seedMakers()
                }
        }
        .modelContainer(storage.container)
        .environment(storage)
    }

    @MainActor
    private func seedMakers() {
        let context = ModelContext(storage.container)
        let descriptor = FetchDescriptor<Maker>()
        guard let existingCount = try? context.fetchCount(descriptor), existingCount == 0 else { return }
        let defaultMakers = ["Sega", "Nintendo", "Atari", "Sony", "Microsoft", "SNK"]
        for makerName in defaultMakers {
            context.insert(Maker(name: makerName))
        }
        try? context.save()
    }
}

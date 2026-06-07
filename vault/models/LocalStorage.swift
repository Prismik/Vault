//
//  LocalStorage.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-31.
//

import SwiftData
import SwiftUI

@Observable
@MainActor
class LocalStorage {
    private(set) var container: ModelContainer
        
    init() {
        self.container = Self.newModelContainer()
    }
    
    // A centralized factory method to build the base configuration
    private static func newModelContainer() -> ModelContainer {
        let schema = Schema.vault
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Unable to create ModelContainer: \(error)")
        }
    }
    
    func erase() async {
        do {
            try container.erase()
        } catch {
            print("Notice: Underlying store container drop encountered: \(error.localizedDescription)")
        }

        self.container = Self.newModelContainer()
        print("Database Manager completely hot-swapped a healthy container wrapper!")
    }
}

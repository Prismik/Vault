//
//  DatabaseSeeder.swift
//  vault
//

import Foundation
import SwiftData

struct DatabaseSeeder {
    /// An exhaustive historical catalog of makers and their corresponding platforms.
    static let catalog: [String: [String]] = [
        "Nintendo": [
            "NES",
            "SNES",
            "N64",
            "GameCube",
            "Wii",
            "Wii U",
            "Switch",
            "Switch 2",
            "Game Boy",
            "Game Boy Pocket",
            "Game Boy Color",
            "Game Boy Advance",
            "DS",
            "3DS",
            "Virtual Boy"
        ],
        "Sega": [
            "SG-1000",
            "Master System",
            "Genesis / Mega Drive",
            "CD / Mega CD",
            "32X",
            "Saturn",
            "Dreamcast",
            "Game Gear",
            "Nomad"
        ],
        "Sony": [
            "PlayStation",
            "PlayStation 2",
            "PlayStation 3",
            "PlayStation 4",
            "PlayStation 5",
            "PSP",
            "PlayStation Vita"
        ],
        "Microsoft": [
            "Xbox",
            "Xbox 360",
            "Xbox One",
            "Xbox Series X/S"
        ],
        "Atari": [
            "Atari 2600",
            "Atari 5200",
            "Atari 7800",
            "Atari Jaguar",
            "Atari Lynx"
        ],
        "SNK": [
            "Neo Geo AES",
            "Neo Geo MVS",
            "Neo Geo CD",
            "Neo Geo Pocket",
            "Neo Geo Pocket Color"
        ],
        "NEC": [
            "TurboGrafx-16",
            "TurboExpress",
            "SuperGrafx",
            "PC-FX"
        ],
        "Coleco": [
            "ColecoVision"
        ],
        "Mattel": [
            "Intellivision"
        ],
        "Panasonic": [
            "3DO Interactive Multiplayer"
        ],
        "Bandai": [
            "WonderSwan",
            "WonderSwan Color"
        ]
    ]

    @MainActor
    static func seed(context: ModelContext) {
        // Prevent duplicate seeding by verifying if makers already exist in the persistent store
        let descriptor = FetchDescriptor<Maker>()
        guard let count = try? context.fetchCount(descriptor), count == 0 else {
            return
        }

        for (makerName, platformNames) in catalog {
            let maker = Maker(name: makerName)
            context.insert(maker)
            
            for platformName in platformNames {
                let platform = Platform(name: platformName)
                context.insert(platform)
                platform.maker = maker // Establishes relationships automatically
            }
        }
        
        do {
            try context.save()
            print("Successfully seeded an exhaustive list of makers and platforms.")
        } catch {
            print("Failed to save seeded data: \(error)")
        }
    }
}

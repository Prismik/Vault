//
//  Peripheral.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData

enum PeripheralType: String, Codable {
    case controller = "Controller"
    case memoryCard = "Memory Card"
    case audioVideo = "Audio/Video"
    case accessory = "Accessory"
}

@Model final class Peripheral {
    var id: UUID = UUID()
    var name: String
    var type: PeripheralType
    var condition: Completeness
    var colorVariant: String?
    var serialNumber: String?

    weak var maker: Maker?
    weak var platform: Platform?

    init(name: String, type: PeripheralType, condition: Completeness, colorVariant: String? = nil, serialNumber: String? =
nil) {
        self.name = name
        self.type = type
        self.condition = condition
        self.colorVariant = colorVariant
        self.serialNumber = serialNumber
    }
}

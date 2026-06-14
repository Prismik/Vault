//
//  Peripheral.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData
import SwiftUI

enum PeripheralType: String, Codable, CaseIterable, Identifiable {
    case controller = "Controller"
    case memoryCard = "Memory Card"
    case audioVideo = "Audio/Video"
    case accessory = "Accessory"
    
    var id: String { self.rawValue }
}

@Model final class Peripheral {
    var id: UUID = UUID()
    var name: String
    var type: PeripheralType
    var condition: Completeness
    var colorVariant: String?
    var serialNumber: String?
    var isForSale: Bool

    weak var maker: Maker?
    weak var platform: Platform?

    init(name: String, type: PeripheralType, condition: Completeness, colorVariant: String? = nil, serialNumber: String? = nil, isForSale: Bool = false) {
        self.name = name
        self.type = type
        self.condition = condition
        self.colorVariant = colorVariant
        self.serialNumber = serialNumber
        self.isForSale = isForSale
    }
}

//
//  Platform.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData
          
@Model final class Platform {
    var id: UUID = UUID()
    var name: String
    weak var maker: Maker?
          
    @Relationship(deleteRule: .cascade, inverse: \Console.platform)
    var instances: [Console] = []

    @Relationship(deleteRule: .nullify, inverse: \Peripheral.platform)
    var compatiblePeripherals: [Peripheral] = []
          
    init(id: UUID = UUID(), name: String, instances: [Console] = [], compatiblePeripherals: [Peripheral] = []) {
        self.id = id
        self.name = name
        self.instances = instances
        self.compatiblePeripherals = compatiblePeripherals
    }          
}

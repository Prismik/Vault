//
//  Maker.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData

@Model
final class Maker {
    var id: UUID = UUID()

    @Attribute(.unique)
    var name: String
    
    @Relationship(deleteRule: .nullify, inverse: \Platform.maker)
    var platforms: [Platform] = []
    
    init(name: String) {
        self.name = name
    }
}

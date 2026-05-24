//
//  Maker.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData

@Model final class Maker {
    var id: UUID = UUID()
    var name: String
    
    @Relationship(deleteRule: .nullify, inverse: \Console.maker)
    var consoles: [Console]
    
    init(name: String) {
        self.name = name
        self.consoles = []
    }
}

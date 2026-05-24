//
//  Publisher.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData

@Model final class Publisher {
    var id: UUID = UUID()
    var name: String
    
    @Relationship(deleteRule: .nullify, inverse: \Game.publisher)
    var games: [Game]
    
    init(name: String) {
        self.name = name
        self.games = []
    }
}

//
//  Game.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData



@Model final class Game {
    var id: UUID = UUID()
    var title: String
    var condition: Completeness
    var purchasePrice: Double?
    
    weak var console: Console?
    weak var publisher: Publisher?
    
    init(title: String, condition: Completeness, purchasePrice: Double? = nil, console: Console? = nil, publisher: Publisher? = nil) {
        self.title = title
        self.condition = condition
        self.purchasePrice = purchasePrice
        self.console = console
        self.publisher = publisher
    }
}

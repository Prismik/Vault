//
//  Game.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData
import SwiftUI

@Model final class Game {
    var id: UUID = UUID()
    var name: String
    var condition: Completeness
    var purchasePrice: Double?
    var isForSale: Bool
    var status: CollectionStatus = CollectionStatus.owned
    
    weak var console: Console?
    weak var publisher: Publisher?
    
    init(name: String, condition: Completeness, purchasePrice: Double? = nil, console: Console? = nil, publisher: Publisher? = nil, isForSale: Bool = false, status: CollectionStatus = .owned) {
        self.name = name
        self.condition = condition
        self.purchasePrice = purchasePrice
        self.console = console
        self.publisher = publisher
        self.isForSale = isForSale
        self.status = status
    }
}

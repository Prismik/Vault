//
//  CollectionStatus.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-06-07.
//

import Foundation

enum CollectionStatus: String, Codable, CaseIterable, Identifiable {
    case owned = "Owned"
    case wishlist = "Wishlist"
    
    var id: String { self.rawValue }
}

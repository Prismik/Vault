//
//  Condition.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

enum Completeness: String, Codable, CaseIterable, Identifiable {
    case loose = "Loose"
    case cib = "CIB"
    case sealed = "Sealed"
    
    var id: String { self.rawValue }
}

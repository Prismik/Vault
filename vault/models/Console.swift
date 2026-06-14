//
//  Console.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData
import SwiftUI

enum Region: String, Codable, CaseIterable, Identifiable {
    case ntscU = "NTSC-U"
    case ntscJ = "NTSC-J"
    case pal = "PAL"
    
    var id: String { self.rawValue }
}

@Model final class Console {
    var id: UUID = UUID()
    var name: String
    var region: Region
    var serialNumber: String?
    var isForSale: Bool
    var status: CollectionStatus = CollectionStatus.owned
    
    weak var platform: Platform?
    weak var maker: Maker?

    @Relationship(deleteRule: .cascade, inverse: \HardwareRevision.console)
    var revisions: [HardwareRevision] = []
    
    init(name: String, region: Region, serialNumber: String? = nil, isForSale: Bool = false, status: CollectionStatus = .owned) {
        self.name = name
        self.region = region
        self.serialNumber = serialNumber
        self.isForSale = isForSale
        self.status = status
        self.revisions = []
    }
}

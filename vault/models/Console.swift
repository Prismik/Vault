//
//  Console.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData

enum Region: String, Codable {
    case ntscU = "NTSC-U"
    case ntscJ = "NTSC-J"
    case pal = "PAL"
}

@Model final class Console {
    var id: UUID = UUID()
    var name: String
    var region: Region
    var serialNumber: String?
    
    weak var platform: Platform?
    weak var maker: Maker?

    @Relationship(deleteRule: .cascade, inverse: \HardwareRevision.console)
    var revisions: [HardwareRevision] = []
    
    init(name: String, region: Region, serialNumber: String? = nil) {
        self.name = name
        self.region = region
        self.serialNumber = serialNumber
        self.revisions = []
    }
}

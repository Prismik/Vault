//
//  HardwareRevision.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import Foundation
import SwiftData

@Model final class HardwareRevision {
    var id: UUID = UUID()
    var revisionCode: String
    
    weak var console: Console?
    
    init(revisionCode: String) {
        self.revisionCode = revisionCode
    }
}

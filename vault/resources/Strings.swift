//
//  Strings.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-31.
//

import Foundation
import SwiftUI

protocol LocalizableStringKey: RawRepresentable where RawValue == String {
    var localized: LocalizedStringResource { get }
}

extension LocalizableStringKey {
    var localized: LocalizedStringResource {
        LocalizedStringResource(String.LocalizationValue(self.rawValue))
    }
}

enum Strings {
    enum Actions: String, LocalizableStringKey {
        case add = "actions.add"
        case cancel = "actions.cancel"
        case save = "actions.save"
        case edit = "actions.edit"
        case delete = "actions.delete"
    }

    enum Main: String, LocalizableStringKey {
        case hardware = "main.modules.hardware"
        case software = "main.modules.software"
        case peripheral = "main.modules.peripheral"
        case directory = "main.modules.directory"
    }
    
    enum Directory: String, LocalizableStringKey {
        case dataManagementHeader = "directory.dataManagement.header"
        case dataManagementFooter = "directory.dataManagement.footer"
        case dataManagementClearAll = "directory.dataManagement.clearAll"
    }
}

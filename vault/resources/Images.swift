//
//  Images.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-31.
//

import SwiftUI

enum Images {
    case cpu
    case disc
    case controller
    case folderGear
    case trash
    case pencil

    enum Source {
        case system(String)
        case custom(String)
    }
    
    var source: Source {
        switch self {
        case .cpu: return .system("cpu")
        case .disc: return .system("opticaldisc")
        case .controller: return .system("gamecontroller")
        case .folderGear: return .system("folder.badge.gearshape")
        case .trash: return .system("trash")
        case .pencil: return .system("pencil")
        }
    }
}

extension View {
    @ViewBuilder
    func label(_ titleKey: LocalizedStringResource, icon: Images) -> some View {
        switch icon.source {
        case .system(let name):
            Label(titleKey, systemImage: name)
        case .custom(let name):
            Label(titleKey, image: name)
        }
    }
}

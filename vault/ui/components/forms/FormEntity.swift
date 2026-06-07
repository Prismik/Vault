//
//  FormEntity.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-06-07.
//

import Foundation
import SwiftData
import SwiftUI

protocol FormEntity: PersistentModel, Observable {
    /// The user-friendly singular name of this entity (e.g., "Console", "Game").
    static var entityName: String { get }
    
    var name: String { get set }
    
    associatedtype FormFields: View
    
    @ViewBuilder @MainActor func makeFormFields() -> FormFields
    
    /// Instantiates a clean, default instance of the model for creation forms.
    @MainActor static func createDefault() -> Self
}

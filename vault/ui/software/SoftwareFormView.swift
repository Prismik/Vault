//
//  SoftwareFormView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-06-07.
//

import SwiftData
import SwiftUI

// MARK: - FormEntity Conformance
extension Game: FormEntity {
    static var entityName: String { "Game" }

    static func createDefault() -> Self {
        // Fallback to whichever default completeness you have, assuming `.loose` as a safe default
        Self.init(name: "", condition: .loose)
    }
    
    @ViewBuilder
    func makeFormFields() -> some View {
        GameFormFieldsView(game: self)
    }
}

// MARK: - Game Custom Form Fields View
struct GameFormFieldsView: View {
    @Bindable var game: Game
    
    @Query(sort: \Console.name) private var consoles: [Console]
    @Query(sort: \Publisher.name) private var publishers: [Publisher]
    
    var body: some View {
        // Section 0: Acquisition Status
        Section(header: Text("Collection Status")) {
            Picker("Status", selection: $game.status) {
                ForEach(CollectionStatus.allCases) { status in
                    Text(status.rawValue).tag(status)
                }
            }
            .pickerStyle(.segmented)
        }

        Section(header: Text("Relationships")) {
            Picker("Console", selection: $game.console) {
                Text("None").tag(nil as Console?)
                ForEach(consoles) { console in
                    Text(console.name).tag(console as Console?)
                }
            }
            .pickerStyle(.navigationLink)
            
            Picker("Publisher", selection: $game.publisher) {
                Text("None").tag(nil as Publisher?)
                ForEach(publishers) { publisher in
                    Text(publisher.name).tag(publisher as Publisher?)
                }
            }
            .pickerStyle(.navigationLink)
        }
        
        Section(header: Text("Details")) {
            Picker("Condition", selection: $game.condition) {
                ForEach(Completeness.allCases) { completeness in
                    Text(completeness.rawValue.capitalized).tag(completeness)
                }
            }
            .pickerStyle(.menu)
            
            if game.status == .owned {
                TextField("Purchase Price", value: $game.purchasePrice, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                    .keyboardType(.decimalPad)
            }
        }
        
        // Section 3: Sale Status (Only relevant for owned games)
        if game.status == .owned {
            Section(header: Text("Listing Status")) {
                Toggle("For Sale", isOn: $game.isForSale)
            }
        }
    }
}

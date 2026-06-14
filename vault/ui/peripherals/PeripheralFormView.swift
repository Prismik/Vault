//
//  PeripheralFormView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-06-14.
//

import SwiftUI
import SwiftData

extension Peripheral: FormEntity {
    static var entityName: String { "Peripheral" }

    static func createDefault() -> Self {
        Self.init(name: "", type: .controller, condition: .loose)
    }
    
    @ViewBuilder
    func makeFormFields() -> some View {
        PeripheralFormFieldsView(peripheral: self)
    }
}

struct PeripheralFormFieldsView: View {
    @Bindable var peripheral: Peripheral
    
    @Query(sort: \Maker.name) private var makers: [Maker]
    @Query(sort: \Platform.name) private var platforms: [Platform]
    
    var body: some View {
        Section(header: Text("Relationships")) {
            Picker("Manufacturer", selection: $peripheral.maker) {
                Text("None").tag(nil as Maker?)
                ForEach(makers) { maker in
                    Text(maker.name).tag(maker as Maker?)
                }
            }
            .pickerStyle(.navigationLink)
            
            Picker("Platform Compatibility", selection: $peripheral.platform) {
                Text("None").tag(nil as Platform?)
                ForEach(platforms) { platform in
                    Text(platform.name).tag(platform as Platform?)
                }
            }
            .pickerStyle(.navigationLink)
        }
        
        Section(header: Text("Details")) {
            Picker("Type", selection: $peripheral.type) {
                ForEach(PeripheralType.allCases) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.navigationLink)
            
            Picker("Condition", selection: $peripheral.condition) {
                ForEach(Completeness.allCases, id: \.self) { completeness in
                    Text(completeness.rawValue.capitalized).tag(completeness)
                }
            }
            .pickerStyle(.menu)
            
            TextField("Color Variant", text: Binding(
                get: { peripheral.colorVariant ?? "" },
                set: { peripheral.colorVariant = $0.isEmpty ? nil : $0 }
            ))
            
            TextField("Serial Number", text: Binding(
                get: { peripheral.serialNumber ?? "" },
                set: { peripheral.serialNumber = $0.isEmpty ? nil : $0 }
            ))
            .autocorrectionDisabled()
        }
        
        Section(header: Text("Listing Status")) {
            Toggle("For Sale", isOn: $peripheral.isForSale)
        }
    }
}

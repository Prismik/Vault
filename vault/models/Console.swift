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

// MARK: - FormEntity Conformance
extension Console: FormEntity {
    static var entityName: String { "Console" }

    static func createDefault() -> Self { Self.init(name: "", region: Region.ntscU) }
    
    @ViewBuilder
    func makeFormFields() -> some View {
        ConsoleFormFieldsView(console: self)
    }
}

// MARK: - Console Custom Form Fields View
struct ConsoleFormFieldsView: View {
    @Bindable var console: Console
    
    // Query available makers and platforms from SwiftData
    @Query(sort: \Maker.name) private var makers: [Maker]
    @Query(sort: \Platform.name) private var platforms: [Platform]
    
    var body: some View {
        // Section 1: Manufacturer & Platform Relationships
        Section(header: Text("Relationships")) {
            Picker("Manufacturer", selection: $console.maker) {
                Text("None").tag(nil as Maker?)
                ForEach(makers) { maker in
                    Text(maker.name).tag(maker as Maker?)
                }
            }
            .pickerStyle(.navigationLink)
            
            Picker("Platform", selection: $console.platform) {
                Text("None").tag(nil as Platform?)
                ForEach(platforms) { platform in
                    Text(platform.name).tag(platform as Platform?)
                }
            }
            .pickerStyle(.navigationLink)
        }
        
        // Section 2: Region Selection
        Section(header: Text("System Specifications")) {
            Picker("Region", selection: Binding(
                get: { console.region },
                set: { console.region = $0 }
            )) {
                ForEach(Region.allCases) { region in
                    Text(region.rawValue).tag(region)
                }
            }
            .pickerStyle(.navigationLink)
        }
        
        // Section 3: Hardware Identifiers
        Section(header: Text("Unique Identifiers")) {
            TextField("Serial Number", text: Binding(
                get: { console.serialNumber ?? "" },
                set: { console.serialNumber = $0.isEmpty ? nil : $0 }
            ))
            .autocorrectionDisabled()
        }
    }
}

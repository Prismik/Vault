//
//  HardwareFormView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI
import SwiftData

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
    @Environment(\.modelContext) private var modelContext
    
    // Query available makers from SwiftData
    @Query(sort: \Maker.name) private var makers: [Maker]
    
    // Local state to draft the platform/model name without triggering database writes on every keystroke
    @State private var platformName: String = ""
    @FocusState private var isPlatformFocused: Bool
    
    /// Resolves the entered text into an existing Platform, or prepares a new one if it doesn't exist yet.
    private func updatePlatform() {
        let cleanName = platformName.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanName.isEmpty {
            console.platform = nil
        } else {
            // Try to find an existing platform with this name
            let descriptor = FetchDescriptor<Platform>()
            let allPlatforms = (try? modelContext.fetch(descriptor)) ?? []
            let matchedPlatform = allPlatforms.first {
                $0.name.localizedCaseInsensitiveCompare(cleanName) == .orderedSame
            }
            
            if let existing = matchedPlatform {
                console.platform = existing
            } else {
                // Create a new platform and link it.
                // SwiftData automatically inserts newPlatform into the modelContext when console is saved.
                let newPlatform = Platform(name: cleanName)
                console.platform = newPlatform
            }
            
            // Keep the manufacturer/maker sync'd up with the platform's maker if present
            if let maker = console.maker {
                console.platform?.maker = maker
            }
        }
    }
    
    var body: some View {
        Group {
            // Section 0: Acquisition Status
            Section(header: Text("Collection Status")) {
                Picker("Status", selection: $console.status) {
                    ForEach(CollectionStatus.allCases) { status in
                        Text(status.rawValue).tag(status)
                    }
                }
                .pickerStyle(.segmented)
            }

            // Section 1: Manufacturer & Platform Relationships
            Section(header: Text("Relationships")) {
                Picker("Manufacturer", selection: $console.maker) {
                    Text("None").tag(nil as Maker?)
                    ForEach(makers) { maker in
                        Text(maker.name).tag(maker as Maker?)
                    }
                }
                .pickerStyle(.navigationLink)
                
                // Text field bound to local State instead of direct SwiftData mutation
                TextField("Platform / Model (e.g., NES, Genesis)", text: $platformName)
                    .autocorrectionDisabled()
                    .focused($isPlatformFocused)
                    .onSubmit {
                        updatePlatform()
                    }
                    .onChange(of: isPlatformFocused) { _, isFocused in
                        // Update relationship when editing ends (focus lost)
                        if !isFocused {
                            updatePlatform()
                        }
                    }
            }
            
            // Section 2: Region Selection
            Section(header: Text("System Specifications")) {
                Picker("Region", selection: $console.region) {
                    ForEach(Region.allCases) { region in
                        Text(region.rawValue).tag(region)
                    }
                }
                .pickerStyle(.menu)
            }
            
            // Section 3: Hardware Identifiers (Only relevant for owned consoles)
            if console.status == .owned {
                Section(header: Text("Unique Identifiers")) {
                    TextField("Serial Number", text: Binding(
                        get: { console.serialNumber ?? "" },
                        set: { console.serialNumber = $0.isEmpty ? nil : $0 }
                    ))
                    .autocorrectionDisabled()
                }
            }

            // Section 4: Sale Status (Only relevant for owned consoles)
            if console.status == .owned {
                Section(header: Text("Listing Status")) {
                    Toggle("For Sale", isOn: $console.isForSale)
                }
            }
        }
        .onAppear {
            platformName = console.platform?.name ?? ""
        }
        .onChange(of: console.maker) { _, newMaker in
            if let newMaker {
                console.platform?.maker = newMaker
            }
        }
    }
}

#Preview {
    ConsoleFormFieldsView(console: Console(name: "New console", region: .ntscU))
}

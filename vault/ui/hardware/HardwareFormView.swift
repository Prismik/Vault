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
    
    // Query available platforms for suggestions
    @Query(sort: \Platform.name) private var allPlatforms: [Platform]
    
    // Local state to draft the platform/model name without triggering database writes on every keystroke
    @State private var platformName: String = ""
    @FocusState private var isPlatformFocused: Bool
    
    /// Platforms that match the current input for suggestions
    private var suggestedPlatforms: [Platform] {
        let cleanName = platformName.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanName.isEmpty { return [] }
        
        let filtered = allPlatforms.filter { platform in
            platform.name.localizedCaseInsensitiveContains(cleanName) &&
            platform.name.localizedCaseInsensitiveCompare(cleanName) != .orderedSame
        }
        
        // If a maker is selected, prioritize or filter by that maker
        if let maker = console.maker {
            let makerPlatforms = filtered.filter { $0.maker?.id == maker.id }
            return makerPlatforms.isEmpty ? filtered : makerPlatforms
        }
        
        return filtered
    }
    
    /// Resolves the entered text into an existing Platform, or prepares a new one if it doesn't exist yet.
    private func updatePlatform() {
        let cleanName = platformName.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanName.isEmpty {
            console.platform = nil
        } else {
            // Try to find an existing platform with this name
            let matchedPlatform = allPlatforms.first {
                $0.name.localizedCaseInsensitiveCompare(cleanName) == .orderedSame
            }
            
            if let existing = matchedPlatform {
                console.platform = existing
                
                // If we found an existing platform and it has a maker, update the console's maker if it's nil
                if console.maker == nil, let platformMaker = existing.maker {
                    console.maker = platformMaker
                }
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
                Picker("Platform / Model", selection: $console.platform) {
                    Text("None").tag(nil as Platform?)
                    ForEach(allPlatforms.filter({ $0.maker == $console.maker.wrappedValue })) { platform in
                        PlatformView(platform: platform)
                    }
                }
                .pickerStyle(.navigationLink)

                if isPlatformFocused && !suggestedPlatforms.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(suggestedPlatforms) { platform in
                                Button {
                                    platformName = platform.name
                                    updatePlatform()
                                    isPlatformFocused = false
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(platform.name)
                                        if let makerName = platform.maker?.name {
                                            Text("(\(makerName))")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(Color.accentColor.opacity(0.1)))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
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

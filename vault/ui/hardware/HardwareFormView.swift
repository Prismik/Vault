//
//  AddHardwareView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI
import SwiftData

struct HardwareFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var isPresented: Bool
    
    // For edit mode only
    let editConsole: Console?
    
    @Query(sort: \Maker.name) private var existingMakers: [Maker]
    @Query(sort: \Platform.name) private var existingPlatforms: [Platform]
    
    // Unified Input Fields
    @State private var makerInput = ""
    @State private var platformInput = ""
    @State private var consoleNickname = ""
    @State private var serialNumber = ""
    
    private var isEditMode: Bool { editConsole != nil }

    private var filteredMakerSuggestions: [String] {
        let input = makerInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else { return [] }
        
        return existingMakers
            .map { $0.name }
            // Don't suggest if it's an exact match already
            .filter { $0.localizedCaseInsensitiveContains(input)
                && $0.localizedCaseInsensitiveCompare(input) != .orderedSame }
    }
    
    private var filteredPlatformSuggestions: [String] {
        let input = platformInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else { return [] }
        
        // Strategy: If a maker is typed out, prioritize suggesting platforms belonging to THAT maker
        let platformsToScan: [Platform]
        let currentMakerInput = makerInput.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !currentMakerInput.isEmpty {
            let matchedMaker = existingMakers.first { $0.name.localizedCaseInsensitiveCompare(currentMakerInput) == .orderedSame }
            platformsToScan = matchedMaker?.platforms ?? existingPlatforms
        } else {
            platformsToScan = existingPlatforms
        }
        
        return platformsToScan
            .map { $0.name }
            .filter { $0.localizedCaseInsensitiveContains(input) && $0.localizedCaseInsensitiveCompare(input) != .orderedSame }
    }

    var isFormValid: Bool {
        !makerInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !platformInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !consoleNickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("System Specifications")) {
                    if isEditMode {
                        LabeledContent("Maker / Brand", value: makerInput)
                            .foregroundStyle(.secondary)
                        LabeledContent("Platform / Model", value: platformInput)
                            .foregroundStyle(.secondary)
                    } else {
                        // --- MAKER FIELD ---
                        VStack(alignment: .leading, spacing: 6) {
                            TextField("Maker / Brand (e.g., Sega, Nintendo)", text: $makerInput)
                                .autocorrectionDisabled()
                            
                            // Render horizontal suggestion chips if matches are found
                            if !filteredMakerSuggestions.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(filteredMakerSuggestions, id: \.self) { suggestion in
                                            SuggestionChip(text: suggestion) {
                                                makerInput = suggestion // Autocomplete!
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        
                        // --- PLATFORM FIELD ---
                        VStack(alignment: .leading, spacing: 6) {
                            TextField("Platform / Model (e.g., Game Gear, NES)", text: $platformInput)
                                .autocorrectionDisabled()
                            
                            if !filteredPlatformSuggestions.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(filteredPlatformSuggestions, id: \.self) { suggestion in
                                            SuggestionChip(text: suggestion) {
                                                platformInput = suggestion // Autocomplete!
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }
                }
                
                Section(header: Text("Your Physical Hardware Details")) {
                    TextField("Console Nickname (e.g., Main Recapped Unit)", text: $consoleNickname)
                    TextField("Serial Number (Optional)", text: $serialNumber)
                }
            }
            .navigationTitle(isEditMode ? "Hardware Details" : "Add New Hardware")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveHardwareWithFindOrCreate()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
        .onAppear {
            // If a console was passed in, we are strictly in Edit Mode
            if let console = editConsole {
                consoleNickname = console.name
                serialNumber = console.serialNumber ?? ""
                
                // Reach up the relational graph to populate our read-only text labels
                platformInput = console.platform?.name ?? "Unknown Platform"
                makerInput = console.platform?.maker?.name ?? "Unknown Maker"
            }
        }
    }
    
    private func dismiss() {
        makerInput = ""
        platformInput = ""
        consoleNickname = ""
        serialNumber = ""
        isPresented = false
    }
    
    private func saveHardwareWithFindOrCreate() {
        let cleanMaker = makerInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPlatform = platformInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanNickname = consoleNickname.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalSerial = serialNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : serialNumber
        guard !cleanMaker.isEmpty, !cleanPlatform.isEmpty, !cleanNickname.isEmpty else { return }
        
        if let consoleToUpdate = editConsole {
            let targetID = consoleToUpdate.persistentModelID
            if let liveConsole = modelContext.model(for: targetID) as? Console {
                // Mutate the actual database record directly in place
                liveConsole.name = cleanNickname
                liveConsole.serialNumber = finalSerial
            }
        } else {
            let makerFetch = FetchDescriptor<Maker>()
            let allMakers = (try? modelContext.fetch(makerFetch)) ?? []
            let targetMaker = allMakers.first { $0.name.localizedCaseInsensitiveCompare(cleanMaker) == .orderedSame }
            
            let makerToUse: Maker
            if let existingMaker = targetMaker {
                makerToUse = existingMaker
            } else {
                makerToUse = Maker(name: cleanMaker)
                modelContext.insert(makerToUse)
            }

            let targetPlatform = makerToUse.platforms.first { $0.name.localizedCaseInsensitiveCompare(cleanPlatform) == .orderedSame }
            
            let platformToUse: Platform
            if let existingPlatform = targetPlatform {
                platformToUse = existingPlatform
            } else {
                platformToUse = Platform(name: cleanPlatform)
                platformToUse.maker = makerToUse
                makerToUse.platforms.append(platformToUse)
                modelContext.insert(platformToUse)
            }

            let newConsole = Console(
                name: cleanNickname,
                region: .ntscU,
                serialNumber: serialNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : serialNumber
            )
            newConsole.platform = platformToUse
            platformToUse.instances.append(newConsole)
            modelContext.insert(newConsole)
        }

        try? modelContext.save()
        dismiss()
    }
}

// Subviews

struct SuggestionChip: View {
    let text: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(.systemGray6))
                .foregroundColor(.accentColor)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.accentColor.opacity(0.2), lineWidth: 1)
                )
        }
        .buttonStyle(.plain) // Prevents the cell row highlight from flashing weirdly inside a Form
    }
}

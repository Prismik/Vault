//
//  HardwareVaultView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI
import SwiftData

// 1. Unified Sheet Presentation State
enum HardwareSheetContext: Identifiable {
    case add
    case edit(Console)
    
    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let console): return "edit-\(console.id)"
        }
    }
}

struct HardwareVaultView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Maker.name) private var makers: [Maker]
    
    @State private var activeSheet: HardwareSheetContext? = nil
    
    var body: some View {
        NavigationStack {
            List {
                if makers.isEmpty {
                    ContentUnavailableView(
                        "No Hardware Found",
                        systemImage: "cpu",
                        description: Text("Tap the plus button to add your first console.")
                    )
                } else {
                    // LAYER 1: Root Manufacturer Sections (e.g., Sega, Nintendo)
                    ForEach(makers.filter { !$0.platforms.isEmpty }) { maker in
                        Section(header: Text(maker.name).font(.headline).foregroundColor(.primary)) {
                            
                            // LAYER 2: Platforms belonging to this Maker (e.g., Game Gear, Genesis)
                            ForEach(maker.platforms) { platform in
                                
                                // A Sub-Header row to establish the Platform group visually
                                Text(platform.name)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.accentColor)
                                    .padding(.top, 4)
                                    .listRowSeparator(.hidden) // Cleans up visual noise above sub-headers
                                
                                // LAYER 3: The physical console instances owned for this specific system
                                if platform.instances.isEmpty {
                                    Text("No physical units registered")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .padding(.leading, 12)
                                } else {
                                    ForEach(platform.instances) { console in
                                        // Now we only need to pass the console data!
                                        ConsoleRowView(console: console)
                                            .padding(.leading, 12) // Indent to signal structural depth
                                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                                Button {
                                                    activeSheet = .edit(console)
                                                } label: {
                                                    Label("Edit", systemImage: "pencil")
                                                }
                                                .tint(.orange)
                                            }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Hardware Vault")
            .toolbar {
                Button(action: { activeSheet = .add }) {
                    Image(systemName: "plus")
                }
            }
            .sheet(item: $activeSheet) { context in
                switch context {
                case .add:
                    HardwareFormView(
                        isPresented: Binding(
                            get: { activeSheet != nil },
                            set: { if !$0 { activeSheet = nil } }
                        ),
                        editConsole: nil
                    )
                    .presentationDetents([.large])
                    
                case .edit(let console):
                    HardwareFormView(
                        isPresented: Binding(
                            get: { activeSheet != nil },
                            set: { if !$0 { activeSheet = nil } }
                        ),
                        editConsole: console
                    )
                    .presentationDetents([.large])
                }
            }
        }
    }
}

// MARK: - Flattened Row Layout
struct ConsoleRowView: View {
    let console: Console
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(console.name)
                    .font(.body)
                
                if let serial = console.serialNumber {
                    Text("Serial: \(serial)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            Spacer()
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
    }
}

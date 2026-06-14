//
//  HardwareVaultView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI
import SwiftData

enum HardwareSheetContext: Identifiable {
    case add(status: CollectionStatus)
    case edit(Console)
    
    var id: String {
        switch self {
        case .add(let status): return "add-\(status.rawValue)"
        case .edit(let console): return "edit-\(console.id)"
        }
    }
}

struct HardwareVaultView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Maker.name) private var makers: [Maker]
    
    @State private var activeSheet: HardwareSheetContext? = nil
    @State private var selectedStatus: CollectionStatus = .owned
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Acquisition Status Selector
                Picker("Status Filter", selection: $selectedStatus) {
                    ForEach(CollectionStatus.allCases) { status in
                        Text(status.rawValue).tag(status)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.spacing.medium)
                .background(Color(.systemBackground))
                
                Divider()

                List {
                    // Filter the makers to only those that have platforms with instances matching the selected status
                    let matchingMakers = makers.filter { maker in
                        maker.platforms.contains { platform in
                            platform.instances.contains { $0.status == selectedStatus }
                        }
                    }

                    if matchingMakers.isEmpty {
                        ContentUnavailableView(
                            selectedStatus == .owned ? "No Hardware Found" : "Your Wishlist is Empty",
                            systemImage: selectedStatus == .owned ? "cpu" : "star.bubble",
                            description: Text("Add your first console!")
                        )
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(matchingMakers) { maker in
                            MakerSectionView(maker: maker, selectedStatus: selectedStatus, activeSheet: $activeSheet)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle(selectedStatus == .owned ? "Hardware Vault" : "Hardware Wishlist")
            .toolbar {
                Button(action: { activeSheet = .add(status: selectedStatus) }) {
                    Image(systemName: "plus")
                }
            }
            .sheet(item: $activeSheet) { context in
                switch context {
                case .add(let status):
                    let newConsole = Console(name: "", region: .ntscU, status: status)
                    GenericFormView<Console>(mode: .create(newConsole))
                        .presentationDetents([.large])
                    
                case .edit(let console):
                    GenericFormView<Console>(mode: .edit(console))
                        .presentationDetents([.large])
                }
            }
        }
    }
}

// MARK: - Flattened Row Layout
struct MakerSectionView: View {
    let maker: Maker
    let selectedStatus: CollectionStatus
    @Binding var activeSheet: HardwareSheetContext?
    
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        Section(header: Text(maker.name).font(.headline).foregroundColor(.primary)) {
            
            // Platforms belonging to this Maker (e.g., Game Gear, Genesis)
            let filteredPlatforms = maker.platforms.filter { platform in
                platform.instances.contains { $0.status == selectedStatus }
            }
            
            ForEach(filteredPlatforms) { platform in
                // A Sub-Header row to establish the Platform group visually
                Text(platform.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.accentColor)
                    .listRowInsets(EdgeInsets(
                        top: Spacing.small,
                        leading: Spacing.medium,
                        bottom: Spacing.xxSmall,
                        trailing: Spacing.medium
                    ))
                    .listRowSeparator(.hidden)
                
                // Physical console instances
                let filteredConsoles = platform.instances.filter { $0.status == selectedStatus }
                ForEach(filteredConsoles) { console in
                    ConsoleRowView(console: console)
                        .listRowInsets(EdgeInsets(
                            top: Spacing.xxSmall,
                            leading: Spacing.large, // Indent content & separator evenly on both sides
                            bottom: Spacing.xxSmall,
                            trailing: Spacing.large
                        ))
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                modelContext.delete(console)
                            } label: {
                                label(Strings.Actions.delete.localized, icon: .trash)
                            }

                            Button {
                                activeSheet = .edit(console)
                            } label: {
                                label(Strings.Actions.edit.localized, icon: .pencil)
                            }
                            .tint(.orange)
                        }
                }
            }
        }
    }
}

struct ConsoleRowView: View {
    let console: Console
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: .spacing.xxSmall) {
                HStack(spacing: .spacing.small) {
                    Text(console.name)
                        .font(.body)
                    
                    if console.isForSale {
                        Text("For Sale")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, .spacing.xSmall)
                            .padding(.vertical, .spacing.xxxSmall)
                            .background(Color.green)
                            .cornerRadius(4)
                    }
                }
                
                if console.status == .owned, let serial = console.serialNumber {
                    Text("Serial: \(serial)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            Spacer()
        }
        .contentShape(Rectangle())
    }
}

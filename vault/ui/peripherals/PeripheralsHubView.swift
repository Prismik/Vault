//
//  PeripheralsHubView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI
import SwiftData

// MARK: - Peripheral Sheet Context
enum PeripheralSheetContext: Identifiable {
    case add
    case edit(Peripheral)
    
    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let peripheral): return "edit-\(peripheral.id)"
        }
    }
}

struct PeripheralsHubView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Peripheral.name) private var peripherals: [Peripheral]
    
    @State private var activeSheet: PeripheralSheetContext? = nil
    
    var body: some View {
        NavigationStack {
            List {
                if peripherals.isEmpty {
                    ContentUnavailableView(
                        "No Peripherals Found",
                        systemImage: "gamecontroller",
                        description: Text("Add your first peripheral!")
                    )
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(peripherals) { peripheral in
                        PeripheralRowView(peripheral: peripheral)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    modelContext.delete(peripheral)
                                    try? modelContext.save()
                                } label: {
                                    label(Strings.Actions.delete.localized, icon: .trash)
                                }
                                
                                Button {
                                    activeSheet = .edit(peripheral)
                                } label: {
                                    label(Strings.Actions.edit.localized, icon: .pencil)
                                }
                                .tint(.orange)
                            }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle(Strings.Main.peripheral.localized)
            .toolbar {
                Button(action: { activeSheet = .add }) {
                    Image(systemName: "plus")
                }
            }
            .sheet(item: $activeSheet) { context in
                switch context {
                case .add:
                    GenericFormView<Peripheral>(mode: .create())
                        .presentationDetents([.large])
                    
                case .edit(let peripheral):
                    GenericFormView<Peripheral>(mode: .edit(peripheral))
                        .presentationDetents([.large])
                }
            }
        }
    }
}

// MARK: - Peripheral Row View Layout
struct PeripheralRowView: View {
    let peripheral: Peripheral
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: .spacing.small) {
                HStack(spacing: .spacing.small) {
                    Text(peripheral.name)
                        .font(.body)
                    
                    if peripheral.isForSale {
                        Text("For Sale")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, .spacing.small)
                            .padding(.vertical, .spacing.xxSmall)
                            .background(Color.green)
                            .cornerRadius(4)
                    }
                }
                
                HStack(spacing: .spacing.small) {
                    Text("Type: \(peripheral.type.rawValue)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Condition: \(peripheral.condition.rawValue.capitalized)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let platformName = peripheral.platform?.name {
                        Text("Platform: \(platformName)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            Spacer()
        }
        .padding(.vertical, .spacing.xxSmall)
        .contentShape(Rectangle())
    }
}

#Preview {
    PeripheralsHubView()
}

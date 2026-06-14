//
//  SoftwareLibraryView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI
import SwiftData

// 1. Unified Sheet Presentation State
enum SoftwareSheetContext: Identifiable {
    case add(prepopulatedConsole: Console?, status: CollectionStatus)
    case edit(Game)
    
    var id: String {
        switch self {
        case .add(let console, let status): return "add-\(console?.id.uuidString ?? "generic")-\(status.rawValue)"
        case .edit(let game): return "edit-\(game.id)"
        }
    }
}

struct SoftwareLibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Game.name) private var games: [Game]
    @Query(sort: \Console.name) private var consoles: [Console]
    
    @State private var activeSheet: SoftwareSheetContext? = nil
    @State private var selectedConsole: Console? = nil // nil represents "All Consoles"
    @State private var searchText: String = ""
    @State private var selectedStatus: CollectionStatus = .owned
    
    // Filter the games based on selected status, selected console, and text filter input
    private var filteredGames: [Game] {
        games.filter { game in
            let matchesStatus = game.status == selectedStatus
            let matchesConsole = (selectedConsole == nil || game.console == selectedConsole)
            let matchesSearch = searchText.isEmpty || game.name.localizedCaseInsensitiveContains(searchText) || (game.publisher?.name.localizedCaseInsensitiveContains(searchText) ?? false)
            return matchesStatus && matchesConsole && matchesSearch
        }
    }
    
    // Group filtered games by their associated Console for clean sectioning
    private var groupedGames: [(Console?, [Game])] {
        let dictionary = Dictionary(grouping: filteredGames, by: { $0.console })
        return dictionary.sorted { (lhs, rhs) -> Bool in
            guard let leftConsole = lhs.key else { return false } // Push "Unassigned" to bottom
            guard let rightConsole = rhs.key else { return true }
            return leftConsole.name.localizedCompare(rightConsole.name) == .orderedAscending
        }
    }
    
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
                
                // MARK: 1. Horizontal Platforms Carousel
                if !consoles.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: .spacing.small) {
                            // "All Platforms" item
                            Button {
                                selectedConsole = nil
                            } label: {
                                Text("All Hardware")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, .spacing.medium)
                                    .padding(.vertical, .spacing.small)
                                    .background(selectedConsole == nil ? Color.accentColor : Color(.systemGray6))
                                    .foregroundColor(selectedConsole == nil ? .white : .primary)
                                    .cornerRadius(.cornerRadius.large)
                            }
                            .buttonStyle(.plain)
                            
                            ForEach(consoles) { console in
                                Button {
                                    selectedConsole = console
                                } label: {
                                    Text(console.name)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .padding(.horizontal, .spacing.medium)
                                        .padding(.vertical, .spacing.small)
                                        .background(selectedConsole == console ? Color.accentColor : Color(.systemGray6))
                                        .foregroundColor(selectedConsole == console ? .white : .primary)
                                        .cornerRadius(.cornerRadius.large)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, .spacing.small)
                    }
                    .background(Color(.systemBackground))
                    Divider()
                }
                
                // MARK: 2. Interactive Filter Text Field
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Filter games...", text: $searchText)
                        .textFieldStyle(.plain)
                        .autocorrectionDisabled()
                    
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.spacing.small)
                .background(Color(.systemGray6))
                .cornerRadius(.cornerRadius.medium)
                .padding()
                
                // MARK: 3. Grouped Games List
                List {
                    if filteredGames.isEmpty {
                        ContentUnavailableView(
                            searchText.isEmpty ? (selectedStatus == .owned ? "No Games Found" : "Your Wishlist is Empty") : "No Results for \"\(searchText)\"",
                            systemImage: selectedStatus == .owned ? "opticaldisc" : "star.bubble",
                            description: Text("Add your first game!")
                        )
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(groupedGames, id: \.0?.id) { console, gamesInConsole in
                            Section(header: Text(console?.name ?? "Unassigned Games").font(.headline).foregroundColor(.primary)) {
                                ForEach(gamesInConsole) { game in
                                    GameRowView(game: game)
                                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                            Button {
                                                activeSheet = .edit(game)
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
                .listStyle(.plain)
            }
            .navigationTitle(selectedStatus == .owned ? "Software Library" : "Software Wishlist")
            .toolbar {
                Button(action: { activeSheet = .add(prepopulatedConsole: selectedConsole, status: selectedStatus) }) {
                    Image(systemName: "plus")
                }
            }
            .sheet(item: $activeSheet) { context in
                switch context {
                case .add(let prepopulatedConsole, let status):
                    // Pre-bind the game instance with the active console and status state
                    let gameWithPreset = Game(name: "", condition: .loose, console: prepopulatedConsole, status: status)
                    GenericFormView<Game>(mode: .create(gameWithPreset))
                        .presentationDetents([.large])
                    
                case .edit(let game):
                    GenericFormView<Game>(mode: .edit(game))
                        .presentationDetents([.large])
                }
            }
        }
    }
}

// MARK: - Game Row View Layout
struct GameRowView: View {
    let game: Game
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: .spacing.xxSmall) {
                HStack(spacing: .spacing.small) {
                    Text(game.name)
                        .font(.body)
                    
                    if game.isForSale {
                        Text("For Sale")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, .spacing.xxSmall)
                            .padding(.vertical, .spacing.xxSmall)
                            .background(Color.green)
                            .cornerRadius(.cornerRadius.small)
                    }
                }
                
                HStack(spacing: .spacing.small) {
                    Text("Condition: \(game.condition.rawValue)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if game.status == .owned, let price = game.purchasePrice {
                        Text("Price: \(price, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let publisherName = game.publisher?.name {
                        Text("Publisher: \(publisherName)")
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

//
//  MasterDirectoryView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftData
import SwiftUI

struct MasterDirectoryView: View {
    @Environment(LocalStorage.self) private var storage

    @State private var showDeleteConfirmation = false
    @State private var showSuccessAlert = false
    @State private var isDeleting = false

    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Vault")) {
                    HStack {
                        Text("App Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }
                
                Section(
                    header: Text(Strings.Directory.dataManagementHeader.localized),
                    footer: Text(Strings.Directory.dataManagementFooter.localized)
                ) {
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        HStack {
                            label(Strings.Directory.dataManagementClearAll.localized, icon: .trash)
                            if isDeleting {
                                Spacer()
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isDeleting)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(Strings.Main.directory.localized)
            .alert("Successfully cleared all local data", isPresented: $showSuccessAlert) {
                Button("OK") { showSuccessAlert = false }
            }
            .alert("Clear all local data?", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Clear all", role: .destructive) {
                    clearLocalData()
                }
            } message: {
                Text("This will permanently remove all saved consoles, games and perhipherals. This cannot be undone.")
            }
        }
    }
    
    private func clearLocalData() {
        isDeleting = true

        Task {
            await storage.erase()
            NotificationCenter.default.post(name: .didEraseDatabase, object: nil)
            isDeleting = false
            showSuccessAlert = true
        }
    }
}

#Preview {
    MasterDirectoryView()
}

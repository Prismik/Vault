//
//  MasterDirectoryView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftData
import SwiftUI

struct MasterDirectoryView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var isDeleting = false

    var body: some View {
        NavigationStack {
            Text("Directory")
                .navigationTitle("Directory")
        }
    }
    
    private func clearAllData() {
        do {
            // Iterates over all model types defined in our unified schema list
            for modelType in Schema.allModels {
                try deleteModel(modelType)
            }
            
            // Persist the deletions
            try modelContext.save()
        } catch {
            print("Failed to clear data: \(error.localizedDescription)")
        }
    }
    
    /// Helper that opens the dynamic `any PersistentModel.Type` existential 
    /// to satisfy SwiftData's generic signature requirements.
    private func deleteModel(_ type: any PersistentModel.Type) throws {
        func helper<T: PersistentModel>(_ type: T.Type) throws {
            try modelContext.delete(model: type)
        }
        try helper(type)
    }
}

#Preview {
    MasterDirectoryView()
}

//
//  GenericFormView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-06-07.
//

import SwiftData
import SwiftUI

struct GenericFormView<T: FormEntity>: View {
    /// The mode of the form.
    enum Mode {
        case create(T? = nil)
        case edit(T)
    }

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let mode: Mode
    
    // Manages the state of the entity being created or edited
    @State private var entity: T
    
    init(mode: Mode) {
        self.mode = mode
        switch mode {
        case .create(let customDefault):
            // Generates a clean empty model instance on-demand, or uses a pre-populated one
            self._entity = State(wrappedValue: customDefault ?? T.createDefault())
        case .edit(let existing):
            self._entity = State(wrappedValue: existing)
        }
    }
    
    private var isEdit: Bool {
        switch mode {
        case .create: return false
        case .edit: return true
        }
    }
    
    var body: some View {
        @Bindable var bindableEntity = entity
        
        NavigationStack {
            Form {
                Section(header: Text("General Info")) {
                    TextField("Name", text: $bindableEntity.name)
                        .textInputAutocapitalization(.words)
                }
                
                // Render our entity-specific custom fields
                bindableEntity.makeFormFields()
                
                if isEdit {
                    Section {
                        Button(role: .destructive) {
                            deleteEntity()
                        } label: {
                            HStack {
                                Spacer()
                                Text("\(Strings.Actions.delete.localized) \(T.entityName)")
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle(isEdit
                             ? "\(Strings.Actions.edit.localized) \(T.entityName)"
                             : "\(Strings.Actions.add.localized) \(T.entityName)")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.Actions.cancel.localized) {
                        cancel()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEdit
                           ? Strings.Actions.save.localized
                           : Strings.Actions.add.localized) {
                        save()
                    }
                    .disabled(bindableEntity.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func save() {
        do {
            if case .create = mode {
                // Now we register the new, completed entity to the store
                modelContext.insert(entity)
            }
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save \(T.entityName): \(error.localizedDescription)")
        }
    }
    
    private func cancel() {
        if isEdit {
            modelContext.rollback()
        }
        dismiss()
    }
    
    private func deleteEntity() {
        modelContext.delete(entity)
        try? modelContext.save()
        dismiss()
    }
}

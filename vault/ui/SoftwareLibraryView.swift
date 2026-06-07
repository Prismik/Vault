//
//  SoftwareLibraryView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI

struct SoftwareLibraryView: View {
    var body: some View {
        NavigationStack {
            Text(Strings.Main.software.localized)
                .navigationTitle(Strings.Main.software.localized)
        }
    }
}

#Preview {
    SoftwareLibraryView()
}

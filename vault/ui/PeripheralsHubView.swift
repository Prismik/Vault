//
//  PeripheralsHubView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI

struct PeripheralsHubView: View {
    var body: some View {
        NavigationStack {
            Text(Strings.Main.peripheral.localized)
                .navigationTitle(Strings.Main.peripheral.localized)
        }
    }
}

#Preview {
    PeripheralsHubView()
}

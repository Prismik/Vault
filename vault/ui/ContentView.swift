//
//  ContentView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HardwareVaultView()
                .tabItem { Label("Hardware", systemImage: "cpu") }
                .tag(0)
            
            SoftwareLibraryView()
                .tabItem { Label("Software", systemImage: "opticaldisc") }
                .tag(1)
            
            PeripheralsHubView()
                .tabItem { Label("Peripherals", systemImage: "gamecontroller") }
                .tag(2)
            
            MasterDirectoryView()
                .tabItem { Label("Directory", systemImage: "folder.badge.gearshape") }
                .tag(3)
        }
    }
}

#Preview {
    ContentView()
}

//
//  ContentView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-05-24.
//

import SwiftUI

enum Modules: Int, Hashable {
    case hardware = 1
    case software = 2
    case perhipherals = 3
    case directory = 4
    
    static let initial = Self.hardware
}

struct ContentView: View {
    @State private var currentModule = Modules.initial

    var body: some View {
        TabView(selection: $currentModule) {
            HardwareVaultView()
                .tabItem { label(Strings.Main.hardware.localized, icon: .cpu) }
                .tag(Modules.hardware)
            
            SoftwareLibraryView()
                .tabItem { label(Strings.Main.software.localized, icon: .disc) }
                .tag(Modules.software)
            
            PeripheralsHubView()
                .tabItem { label(Strings.Main.peripheral.localized, icon: .controller) }
                .tag(Modules.perhipherals)
            
            MasterDirectoryView()
                .tabItem { label(Strings.Main.directory.localized, icon: .folderGear) }
                .tag(Modules.directory)
        }
    }
}

#Preview {
    ContentView()
}

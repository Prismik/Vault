//
//  PlatformView.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-06-14.
//

import SwiftUI

struct PlatformView: View {
    let platform: Platform
    var body: some View {
        HStack {
            Image("platforms/\(platform.name)")
                .resizable()
                .scaledToFit()
            
            // This spacer pushes the images to the edges
            Spacer(minLength: .spacing.large)
            
            Image("peripherals/\(platform.name)")
                .resizable()
                .scaledToFit()
                .frame(width: 92, height: 92)
            
        }
        .padding() // Adds space from the screen edges
    }
}

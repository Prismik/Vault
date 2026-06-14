//
//  CountIndicator.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-06-14.
//

import SwiftUI

struct CountIndicator: View {
    let count: Int

    var body: some View {
        Text("\(count)")
            .font(.headline.monospacedDigit())
            .padding(.spacing.small)
            .frame(minWidth: 44, minHeight: 44) // Ensures a consistent circular shape
            .glassEffect(.regular, in: .circle)
    }
}

//
//  Spacing.swift
//  vault
//
//  Created by Francis Beauchamp on 2026-06-14.
//

import CoreGraphics

/// A centralized namespace for layout spacing.
public enum Spacing {
    /// 2 pt
    public static let xxxSmall: CGFloat = 2
    /// 4 pt
    public static let xxSmall: CGFloat = 4
    /// 8 pt
    public static let xSmall: CGFloat = 8
    /// 12 pt
    public static let small: CGFloat = 12
    /// 16 pt (Default medium spacing)
    public static let medium: CGFloat = 16
    /// 24 pt
    public static let large: CGFloat = 24
    /// 32 pt
    public static let xLarge: CGFloat = 32
    /// 48 pt
    public static let xxLarge: CGFloat = 48
    /// 64 pt
    public static let xxxLarge: CGFloat = 64
}

/// A centralized namespace for your application's corner radius values.
public enum CornerRadius {
    /// 4 pt - Used for small elements like badges, tags, or small buttons.
    public static let small: CGFloat = 4
    /// 10 pt - Used for interactive elements like text fields, search bars, and small cards.
    public static let medium: CGFloat = 10
    /// 20 pt - Used for prominent buttons, segmented controls, or large content cards.
    public static let large: CGFloat = 20
}

extension CGFloat {
    /// Accessor for your design system's spacing constants.
    /// Use like: `CGFloat.spacing.medium`
    public static var spacing: Spacing.Type {
        return Spacing.self
    }
    
    /// Accessor for your design system's corner radius constants.
    /// Use like: `CGFloat.cornerRadius.medium`
    public static var cornerRadius: CornerRadius.Type {
        return CornerRadius.self
    }
}

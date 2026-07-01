//
//  RiteColors.swift
//  Rite — Design system colour palette
//

import SwiftUI

extension Color {
    // MARK: - Backgrounds
    /// Deep forest green — primary app background
    static let riteForest   = Color(red: 0.098, green: 0.176, blue: 0.118)
    /// Slightly lighter surface for cards
    static let riteSurface  = Color(red: 0.137, green: 0.235, blue: 0.157)
    /// Elevated card surface (glassmorphism shimmer base)
    static let riteSage     = Color(red: 0.176, green: 0.290, blue: 0.200)

    // MARK: - Accent
    /// Warm amber — earned moments, active sessions
    static let riteAmber    = Color(red: 0.831, green: 0.506, blue: 0.039)
    /// Brighter gold variant — streaks, flame
    static let riteGold     = Color(red: 0.910, green: 0.627, blue: 0.125)
    /// Subtle amber glow (use at low opacity)
    static let riteGlow     = Color(red: 0.980, green: 0.780, blue: 0.300)

    // MARK: - Text
    /// Warm off-white — primary text
    static let riteOffWhite = Color(red: 0.961, green: 0.941, blue: 0.910)
    /// Secondary text / captions
    static let riteMuted    = Color(red: 0.541, green: 0.620, blue: 0.557)
    /// Tertiary / placeholder
    static let riteFaint    = Color(red: 0.341, green: 0.420, blue: 0.357)

    // MARK: - Semantic
    /// Success / completion
    static let riteSuccess  = Color(red: 0.282, green: 0.737, blue: 0.431)
    /// Abandoned / warning (never red)
    static let riteWarning  = Color(red: 0.831, green: 0.690, blue: 0.290)
}

// MARK: - Gradient helpers

extension LinearGradient {
    static var riteBackground: LinearGradient {
        LinearGradient(
            colors: [Color.riteForest, Color(red: 0.059, green: 0.118, blue: 0.078)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var riteAmberGlow: LinearGradient {
        LinearGradient(
            colors: [Color.riteAmber.opacity(0.8), Color.riteGold.opacity(0.4)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var riteCardGradient: LinearGradient {
        LinearGradient(
            colors: [Color.riteSurface, Color.riteSage.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

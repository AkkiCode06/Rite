//
//  RiteTypography.swift
//  Rite — Typography view modifiers
//

import SwiftUI

// MARK: - Font helpers

extension Font {
    /// New York serif — used for all ritual / gate screen headlines
    static func ritualHeadline(_ size: CGFloat = 34) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }

    /// New York serif — body text on ritual screens
    static func ritualBody(_ size: CGFloat = 18) -> Font {
        .system(size: size, weight: .regular, design: .serif)
    }

    /// SF Pro — labels, captions, data
    static func riteLabel(_ size: CGFloat = 14, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    /// SF Pro Rounded — pill badges, counters
    static func riteCounter(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
}

// MARK: - ViewModifiers

struct RitualHeadlineModifier: ViewModifier {
    var size: CGFloat
    var color: Color

    func body(content: Content) -> some View {
        content
            .font(.ritualHeadline(size))
            .foregroundStyle(color)
            .tracking(-0.5)
            .lineSpacing(4)
    }
}

struct RiteBodyModifier: ViewModifier {
    var size: CGFloat
    var color: Color

    func body(content: Content) -> some View {
        content
            .font(.ritualBody(size))
            .foregroundStyle(color)
            .lineSpacing(6)
    }
}

struct RiteLabelModifier: ViewModifier {
    var size: CGFloat
    var weight: Font.Weight
    var color: Color

    func body(content: Content) -> some View {
        content
            .font(.riteLabel(size, weight: weight))
            .foregroundStyle(color)
    }
}

// MARK: - View extensions

extension View {
    func ritualHeadline(size: CGFloat = 34, color: Color = .riteOffWhite) -> some View {
        modifier(RitualHeadlineModifier(size: size, color: color))
    }

    func ritualBody(size: CGFloat = 18, color: Color = .riteOffWhite) -> some View {
        modifier(RiteBodyModifier(size: size, color: color))
    }

    func riteLabel(size: CGFloat = 14, weight: Font.Weight = .medium, color: Color = .riteMuted) -> some View {
        modifier(RiteLabelModifier(size: size, weight: weight, color: color))
    }
}

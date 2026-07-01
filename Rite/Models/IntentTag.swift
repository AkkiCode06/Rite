import Foundation

public enum IntentTag: String, CaseIterable, Codable, Identifiable {
    case social     = "Social"
    case work       = "Work"
    case music      = "Music"
    case boredom     = "Boredom"
    case navigation = "Navigation"
    case shopping   = "Shopping"
    case news       = "News"

    public var id: String { rawValue }

    public var emoji: String {
        switch self {
        case .social: return "💬"
        case .work: return "💼"
        case .music: return "🎵"
        case .boredom: return "😐"
        case .navigation: return "🗺️"
        case .shopping: return "🛒"
        case .news: return "📰"
        }
    }
}

import Foundation

public enum RiteType: String, CaseIterable, Codable, Identifiable {
    case breath     = "Breath rite"
    case steps      = "Step rite"
    case qr         = "QR rite"
    case write      = "Write rite"
    case cold       = "Cold rite"
    case bodyDouble = "Body double"
    case custom     = "Custom"

    public var id: String { rawValue }

    public var description: String {
        switch self {
        case .breath:     return "Hold your phone still for one slow breath"
        case .steps:      return "Walk 20 steps before you unlock"
        case .qr:         return "Scan your QR code to continue"
        case .write:      return "Type one sentence — what are you opening this for?"
        case .cold:       return "Place your phone face-down for 30 seconds"
        case .bodyDouble: return "Answer one reflection question"
        case .custom:     return "Complete your personal ritual"
        }
    }

    public var systemImage: String {
        switch self {
        case .breath:     return "wind"
        case .steps:      return "figure.walk"
        case .qr:         return "qrcode.viewfinder"
        case .write:      return "pencil.line"
        case .cold:       return "iphone.slash"
        case .bodyDouble: return "text.bubble"
        case .custom:     return "sparkle"
        }
    }

    public var durationSeconds: Double {
        switch self {
        case .breath: return 10
        case .cold:   return 30
        default:      return 0  // completion-based
        }
    }
}

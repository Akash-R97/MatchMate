import Foundation

enum MatchDecision: String {
    case accepted
    case declined

    var title: String {
        switch self {
        case .accepted:
            return "Match Accepted"
        case .declined:
            return "Match Declined"
        }
    }
}

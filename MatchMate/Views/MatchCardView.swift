import SwiftUI

struct MatchCardView: View {
    let profile: MatchProfile
    let onDecision: (MatchDecision) -> Void

    var body: some View {
        VStack(spacing: 18) {
            HStack(alignment: .top, spacing: 16) {
                AvatarView(profile: profile)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(profile.name)
                                .font(.title3.weight(.bold))
                                .foregroundStyle(.primary)
                                .lineLimit(2)

                            Label("\(profile.age), \(profile.locationSummary)", systemImage: "mappin.and.ellipse")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 12)
                    }

                    Label(profile.companyName, systemImage: "briefcase.fill")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    Label(profile.email, systemImage: "envelope.fill")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    if !profile.catchPhrase.isEmpty {
                        Text("\"\(profile.catchPhrase)\"")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
            }

            Divider()

            if let decision = profile.decision {
                DecisionStatusView(decision: decision)
            } else {
                HStack(spacing: 18) {
                    DecisionButton(
                        title: "Decline",
                        systemImage: "xmark.circle.fill",
                        tint: .decline
                    ) {
                        onDecision(.declined)
                    }

                    DecisionButton(
                        title: "Accept",
                        systemImage: "checkmark.circle.fill",
                        tint: .accept
                    ) {
                        onDecision(.accepted)
                    }
                }
            }
        }
        .padding(18)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 8)
        .modifier(SwipeDecisionModifier(profile: profile, onDecision: onDecision))
        .accessibilityElement(children: .contain)
    }
}

private struct SwipeDecisionModifier: ViewModifier {
    let profile: MatchProfile
    let onDecision: (MatchDecision) -> Void

    func body(content: Content) -> some View {
        if profile.decision == nil {
            content.swipeToDecide(onDecision: onDecision)
        } else {
            content
        }
    }
}

private struct DecisionButton: View {
    let title: String
    let systemImage: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
        .buttonStyle(.bordered)
        .tint(tint)
        .controlSize(.large)
        .accessibilityHint("Updates this match to \(title.lowercased())")
    }
}

private struct DecisionStatusView: View {
    let decision: MatchDecision

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: decision == .accepted ? "checkmark.seal.fill" : "xmark.seal.fill")
                .foregroundStyle(decision == .accepted ? Color.accept : Color.decline)

            Text(decision.title)
                .font(.headline)

            Spacer()
        }
        .padding(12)
        .background((decision == .accepted ? Color.accept : Color.decline).opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

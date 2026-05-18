import SwiftUI

private enum SwipeDirection {
    case accept
    case decline
}

struct SwipeableMatchCardModifier: ViewModifier {
    let onDecision: (MatchDecision) -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var isRemoving = false
    @State private var isHorizontalSwipe = false

    private let swipeThreshold: CGFloat = 120
    private let maxRotation: Double = 12

    func body(content: Content) -> some View {
        ZStack {
            content
                .overlay {
                    swipeOverlay
                }
        }
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .offset(x: dragOffset)
        .rotationEffect(.degrees(rotation))
        .opacity(isRemoving ? 0 : 1)
        .scaleEffect(isRemoving ? 0.92 : 1)
        .simultaneousGesture(swipeGesture)
        .accessibilityAction(named: "Accept match") {
            completeSwipe(.accept)
        }
        .accessibilityAction(named: "Decline match") {
            completeSwipe(.decline)
        }
    }

    private var rotation: Double {
        Double(dragOffset / 18).clamped(to: -maxRotation...maxRotation)
    }

    private var swipeProgress: CGFloat {
        min(abs(dragOffset) / swipeThreshold, 1)
    }

    @ViewBuilder
    private var swipeOverlay: some View {
        ZStack {
            if dragOffset > 0 {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.accept.opacity(0.18 * swipeProgress))

                Text("ACCEPT")
                    .font(.title2.weight(.heavy))
                    .foregroundStyle(Color.accept)
                    .padding(8)
                    .overlay {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.accept, lineWidth: 3)
                    }
                    .rotationEffect(.degrees(-18))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(24)
                    .opacity(Double(swipeProgress))
            }

            if dragOffset < 0 {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.decline.opacity(0.18 * swipeProgress))

                Text("DECLINE")
                    .font(.title2.weight(.heavy))
                    .foregroundStyle(Color.decline)
                    .padding(8)
                    .overlay {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.decline, lineWidth: 3)
                    }
                    .rotationEffect(.degrees(18))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(24)
                    .opacity(Double(swipeProgress))
            }
        }
        .allowsHitTesting(false)
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 20, coordinateSpace: .local)
            .onChanged { value in
                let horizontal = abs(value.translation.width)
                let vertical = abs(value.translation.height)

                if !isHorizontalSwipe {
                    guard horizontal > vertical + 8 else { return }
                    isHorizontalSwipe = true
                }

                guard isHorizontalSwipe else { return }
                dragOffset = value.translation.width
            }
            .onEnded { value in
                defer { isHorizontalSwipe = false }

                guard isHorizontalSwipe else {
                    resetPosition()
                    return
                }

                if value.translation.width > swipeThreshold {
                    completeSwipe(.accept)
                } else if value.translation.width < -swipeThreshold {
                    completeSwipe(.decline)
                } else {
                    resetPosition()
                }
            }
    }

    private func completeSwipe(_ direction: SwipeDirection) {
        let exitOffset: CGFloat = direction == .accept ? 700 : -700
        let decision: MatchDecision = direction == .accept ? .accepted : .declined

        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            dragOffset = exitOffset
            isRemoving = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            onDecision(decision)
            dragOffset = 0
            isRemoving = false
        }
    }

    private func resetPosition() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            dragOffset = 0
        }
    }
}

extension View {
    func swipeToDecide(onDecision: @escaping (MatchDecision) -> Void) -> some View {
        modifier(SwipeableMatchCardModifier(onDecision: onDecision))
    }
}

private extension Comparable {
    func clamped(to limits: ClosedRange<Self>) -> Self {
        min(max(self, limits.lowerBound), limits.upperBound)
    }
}

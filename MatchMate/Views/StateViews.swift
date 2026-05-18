import SwiftUI

struct LoadingStateView: View {
    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
                .controlSize(.large)
            Text("Loading matches…")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.matchBackground)
    }
}

struct EmptyStateView: View {
    let title: String
    let message: String?
    let systemImage: String

    init(
        title: String = "No matches to show",
        message: String?,
        systemImage: String = "person.2.slash"
    ) {
        self.title = title
        self.message = message
        self.systemImage = systemImage
    }

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(.secondary)

            Text(title)
                .font(.title3.weight(.bold))

            if let message {
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.matchBackground)
    }
}

struct OfflineBannerView: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "wifi.slash")
                .foregroundStyle(.orange)
            Text("You're offline. Cached profiles and decisions are saved on this device.")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.primary)
            Spacer()
        }
        .padding(12)
        .background(Color.orange.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Offline. Cached profiles and decisions are saved on this device.")
    }
}

struct InlineMessageView: View {
    let message: String
    var isError = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "info.circle.fill")
                .foregroundStyle(isError ? .orange : Color.accent)
            Text(message)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.primary)
            Spacer()
        }
        .padding(12)
        .background((isError ? Color.orange : Color.accent).opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

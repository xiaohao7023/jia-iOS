import SwiftUI

struct SubscriptionTipView: View {
    let onUpgrade: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "bell.badge")
                    .font(.system(size: 20))
                    .foregroundColor(Color.jiaPrimary)

                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.Subscription.tipTitle.localized)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.jiaTextPrimary)
                    Text(L10n.Subscription.tipCta.localized)
                        .font(.system(size: 12))
                        .foregroundColor(Color.jiaTextSecondary)
                }

                Spacer()

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color.jiaTextMuted)
                        .padding(6)
                }
                .buttonStyle(.plain)
            }
            .padding(16)

            Button(action: onUpgrade) {
                Text(L10n.Subscription.tipCta.localized)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.jiaPrimary)
            }
            .buttonStyle(.plain)
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
    }
}

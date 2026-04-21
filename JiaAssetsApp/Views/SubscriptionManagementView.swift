import SwiftUI

struct SubscriptionManagementView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(L10n.Subscription.manageHint.localized)
                    .font(.system(size: 15))
                    .foregroundColor(Color.jiaTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Button {
                    if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                        UIApplication.shared.open(url)
                    }
                    dismiss()
                } label: {
                    Text(L10n.Subscription.openAppStore.localized)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.jiaPrimary)
                        .cornerRadius(16)
                        .padding(.horizontal, 24)
                }

                Spacer()
            }
            .padding(.top, 40)
            .background(Color.jiaBackground.ignoresSafeArea())
            .navigationTitle(L10n.Subscription.manage.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.Common.done.localized) { dismiss() }
                }
            }
        }
    }
}

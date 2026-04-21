import SwiftUI

struct TrendPointModal: View {
    @EnvironmentObject var store: AssetStore
    @EnvironmentObject var currencyManager: CurrencyManager
    let point: (index: Int, value: Double, label: String)
    let onClose: () -> Void

    var body: some View {
        VStack {
            Spacer()
            VStack(spacing: 16) {
                Text(L10n.Trend.pointTitle.localized)
                    .font(.system(size: 18, weight: .bold))

                HStack {
                    Text(L10n.Trend.time.localized)
                        .foregroundColor(Color(hex: "#64748B"))
                    Spacer()
                    Text(point.label)
                }

                HStack {
                    Text(L10n.Trend.category.localized)
                        .foregroundColor(Color(hex: "#64748B"))
                    Spacer()
                    Text(store.chartScope.title)
                }

                HStack {
                    Text(L10n.Trend.amount.localized)
                        .foregroundColor(Color(hex: "#64748B"))
                    Spacer()
                    Text(currencyManager.formatAmount(point.value))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#3A7BFF"))
                }

                Button(L10n.Common.close.localized) {
                    onClose()
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(hex: "#3A7BFF"))
            }
            .padding(24)
            .background(Color.white)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.12), radius: 24, x: 0, y: 12)
            .padding(.horizontal, 40)
            Spacer()
        }
        .transition(.opacity)
    }
}

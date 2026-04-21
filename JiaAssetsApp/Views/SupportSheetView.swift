import SwiftUI
import StoreKit

struct SupportSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var iap = IAPManager.shared
    @State private var showRestoreAlert = false
    @State private var showManageSheet = false
    @State private var showPrivacySheet = false
    @State private var showTermsSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerArea

                    if !iap.isSubscribed {
                        productsArea
                    }

                    benefitsArea

                    if iap.isSubscribed {
                        subscribedArea
                    } else {
                        restoreButton
                    }

                    legalArea
                }
                .padding(24)
            }
            .background(Color.jiaBackground.ignoresSafeArea())
            .navigationTitle(L10n.Subscription.title.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.Common.close.localized) { dismiss() }
                }
            }
            .alert(L10n.Subscription.purchaseSuccessTitle.localized, isPresented: Binding(
                get: { iap.purchaseSuccess },
                set: { if !$0 { iap.purchaseSuccess = false } }
            )) {
                Button(L10n.Common.done.localized) { dismiss() }
            } message: {
                Text(L10n.Subscription.purchaseSuccessMessage.localized)
            }
            .alert(L10n.Subscription.restoredTitle.localized, isPresented: $showRestoreAlert) {
                Button(L10n.Common.done.localized) {}
            } message: {
                Text(L10n.Subscription.restoredMessage.localized)
            }
            .alert(L10n.Common.error.localized, isPresented: Binding(
                get: { iap.errorMessage != nil },
                set: { if !$0 { iap.errorMessage = nil } }
            )) {
                Button(L10n.Common.done.localized) {}
            } message: {
                Text(iap.errorMessage ?? "")
            }
            .onAppear {
                if iap.products.isEmpty && !iap.isLoading {
                    Task {
                        await iap.loadProducts()
                    }
                }
            }
        }
    }

    // MARK: - Header

    private var headerArea: some View {
        VStack(spacing: 8) {
            // App logo
            if let uiImage = UIImage(named: "AppLogo") {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Color.jiaPrimary.opacity(0.15), radius: 12, x: 0, y: 4)
            } else {
                Image(systemName: "chart.pie.fill")
                    .font(.system(size: 56))
                    .foregroundColor(Color.jiaPrimary)
                    .frame(width: 80, height: 80)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.jiaPrimary.opacity(0.12))
                    )
            }

            Text("HomeWorth")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color.jiaTextPrimary)

            Text(L10n.Subscription.headerSubtitle.localized)
                .font(.system(size: 14))
                .foregroundColor(Color.jiaTextSecondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Products

    private var productsArea: some View {
        VStack(spacing: 12) {
            if iap.isLoading && iap.products.isEmpty {
                ProgressView()
                    .padding(.vertical, 20)
            } else if iap.products.isEmpty {
                Text(L10n.Subscription.unableToLoad.localized)
                    .foregroundColor(Color.jiaTextSecondary)
                    .padding(.vertical, 20)
            } else {
                if let yearly = iap.products.first(where: { isYearly($0) }) {
                    yearlyRow(yearly)
                }
                if let monthly = iap.products.first(where: { isMonthly($0) }) {
                    monthlyRow(monthly)
                }
            }
        }
    }

    private func yearlyRow(_ product: Product) -> some View {
        Button {
            Task { await iap.purchase(product) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(product.displayName)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color.jiaTextPrimary)

                        Text(L10n.Subscription.bestValueBadge.localized)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "#D4AF37"), Color(hex: "#B8860B")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(4)
                    }

                    if let subscription = product.subscription {
                        Text(localizedPeriod(subscription.subscriptionPeriod))
                            .font(.system(size: 13))
                            .foregroundColor(Color.jiaTextSecondary)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(product.displayPrice)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color(hex: "#D4AF37"))
                    Text(L10n.Subscription.trial7Days.localized)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color(hex: "#D4AF37"))
                }
            }
            .padding(16)
            .background(
                LinearGradient(
                    colors: [Color.white, Color(hex: "#FFFDF5")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .shadow(color: Color(hex: "#D4AF37").opacity(0.3), radius: 10, x: 0, y: 4)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [Color(hex: "#D4AF37"), Color(hex: "#F5D77A")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(iap.isLoading)
    }

    private func monthlyRow(_ product: Product) -> some View {
        Button {
            Task { await iap.purchase(product) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(product.displayName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.jiaTextPrimary)

                    if let subscription = product.subscription {
                        Text(localizedPeriod(subscription.subscriptionPeriod))
                            .font(.system(size: 13))
                            .foregroundColor(Color.jiaTextSecondary)
                    }
                }

                Spacer()

                Text(product.displayPrice)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.jiaTextPrimary)
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.jiaCardShadow, radius: 8, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .disabled(iap.isLoading)
    }

    private func isYearly(_ product: Product) -> Bool {
        product.subscription?.subscriptionPeriod.unit == .year
    }

    private func isMonthly(_ product: Product) -> Bool {
        product.subscription?.subscriptionPeriod.unit == .month
    }

    // MARK: - Benefits

    private var benefitsArea: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.Subscription.benefitsTitle.localized)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color.jiaTextPrimary)

            VStack(alignment: .leading, spacing: 10) {
                benefitRow(icon: "doc.text.magnifyingglass", text: L10n.Subscription.benefitUnlimited.localized)
                benefitRow(icon: "bell.badge", text: L10n.Subscription.benefitReminders.localized)
                benefitRow(icon: "arrow.up.arrow.down", text: L10n.Subscription.benefitExport.localized)
                benefitRow(icon: "chart.line.uptrend.xyaxis", text: L10n.Subscription.benefitCharts.localized)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
    }

    private func benefitRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(Color.jiaPrimary)
                .frame(width: 24)

            Text(text)
                .font(.system(size: 14))
                .foregroundColor(Color.jiaTextPrimary)
        }
    }

    // MARK: - Subscribed State

    private var subscribedArea: some View {
        VStack(spacing: 12) {
            Text(L10n.Subscription.activeTitle.localized)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color.jiaPrimary)

            if iap.isInTrial {
                Text(L10n.Subscription.inTrial.localized)
                    .font(.system(size: 14))
                    .foregroundColor(Color.jiaTextSecondary)
            }

            if let endDate = iap.subscriptionEndDate {
                Text(L10n.Subscription.renewsOn.localized(with: formattedDate(endDate)))
                    .font(.system(size: 13))
                    .foregroundColor(Color.jiaTextMuted)
            }

            manageSubscriptionButton
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
    }

    private var manageSubscriptionButton: some View {
        Button {
            showManageSheet = true
        } label: {
            Text(L10n.Subscription.manage.localized)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.jiaPrimary)
                .cornerRadius(14)
        }
        .sheet(isPresented: $showManageSheet) {
            SubscriptionManagementView()
        }
        .sheet(isPresented: $showPrivacySheet) {
            PrivacyPolicyView()
        }
        .sheet(isPresented: $showTermsSheet) {
            TermsOfServiceView()
        }
    }

    // MARK: - Restore

    private var restoreButton: some View {
        Button {
            Task {
                let success = await iap.restorePurchases()
                if success {
                    showRestoreAlert = true
                }
            }
        } label: {
            Text(L10n.Subscription.restore.localized)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.jiaTextSecondary)
                .padding(.vertical, 8)
        }
        .disabled(iap.isLoading)
    }

    // MARK: - Legal

    private var legalArea: some View {
        VStack(spacing: 6) {
            HStack(spacing: 16) {
                Button(L10n.Subscription.termsOfService.localized) {
                    showTermsSheet = true
                }
                .font(.system(size: 12))
                .foregroundColor(Color.jiaPrimary)

                Button(L10n.Subscription.privacyPolicy.localized) {
                    showPrivacySheet = true
                }
                .font(.system(size: 12))
                .foregroundColor(Color.jiaPrimary)
            }

            Text(L10n.Subscription.termsHint.localized)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Color.jiaTextMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
    }

    // MARK: - Helpers

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    private func localizedPeriod(_ period: Product.SubscriptionPeriod) -> String {
        switch period.unit {
        case .day:
            return period.value == 7 ? L10n.Subscription.periodWeek.localized : L10n.Subscription.periodDays.localized(with: period.value)
        case .week:
            return L10n.Subscription.periodWeek.localized
        case .month:
            return period.value == 1 ? L10n.Subscription.periodMonth.localized : L10n.Subscription.periodMonths.localized(with: period.value)
        case .year:
            return period.value == 1 ? L10n.Subscription.periodYear.localized : L10n.Subscription.periodYears.localized(with: period.value)
        @unknown default:
            return L10n.Subscription.periodUnknown.localized
        }
    }
}

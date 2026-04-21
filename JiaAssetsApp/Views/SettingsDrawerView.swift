import SwiftUI

struct SettingsDrawerView: View {
    @EnvironmentObject var store: AssetStore
    @EnvironmentObject var currencyManager: CurrencyManager

    let onClose: () -> Void
    let onOpenCheckup: () -> Void
    let onOpenGuide: () -> Void
    let onOpenLanguage: () -> Void
    let onOpenCurrency: () -> Void
    let onExportBackup: () -> Void
    let onImportBackup: () -> Void
    let onDeleteAllData: () -> Void
    let onOpenPrivacyPolicy: () -> Void
    let onOpenAbout: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text(L10n.Settings.title.localized)
                    .font(.system(size: 22, weight: .bold))
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(uiColor: .secondaryLabel))
                        .frame(width: 32, height: 32)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
                }
            }

            Button(action: store.toggleAmountVisibility) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L10n.Settings.showAmount.localized)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(uiColor: .label))
                        Text(store.showAmount ? L10n.Settings.showAmountOn.localized : L10n.Settings.showAmountOff.localized)
                            .font(.system(size: 12))
                            .foregroundColor(Color(uiColor: .secondaryLabel))
                    }
                    Spacer()
                    Toggle("", isOn: .constant(store.showAmount))
                        .labelsHidden()
                        .allowsHitTesting(false)
                        .tint(Color(hex: "#3A7BFF"))
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(18)
                .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
            }
            .buttonStyle(.plain)

            // Language & Currency Section
            VStack(alignment: .leading, spacing: 0) {
                Text(L10n.Settings.title.localized)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(uiColor: .secondaryLabel))
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                Button(action: onOpenLanguage) {
                    settingsValueRow(
                        title: L10n.Settings.language.localized,
                        value: languageDisplayName
                    )
                }
                Divider().padding(.leading, 16)
                Button(action: onOpenCurrency) {
                    settingsValueRow(
                        title: L10n.Settings.currency.localized,
                        value: currencyManager.currentCurrency.nameLocalized
                    )
                }
            }
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.04), radius: 11, x: 0, y: 5)

            settingsActionCard(title: L10n.Settings.checkup.localized, subtitle: L10n.Settings.checkupSubtitle.localized, action: onOpenCheckup)
            settingsActionCard(title: L10n.Settings.guide.localized, subtitle: L10n.Settings.guideSubtitle.localized, action: onOpenGuide)

            VStack(alignment: .leading, spacing: 0) {
                Text(L10n.Settings.dataManagement.localized)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(uiColor: .secondaryLabel))
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                Button(action: onExportBackup) {
                    drawerRow(title: L10n.Settings.exportBackup.localized, subtitle: L10n.Settings.exportBackupSubtitle.localized)
                }
                Divider().padding(.leading, 16)
                Button(action: onImportBackup) {
                    drawerRow(title: L10n.Settings.importBackup.localized, subtitle: L10n.Settings.importBackupSubtitle.localized)
                }
                Divider().padding(.leading, 16)
                Button(action: onDeleteAllData) {
                    drawerRow(title: L10n.Settings.deleteAllData.localized, subtitle: L10n.Settings.deleteAllDataSubtitle.localized)
                }
            }
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.04), radius: 11, x: 0, y: 5)

            VStack(alignment: .leading, spacing: 0) {
                Text(L10n.Settings.info.localized)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(uiColor: .secondaryLabel))
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                Button(action: onOpenPrivacyPolicy) {
                    drawerRow(title: L10n.Settings.privacyPolicy.localized, subtitle: "")
                }
                Divider().padding(.leading, 16)
                Button(action: onOpenAbout) {
                    drawerRow(title: L10n.Settings.about.localized, subtitle: "")
                }
            }
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.04), radius: 11, x: 0, y: 5)

            Spacer()
        }
        .padding(.top, 24)
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
        .frame(width: UIScreen.main.bounds.width * 0.78)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(Color.jiaBackground)
        .shadow(color: Color.black.opacity(0.14), radius: 24, x: -8, y: 0)
    }

    private func settingsActionCard(title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            drawerRow(title: title, subtitle: subtitle)
                .background(Color.white)
                .cornerRadius(18)
                .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func drawerRow(title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(uiColor: .label))
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(Color(uiColor: .secondaryLabel))
                    .multilineTextAlignment(.leading)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color(uiColor: .tertiaryLabel))
        }
        .padding(16)
    }

    private func settingsValueRow(title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(uiColor: .label))
            Spacer()
            Text(value)
                .font(.system(size: 15))
                .foregroundColor(Color(uiColor: .secondaryLabel))
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color(uiColor: .tertiaryLabel))
        }
        .padding(16)
    }

    @AppStorage("app_language") private var appLanguage: String = "en"

    private var languageDisplayName: String {
        let code = appLanguage == "auto" ? (Locale.current.language.languageCode?.identifier ?? "en") : appLanguage
        if code.hasPrefix("zh") {
            return L10n.Language.chinese.localized
        } else {
            return L10n.Language.english.localized
        }
    }
}

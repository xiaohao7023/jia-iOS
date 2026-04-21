import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    private var isChinese: Bool {
        let savedLang = UserDefaults.standard.string(forKey: "app_language") ?? "en"
        let code = savedLang == "auto" ? (Locale.current.language.languageCode?.identifier ?? "en") : savedLang
        return code.hasPrefix("zh")
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Logo Area
                    VStack(spacing: 16) {
                        Image(systemName: "wallet.bifold.fill")
                            .font(.system(size: 64))
                            .foregroundColor(Color(hex: "#3A7BFF"))
                            .frame(width: 120, height: 120)
                            .background(
                                Circle()
                                    .fill(Color(uiColor: .secondarySystemBackground))
                            )
                        
                        Text(L10n.About.appName.localized)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                        
                        Text(L10n.About.version.localized(with: appVersion))
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "#64748B"))
                    }
                    .padding(.top, 20)
                    
                    // Info Cards
                    VStack(spacing: 12) {
                        infoRow(
                            icon: "envelope.fill",
                            title: L10n.About.contact.localized,
                            value: L10n.About.contactSubtitle.localized
                        )
                        .overlay(
                            Button(action: {
                                let email = "huangxiaohao7023@icloud.com"
                                if let url = URL(string: "mailto:\(email)") {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                Rectangle().fill(Color.clear)
                            }
                        )
                    }
                    
                    Text(L10n.About.copyright.localized)
                        .font(.system(size: 13))
                        .foregroundColor(Color(uiColor: .tertiaryLabel))
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                }
                .padding(20)
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
            .navigationTitle(L10n.About.title.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.Common.done.localized) { dismiss() }
                }
            }
        }
    }
    
    private func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(Color(hex: "#3A7BFF"))
                .frame(width: 36, height: 36)
                .background(Color(hex: "#3A7BFF").opacity(0.1))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                Text(value)
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "#64748B"))
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color(uiColor: .tertiaryLabel))
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemBackground))
        .cornerRadius(18)
    }
}

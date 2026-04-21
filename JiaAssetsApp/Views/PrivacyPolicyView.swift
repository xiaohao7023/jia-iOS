import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    
    private var isChinese: Bool {
        let savedLang = UserDefaults.standard.string(forKey: "app_language") ?? "en"
        let code = savedLang == "auto" ? (Locale.current.language.languageCode?.identifier ?? "en") : savedLang
        return code.hasPrefix("zh")
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if isChinese {
                        chineseContent
                    } else {
                        englishContent
                    }
                }
                .padding(20)
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
            .navigationTitle(L10n.Settings.privacyPolicy.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.Common.done.localized) { dismiss() }
                }
            }
        }
    }
    
    private var englishContent: some View {
        Group {
            policySection(
                title: "Introduction",
                content: "Jia Assets (\"we,\" \"our,\" or \"us\") is committed to protecting your privacy. This Privacy Policy explains how we handle your information when you use our iOS application."
            )
            
            policySection(
                title: "Data Collection",
                content: "We do not collect, transmit, or store any of your personal or financial data on our servers. All asset records, trend history, and application preferences are stored locally on your device using Apple's secure storage mechanisms (UserDefaults and app sandbox Documents directory)."
            )
            
            policySection(
                title: "Your Rights",
                content: "You have full control over your data. You can export your data to a JSON backup file at any time, or permanently delete all local data using the \"Delete All Data\" option in Settings."
            )
            
            policySection(
                title: "GDPR Compliance",
                content: "For users in the European Economic Area (EEA), we comply with the General Data Protection Regulation (GDPR). Since we do not process personal data on remote servers, there is no data transfer outside your device. You can exercise your right of access, portability, and erasure directly within the app."
            )
            
            policySection(
                title: "Third-Party Services",
                content: "Jia Assets does not integrate with third-party analytics, advertising, or tracking services. We do not use cookies or similar technologies."
            )
            
            policySection(
                title: "Changes to This Policy",
                content: "We may update this Privacy Policy from time to time. Any changes will be reflected in the app and the effective date will be updated accordingly."
            )
            
            policySection(
                title: "Contact Us",
                content: "If you have any questions about this Privacy Policy or your data, please contact us at huangxiaohao7023@icloud.com."
            )
            
            Text("Effective Date: April 2026")
                .font(.system(size: 13))
                .foregroundColor(Color(uiColor: .tertiaryLabel))
                .padding(.top, 8)
        }
    }
    
    private var chineseContent: some View {
        Group {
            policySection(
                title: "引言",
                content: "家财本（以下简称\"我们\"）重视您的隐私保护。本隐私政策说明您在使用我们的 iOS 应用时，我们如何处理您的信息。"
            )
            
            policySection(
                title: "数据收集",
                content: "我们不会收集、传输或在服务器上存储您的任何个人或财务数据。所有资产记录、趋势历史和应用偏好设置均仅存储在您的设备本地，通过 Apple 的安全存储机制（UserDefaults 和应用沙盒 Documents 目录）进行保存。"
            )
            
            policySection(
                title: "您的权利",
                content: "您对自己的数据拥有完全控制权。您可以随时将数据导出为 JSON 备份文件，也可以通过设置中的\"删除所有数据\"功能永久清除所有本地数据。"
            )
            
            policySection(
                title: "GDPR 合规声明",
                content: "对于欧洲经济区（EEA）的用户，我们遵守《通用数据保护条例》（GDPR）。由于我们不在远程服务器上处理个人数据，因此不存在数据向设备外部传输的情况。您可以直接在应用内行使访问权、可携带权和删除权。"
            )
            
            policySection(
                title: "第三方服务",
                content: "家财本不集成任何第三方分析、广告或追踪服务。我们不使用 Cookie 或类似技术。"
            )
            
            policySection(
                title: "政策变更",
                content: "我们可能会不时更新本隐私政策。任何变更都会在应用中体现，并更新生效日期。"
            )
            
            policySection(
                title: "联系我们",
                content: "如果您对本隐私政策或您的数据有任何疑问，请通过 huangxiaohao7023@icloud.com 与我们联系。"
            )
            
            Text("生效日期：2026 年 4 月")
                .font(.system(size: 13))
                .foregroundColor(Color(uiColor: .tertiaryLabel))
                .padding(.top, 8)
        }
    }
    
    private func policySection(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 17, weight: .bold))
            Text(content)
                .font(.system(size: 15))
                .foregroundColor(Color(hex: "#64748B"))
                .lineSpacing(4)
        }
    }
}

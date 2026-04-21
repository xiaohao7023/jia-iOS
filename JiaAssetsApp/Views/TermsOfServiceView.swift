import SwiftUI

struct TermsOfServiceView: View {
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
            .navigationTitle(L10n.Subscription.termsOfService.localized)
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
                title: "1. Acceptance of Terms",
                content: "By downloading and using HomeWorth (\"the App\"), you agree to these Terms of Service. If you do not agree, please do not use the App."
            )
            
            policySection(
                title: "2. Subscription & Billing",
                content: "HomeWorth offers auto-renewing subscriptions via Apple In-App Purchase. Payment will be charged to your Apple ID account. Subscription automatically renews unless cancelled at least 24 hours before the end of the current period. You can manage or cancel your subscription in App Store Settings."
            )
            
            policySection(
                title: "3. Free Trial",
                content: "New users may be eligible for a 7-day free trial for the yearly subscription. The trial converts to a paid subscription unless cancelled before the trial ends."
            )
            
            policySection(
                title: "4. Data & Privacy",
                content: "All your asset data is stored locally on your device. We do not collect, transmit, or store your personal or financial data on remote servers. You are responsible for backing up your own data."
            )
            
            policySection(
                title: "5. Disclaimer",
                content: "WealthKeeper is a personal finance tool for awareness only. It does not provide investment advice, tax advice, or financial planning services. Always consult a qualified professional for financial decisions."
            )
            
            policySection(
                title: "6. Changes to Terms",
                content: "We may update these Terms from time to time. Continued use of the App after changes constitutes acceptance of the updated Terms."
            )
            
            Text("Last Updated: April 2026")
                .font(.system(size: 13))
                .foregroundColor(Color(uiColor: .tertiaryLabel))
                .padding(.top, 8)
        }
    }
    
    private var chineseContent: some View {
        Group {
            policySection(
                title: "1. 接受条款",
                content: "下载并使用 HomeWorth（以下简称「本应用」），即表示您同意本服务条款。如果您不同意，请勿使用本应用。"
            )
            
            policySection(
                title: "2. 订阅与计费",
                content: "HomeWorth 通过 Apple 应用内购买提供自动续订订阅。费用将从您的 Apple ID 账户中扣除。订阅将在当前周期结束前至少 24 小时取消的情况下自动续订。您可以在 App Store 设置中管理或取消订阅。"
            )
            
            policySection(
                title: "3. 免费试用",
                content: "新用户可能有资格享受年订阅的 7 天免费试用。除非在试用期结束前取消，否则试用将转为付费订阅。"
            )
            
            policySection(
                title: "4. 数据与隐私",
                content: "您的所有资产数据仅存储在设备本地。我们不会在远程服务器上收集、传输或存储您的个人或财务数据。您有责任自行备份数据。"
            )
            
            policySection(
                title: "5. 免责声明",
                content: "本应用仅为个人财务认知工具，不提供投资建议、税务建议或财务规划服务。重大财务决策请咨询合格专业人士。"
            )
            
            policySection(
                title: "6. 条款变更",
                content: "我们可能会不时更新本服务条款。变更后继续使用本应用即表示接受更新后的条款。"
            )
            
            Text("最后更新：2026 年 4 月")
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

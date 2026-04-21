import Foundation
import SwiftUI
import Combine

extension Notification.Name {
    static let showSubscriptionSheet = Notification.Name("showSubscriptionSheet")
}

final class AssetStore: ObservableObject {
    @Published var assets: [Asset] = []
    @Published var trend: [TrendPoint] = []
    @Published var showAmount = true
    @Published var showAddTip = false
    @Published var chartScope: ChartScope = .all
    @Published var highlightFAB = false
    @Published var showSubscriptionTip = false
    @Published var showSubscriptionSheetOnce = false
    
    // Currency manager for formatting
    var currencyManager: CurrencyManager { CurrencyManager.shared }
    
    // MARK: - Subscription / Free Tier
    
    @Published var isPremium: Bool = IAPManager.shared.isSubscribed
    private var cancellables = Set<AnyCancellable>()
    
    var canAddAsset: Bool {
        true
    }

    private let assetsKey = "jia-assets.json"
    private let trendKey = "jia-trend.json"
    private let showAmountKey = "jia-show-amount"
    private let tipKey = "jia-tip-shown"
    private let guideStateKey = "jia-guide-state"
    private let highlightFABKey = "jia-highlight-fab"
    private let subscriptionTipLastShownKey = "jia-subscription-tip-last-shown"
    private let subscriptionSheetLastShownKey = "jia-subscription-sheet-last-shown"
    private let hasOpenedAppBeforeKey = "jia-has-opened-app"

    private enum GuideState: String {
        case initial
        case skipped
        case completed
    }

    init() {
        load()
        
        IAPManager.shared.$isSubscribed
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isSubscribed in
                self?.isPremium = isSubscribed
            }
            .store(in: &cancellables)
    }

    func load() {
        assets = loadJSON(file: assetsKey) ?? []
        trend = loadJSON(file: trendKey) ?? []
        #if DEBUG
        if assets.isEmpty {
            loadDemoData()
        }
        #endif
        if let stored = UserDefaults.standard.object(forKey: showAmountKey) as? Bool {
            showAmount = stored
        }
        let tipShown = UserDefaults.standard.bool(forKey: tipKey)
        showAddTip = !tipShown
        highlightFAB = UserDefaults.standard.bool(forKey: highlightFABKey)
        if trend.isEmpty, !assets.isEmpty {
            recordTrend(saveAfterward: true)
        }
        checkSubscriptionTipEligibility()
    }

    #if DEBUG
    private func loadDemoData() {
        let calendar = Calendar.current
        let now = Date()

        // Start from Jan 2024, monthly data points, up to April 2026
        let startDate = calendar.date(from: DateComponents(year: 2024, month: 1, day: 1))!
        let endMonth = (2026 - 2024) * 12 + 4 // April 2026 = +28 months from Jan 2024

        // Base values that grow slowly over time with a realistic upward trend + noise
        // Jan 2024 ~$1.1M, April 2026 ~$1.32M, slow compound growth with volatility
        var runningTotal = 1_080_000.0
        var runningCash = 180_000.0
        var runningFixed = 780_000.0
        var runningInvestment = 140_000.0
        var runningDebt = 20_000.0

        trend = (0..<endMonth).map { monthIndex in
            let date = calendar.date(byAdding: .month, value: monthIndex, to: startDate)!

            // Simulate gradual growth: ~8% annual on total assets, offset by debt payments
            let monthlyGrowth = Double.random(in: -0.015...0.018) // slight downward bias with bigger upside
            let hasCrash = (monthIndex == 8 || monthIndex == 20) // 2024 Oct, 2025 Oct: market dips
            let hasBigUp = (monthIndex == 12 || monthIndex == 18 || monthIndex == 25) // big up months

            let crashMult = hasCrash ? 0.88 : 1.0
            let upMult: Double = hasBigUp ? 1.06 : 1.0
            let drift = 1.0 + monthlyGrowth

            runningTotal = runningTotal * drift * crashMult * upMult
            runningCash = runningCash * (1.0 + Double.random(in: -0.01...0.012))
            runningFixed = runningFixed * (1.0 + Double.random(in: 0.001...0.004)) // slow appraisal rise
            runningInvestment = runningInvestment * drift * crashMult * upMult
            runningDebt = max(0, runningDebt - Double.random(in: 2000...5000)) // gradual debt paydown

            return TrendPoint(
                time: date,
                total: runningTotal,
                cash: runningCash,
                fixed: runningFixed,
                investment: runningInvestment,
                debt: runningDebt
            )
        }

        assets = [
            Asset(id: UUID().uuidString, name: "Chase Savings", amount: 95_000, type: .cash, subtype: "savings-account", notes: "", createdAt: calendar.date(byAdding: .day, value: -30, to: now)!, updatedAt: now, history: []),
            Asset(id: UUID().uuidString, name: "Cash Reserve", amount: 15_000, type: .cash, subtype: "digital-wallet", notes: "", createdAt: calendar.date(byAdding: .day, value: -20, to: now)!, updatedAt: now, history: []),
            Asset(id: UUID().uuidString, name: "Primary Home", amount: 890_000, type: .fixed, subtype: "primary-home", notes: "", createdAt: calendar.date(byAdding: .day, value: -90, to: now)!, updatedAt: now, history: []),
            Asset(id: UUID().uuidString, name: "S&P 500 Index Fund", amount: 115_000, type: .investment, subtype: "fund", notes: "", createdAt: calendar.date(byAdding: .day, value: -60, to: now)!, updatedAt: now, history: []),
            Asset(id: UUID().uuidString, name: "Tesla Stock", amount: 48_000, type: .investment, subtype: "stock", notes: "", createdAt: calendar.date(byAdding: .day, value: -45, to: now)!, updatedAt: now, history: []),
            Asset(id: UUID().uuidString, name: "Bond Fund", amount: 42_000, type: .investment, subtype: "bond", notes: "", createdAt: calendar.date(byAdding: .day, value: -30, to: now)!, updatedAt: now, history: []),
            Asset(id: UUID().uuidString, name: "Mortgage", amount: -380_000, type: .debt, subtype: "mortgage", notes: "", createdAt: calendar.date(byAdding: .day, value: -365, to: now)!, updatedAt: now, history: []),
            Asset(id: UUID().uuidString, name: "Car Loan", amount: -18_000, type: .debt, subtype: "car-loan", notes: "", createdAt: calendar.date(byAdding: .day, value: -120, to: now)!, updatedAt: now, history: []),
            Asset(id: UUID().uuidString, name: "Student Loan", amount: -12_000, type: .debt, subtype: "credit-debt", notes: "", createdAt: calendar.date(byAdding: .day, value: -200, to: now)!, updatedAt: now, history: []),
        ]

        save()
    }
    #endif

    func save() {
        saveJSON(assets, file: assetsKey)
        saveJSON(trend, file: trendKey)
        UserDefaults.standard.set(showAmount, forKey: showAmountKey)
        UserDefaults.standard.set(highlightFAB, forKey: highlightFABKey)
    }

    func addAsset(_ asset: Asset) {
        let isFirst = assets.isEmpty
        assets.insert(asset, at: 0)
        showAmount = true
        if isFirst {
            showAddTip = true
            UserDefaults.standard.set(true, forKey: tipKey)
        }
        clearFABHighlight()
        recordTrend(saveAfterward: true)
    }

    func updateAsset(_ asset: Asset) {
        guard let index = assets.firstIndex(where: { $0.id == asset.id }) else { return }
        assets[index] = asset
        showAmount = true
        recordTrend(saveAfterward: true)
    }

    func deleteAsset(_ id: String) {
        assets.removeAll { $0.id == id }
        recordTrend(saveAfterward: true)
    }

    func toggleAmountVisibility() {
        showAmount.toggle()
        UserDefaults.standard.set(showAmount, forKey: showAmountKey)
    }

    func dismissTip() {
        showAddTip = false
        UserDefaults.standard.set(true, forKey: tipKey)
    }

    func dismissSubscriptionTip() {
        showSubscriptionTip = false
    }

    func checkSubscriptionTipEligibility() {
        guard !isPremium else {
            showSubscriptionTip = false
            return
        }
        
        // Show tip at most once every 3 days for non-subscribed users with assets
        let lastShown = UserDefaults.standard.object(forKey: subscriptionTipLastShownKey) as? Date
        let minInterval: TimeInterval = 3 * 24 * 60 * 60
        
        if lastShown == nil || Date().timeIntervalSince(lastShown!) > minInterval {
            showSubscriptionTip = true
            UserDefaults.standard.set(Date(), forKey: subscriptionTipLastShownKey)
        }
    }

    // Called on every app open (not first time — that's handled by guide)
    func checkSubscriptionSheetOnOpen() {
        guard !isPremium else { return }

        // Skip if this is the first time opening the app (guide handles that)
        let hasOpenedBefore = UserDefaults.standard.bool(forKey: hasOpenedAppBeforeKey)
        if !hasOpenedBefore {
            UserDefaults.standard.set(true, forKey: hasOpenedAppBeforeKey)
            return
        }

        // Show the subscription sheet at most once per 7 days
        let lastShown = UserDefaults.standard.object(forKey: subscriptionSheetLastShownKey) as? Date
        let minInterval: TimeInterval = 7 * 24 * 60 * 60
        if lastShown == nil || Date().timeIntervalSince(lastShown!) > minInterval {
            showSubscriptionSheetOnce = true
            UserDefaults.standard.set(Date(), forKey: subscriptionSheetLastShownKey)
        }
    }

    func dismissSubscriptionSheetOnce() {
        showSubscriptionSheetOnce = false
    }

    func totalAmount() -> Double {
        totalsByType().values.reduce(0, +)
    }

    func getRecordDaysText() -> String {
        guard let first = trend.first else { return L10n.Home.recordDaysEmpty.localized }
        let days = max(1, (Calendar.current.dateComponents([.day], from: first.time, to: Date()).day ?? 0) + 1)
        return L10n.Home.recordDays.localized(with: days)
    }
    
    func deleteAllData() {
        assets.removeAll()
        trend.removeAll()
        showAmount = true
        showAddTip = false
        highlightFAB = false
        chartScope = .all
        UserDefaults.standard.removeObject(forKey: showAmountKey)
        UserDefaults.standard.removeObject(forKey: tipKey)
        UserDefaults.standard.removeObject(forKey: guideStateKey)
        UserDefaults.standard.removeObject(forKey: highlightFABKey)
        UserDefaults.standard.removeObject(forKey: subscriptionTipLastShownKey)
        let docs = documentsURL()
        try? FileManager.default.removeItem(at: docs.appendingPathComponent(assetsKey))
        try? FileManager.default.removeItem(at: docs.appendingPathComponent(trendKey))
    }

    func totalsByType() -> [AssetType: Double] {
        var result = Dictionary(uniqueKeysWithValues: AssetType.allCases.map { ($0, 0.0) })
        for asset in assets {
            result[asset.type, default: 0] += asset.amount
        }
        return result
    }

    func structureTotal() -> Double {
        totalsByType().values.reduce(0) { $0 + abs($1) }
    }

    func percentages() -> [AssetType: Int] {
        let totals = totalsByType()
        let base = max(structureTotal(), 1)
        return Dictionary(uniqueKeysWithValues: AssetType.allCases.map { type in
            (type, Int(round(abs(totals[type, default: 0]) / base * 100)))
        })
    }

    func filteredAssets(type: AssetType) -> [Asset] {
        assets
            .filter { $0.type == type }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    func subtypeLabel(type: AssetType, value: String) -> String {
        subtypes(for: type).first(where: { $0.value == value })?.label ?? "--"
    }

    func subtypes(for type: AssetType) -> [SubtypeOption] {
        switch type {
        case .cash: return Self.cashSubtypes
        case .fixed: return Self.fixedSubtypes
        case .investment: return Self.investmentSubtypes
        case .debt: return Self.debtSubtypes
        }
    }

    func shortDate(_ date: Date) -> String {
        let comps = Calendar.current.dateComponents([.month, .day], from: date)
        return "\(comps.month ?? 0).\(comps.day ?? 0)"
    }

    func trendLabels() -> [String] {
        let source = sampledTrendPoints(scope: chartScope)
        return source.map { trendLabel($0.time) }
    }

    func trendValues(scope: ChartScope) -> [Double] {
        sampledTrendPoints(scope: scope).map { trendValue(for: scope, point: $0) }
    }

    func trendColor(scope: ChartScope) -> Color {
        scope.color
    }

    func compositionLegend(scope: ChartScope) -> [(label: String, value: Int, color: Color)] {
        switch scope {
        case .all:
            let totals = totalsByType()
            let base = max(structureTotal(), 1)
            return AssetType.allCases.compactMap { type in
                let amount = abs(totals[type, default: 0])
                guard amount > 0 else { return nil }
                return (type.title, Int(round(amount / base * 100)), Color(hex: type.colorHex))
            }
        case .cash, .fixed, .investment, .debt:
            let type = assetType(for: scope)
            let list = filteredAssets(type: type)
            let base = max(list.reduce(0) { $0 + abs($1.amount) }, 1)
            return subtypes(for: type).compactMap { option in
                let amount = list.filter { $0.subtype == option.value }.reduce(0) { $0 + abs($1.amount) }
                guard amount > 0 else { return nil }
                return (option.label, Int(round(amount / base * 100)), subtypeColor(type: type, index: subtypes(for: type).firstIndex(of: option) ?? 0))
            }
        }
    }

    func compositionParts(scope: ChartScope) -> [(Color, Double)] {
        let legend = compositionLegend(scope: scope)
        if legend.isEmpty { return [(scope.color, 100)] }
        return legend.map { ($0.color, Double($0.value)) }
    }

    func shouldPresentGuide() -> Bool {
        let state = UserDefaults.standard.string(forKey: guideStateKey) ?? GuideState.initial.rawValue
        return state == GuideState.initial.rawValue && assets.isEmpty
    }

    func skipGuide() {
        UserDefaults.standard.set(GuideState.skipped.rawValue, forKey: guideStateKey)
    }

    func completeGuide() {
        UserDefaults.standard.set(GuideState.completed.rawValue, forKey: guideStateKey)
    }

    func reopenGuide() {
        UserDefaults.standard.set(GuideState.initial.rawValue, forKey: guideStateKey)
    }

    func hasLocalAssessmentData() -> Bool {
        assets.contains { abs($0.amount) > 0.000001 }
    }

    func buildCheckupReportFromLocalData() -> CheckupReport {
        let totals = totalsByType()
        return buildCheckupReport(
            cash: totals[.cash, default: 0],
            investment: totals[.investment, default: 0],
            fixed: totals[.fixed, default: 0],
            debt: abs(totals[.debt, default: 0]),
            estimateTip: L10n.Checkup.localEstimateTip.localized
        )
    }

    func buildCheckupReport(cash: Double, investment: Double, fixed: Double, debt: Double, estimateTip: String) -> CheckupReport {
        let totalAsset = cash + investment + fixed
        let totalDebt = debt
        let netAsset = totalAsset - totalDebt
        let debtRatio = totalAsset > 0 ? totalDebt / totalAsset * 100 : 0
        let cashRatio = totalAsset > 0 ? cash / totalAsset * 100 : 0
        let investRatio = totalAsset > 0 ? investment / totalAsset * 100 : 0
        let style = checkupStyle(debtRatio: debtRatio, cashRatio: cashRatio, investRatio: investRatio)

        return CheckupReport(
            estimateTip: estimateTip,
            assetStyle: style,
            summary: checkupSummary(style: style, investRatio: investRatio),
            insight: checkupInsight(style: style, debtRatio: debtRatio, cashRatio: cashRatio, investRatio: investRatio, netAsset: netAsset),
            metrics: [
                .init(label: L10n.Checkup.totalAssets.localized, value: formatCurrencyShort(totalAsset * (currencyManager.currentCurrency.id == "CNY" ? 10000 : 1))),
                .init(label: L10n.Checkup.totalDebt.localized, value: formatCurrencyShort(totalDebt * (currencyManager.currentCurrency.id == "CNY" ? 10000 : 1))),
                .init(label: L10n.Checkup.netAssets.localized, value: formatCurrencyShort(netAsset * (currencyManager.currentCurrency.id == "CNY" ? 10000 : 1))),
                .init(label: L10n.Checkup.debtRatio.localized, value: String(format: "%.1f%%", debtRatio))
            ],
            segments: [
                .init(label: L10n.Category.cash.localized, value: cash, color: Color(hex: AssetType.cash.colorHex), percentText: percentText(cash, total: totalAsset)),
                .init(label: L10n.Category.investment.localized, value: investment, color: Color(hex: AssetType.investment.colorHex), percentText: percentText(investment, total: totalAsset)),
                .init(label: L10n.Category.fixed.localized, value: fixed, color: Color(hex: AssetType.fixed.colorHex), percentText: percentText(fixed, total: totalAsset))
            ],
            adviceList: checkupAdvice(style: style, debtRatio: debtRatio, cashRatio: cashRatio, investRatio: investRatio),
            completedAt: Date()
        )
    }

    func startRecordFromCheckup() {
        highlightFAB = true
        UserDefaults.standard.set(true, forKey: highlightFABKey)
    }

    func clearFABHighlight() {
        highlightFAB = false
        UserDefaults.standard.removeObject(forKey: highlightFABKey)
    }

    func makeBackupDocument() throws -> BackupFileDocument {
        let payload = BackupPayload(
            version: "1.0",
            app: "jia-ios",
            exportedAt: Date(),
            assets: assets,
            trend: trend,
            meta: .init(
                showAmount: showAmount,
                guideState: UserDefaults.standard.string(forKey: guideStateKey) ?? GuideState.initial.rawValue,
                highlightedFAB: highlightFAB
            )
        )
        return try BackupFileDocument(payload: payload)
    }

    func importBackup(from document: BackupFileDocument) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let payload = try decoder.decode(BackupPayload.self, from: document.data)
        assets = payload.assets
        trend = payload.trend
        showAmount = payload.meta.showAmount
        highlightFAB = payload.meta.highlightedFAB
        UserDefaults.standard.set(showAmount, forKey: showAmountKey)
        UserDefaults.standard.set(payload.meta.guideState, forKey: guideStateKey)
        if highlightFAB {
            UserDefaults.standard.set(true, forKey: highlightFABKey)
        } else {
            UserDefaults.standard.removeObject(forKey: highlightFABKey)
        }
        save()
    }

    private func assetType(for scope: ChartScope) -> AssetType {
        switch scope {
        case .all, .cash: return .cash
        case .fixed: return .fixed
        case .investment: return .investment
        case .debt: return .debt
        }
    }

    private func sampledTrendPoints(scope: ChartScope) -> [TrendPoint] {
        let source = trend.isEmpty ? [TrendPoint(time: Date(), total: totalAmount(), cash: totalsByType()[.cash, default: 0], fixed: totalsByType()[.fixed, default: 0], investment: totalsByType()[.investment, default: 0], debt: totalsByType()[.debt, default: 0])] : trend
        if source.count <= 5 { return source }
        let last = source.count - 1
        return (0..<5).map { index in
            let pointIndex = Int(round(Double(last) * Double(index) / 4.0))
            return source[pointIndex]
        }
    }

    private func trendValue(for scope: ChartScope, point: TrendPoint) -> Double {
        switch scope {
        case .all: return point.total
        case .cash: return point.cash
        case .fixed: return point.fixed
        case .investment: return point.investment
        case .debt: return point.debt
        }
    }

    private func trendLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter.string(from: date)
    }

    private func recordTrend(saveAfterward: Bool) {
        let totals = totalsByType()
        trend.append(
            TrendPoint(
                time: Date(),
                total: totals.values.reduce(0, +),
                cash: totals[.cash, default: 0],
                fixed: totals[.fixed, default: 0],
                investment: totals[.investment, default: 0],
                debt: totals[.debt, default: 0]
            )
        )
        if saveAfterward { save() }
    }

    private func documentsURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private func loadJSON<T: Decodable>(file: String) -> T? {
        let url = documentsURL().appendingPathComponent(file)
        guard let data = try? Data(contentsOf: url) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let value = try? decoder.decode(T.self, from: data) {
            return value
        }
        let legacyDecoder = JSONDecoder()
        return try? legacyDecoder.decode(T.self, from: data)
    }

    private func saveJSON<T: Encodable>(_ value: T, file: String) {
        let url = documentsURL().appendingPathComponent(file)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(value) {
            try? data.write(to: url, options: .atomic)
        }
    }

    private func subtypeColor(type: AssetType, index: Int) -> Color {
        let palettes: [AssetType: [String]] = [
            .cash: ["#3A7BFF", "#5A96FF", "#7BAEFF", "#9DC4FF", "#BEDAFF", "#D7E9FF", "#E6F1FF", "#A4BDF3"],
            .fixed: ["#667EEA", "#7B90F0", "#90A2F5", "#A7B4F8", "#BBC5FB", "#D0D9FD", "#E2E9FF", "#9BA6E8", "#C8D0F7"],
            .investment: ["#37C8A9", "#53D1B6", "#70D8C2", "#8DE0CE", "#ABE8DA", "#C8F0E7", "#E1F8F2", "#63BDA9", "#95D9CA", "#B8E7DD", "#DDF7F0"],
            .debt: ["#FF8A65", "#FF9F80", "#FFB39B", "#FFC7B5", "#FFD8CC", "#FFE7E0"]
        ]
        let palette = palettes[type] ?? [type.colorHex]
        return Color(hex: palette[index % palette.count])
    }

    private func formatCurrency(_ value: Double) -> String {
        return currencyManager.formatAmount(value)
    }
    
    private func formatCurrencyShort(_ value: Double) -> String {
        let currency = currencyManager.currentCurrency
        let symbol = currency.symbol
        
        // For CNY, use traditional Chinese units
        if currency.id == "CNY" {
            if value >= 10000 {
                return "\(symbol)\(Int(round(value / 10000)))万"
            } else {
                return "\(symbol)\(Int(round(value)))"
            }
        }
        
        // For other currencies, use K/M/B notation
        let absValue = abs(value)
        if absValue >= 1_000_000_000 {
            return "\(symbol)\(String(format: "%.1f", value / 1_000_000_000))B"
        } else if absValue >= 1_000_000 {
            return "\(symbol)\(String(format: "%.1f", value / 1_000_000))M"
        } else if absValue >= 1_000 {
            return "\(symbol)\(String(format: "%.0f", value / 1_000))K"
        } else {
            return "\(symbol)\(Int(round(value)))"
        }
    }

    private func percentText(_ part: Double, total: Double) -> String {
        guard total > 0 else { return "0%" }
        return "\(Int(round(part / total * 100)))%"
    }

    private func checkupStyle(debtRatio: Double, cashRatio: Double, investRatio: Double) -> CheckupStyle {
        if debtRatio > 60 {
            return .init(key: "pressure", label: L10n.CheckupStyle.pressureLabel.localized, desc: L10n.CheckupStyle.pressureDesc.localized)
        }
        if debtRatio > 0 && cashRatio < 20 {
            return .init(key: "tight", label: L10n.CheckupStyle.tightLabel.localized, desc: L10n.CheckupStyle.tightDesc.localized)
        }
        if cashRatio > 50 {
            return .init(key: "conservative", label: L10n.CheckupStyle.conservativeLabel.localized, desc: L10n.CheckupStyle.conservativeDesc.localized)
        }
        if investRatio > 50 {
            return .init(key: "growth", label: L10n.CheckupStyle.growthLabel.localized, desc: L10n.CheckupStyle.growthDesc.localized)
        }
        return .init(key: "balanced", label: L10n.CheckupStyle.balancedLabel.localized, desc: L10n.CheckupStyle.balancedDesc.localized)
    }

    private func checkupSummary(style: CheckupStyle, investRatio: Double) -> String {
        switch style.key {
        case "pressure": return L10n.CheckupSummary.pressure.localized
        case "tight": return L10n.CheckupSummary.tight.localized
        case "conservative": return L10n.CheckupSummary.conservative.localized
        case "growth": return L10n.CheckupSummary.growth.localized
        default:
            if investRatio == 0 {
                return L10n.CheckupSummary.balancedNoInvest.localized
            }
            return L10n.CheckupSummary.balanced.localized
        }
    }

    private func checkupInsight(style: CheckupStyle, debtRatio: Double, cashRatio: Double, investRatio: Double, netAsset: Double) -> String {
        if debtRatio > 60 {
            return L10n.CheckupInsight.pressure.localized
        }
        if debtRatio > 0 && cashRatio < 20 {
            return L10n.CheckupInsight.tight.localized
        }
        if style.key == "conservative" {
            return L10n.CheckupInsight.conservative.localized
        }
        if style.key == "growth" {
            return L10n.CheckupInsight.growth.localized
        }
        if investRatio == 0 && netAsset > 0 {
            return L10n.CheckupInsight.balancedNoInvest.localized
        }
        return L10n.CheckupInsight.balanced.localized
    }

    private func checkupAdvice(style: CheckupStyle, debtRatio: Double, cashRatio: Double, investRatio: Double) -> [String] {
        switch style.key {
        case "pressure":
            return [
                L10n.CheckupAdvice.pressure1.localized(with: String(format: "%.1f", debtRatio)),
                L10n.CheckupAdvice.pressure2.localized,
                L10n.CheckupAdvice.pressure3.localized
            ]
        case "tight":
            return [
                L10n.CheckupAdvice.tight1.localized,
                L10n.CheckupAdvice.tight2.localized,
                L10n.CheckupAdvice.tight3.localized
            ]
        case "conservative":
            return [
                L10n.CheckupAdvice.conservative1.localized,
                L10n.CheckupAdvice.conservative2.localized(with: String(format: "%.1f", cashRatio)),
                L10n.CheckupAdvice.conservative3.localized
            ]
        case "growth":
            return [
                L10n.CheckupAdvice.growth1.localized(with: String(format: "%.1f", investRatio)),
                L10n.CheckupAdvice.growth2.localized,
                L10n.CheckupAdvice.growth3.localized
            ]
        default:
            return [
                L10n.CheckupAdvice.balanced1.localized,
                L10n.CheckupAdvice.balanced2.localized,
                L10n.CheckupAdvice.balanced3.localized
            ]
        }
    }
}

extension AssetStore {
    static var cashSubtypes: [SubtypeOption] { [
        .init(value: "savings-account", label: L10n.Subtype.savingsAccount.localized),
        .init(value: "time-deposit", label: L10n.Subtype.timeDeposit.localized),
        .init(value: "digital-wallet", label: L10n.Subtype.digitalWallet.localized),
        .init(value: "cash", label: L10n.Subtype.cash.localized),
        .init(value: "credit-card", label: L10n.Subtype.creditCard.localized),
        .init(value: "prepaid", label: L10n.Subtype.prepaid.localized),
        .init(value: "receivable", label: L10n.Subtype.receivable.localized),
        .init(value: "other", label: L10n.Subtype.otherCash.localized)
    ] }

    static var fixedSubtypes: [SubtypeOption] { [
        .init(value: "primary-home", label: L10n.Subtype.primaryHome.localized),
        .init(value: "investment-property", label: L10n.Subtype.investmentProperty.localized),
        .init(value: "vehicle", label: L10n.Subtype.vehicle.localized),
        .init(value: "home-equipment", label: L10n.Subtype.homeEquipment.localized),
        .init(value: "jewelry", label: L10n.Subtype.jewelry.localized),
        .init(value: "collectibles", label: L10n.Subtype.collectibles.localized),
        .init(value: "production-equipment", label: L10n.Subtype.productionEquipment.localized),
        .init(value: "land-rights", label: L10n.Subtype.landRights.localized),
        .init(value: "other", label: L10n.Subtype.otherFixed.localized)
    ] }

    static var investmentSubtypes: [SubtypeOption] { [
        .init(value: "stock", label: L10n.Subtype.stock.localized),
        .init(value: "fund", label: L10n.Subtype.fund.localized),
        .init(value: "bond", label: L10n.Subtype.bond.localized),
        .init(value: "bank-product", label: L10n.Subtype.bankProduct.localized),
        .init(value: "insurance", label: L10n.Subtype.insurance.localized),
        .init(value: "crypto", label: L10n.Subtype.crypto.localized),
        .init(value: "trust", label: L10n.Subtype.trust.localized),
        .init(value: "private-equity", label: L10n.Subtype.privateEquity.localized),
        .init(value: "precious-metals", label: L10n.Subtype.preciousMetals.localized),
        .init(value: "fx", label: L10n.Subtype.fx.localized),
        .init(value: "other", label: L10n.Subtype.otherInvestment.localized)
    ] }

    static var debtSubtypes: [SubtypeOption] { [
        .init(value: "mortgage", label: L10n.Subtype.mortgage.localized),
        .init(value: "car-loan", label: L10n.Subtype.carLoan.localized),
        .init(value: "credit-debt", label: L10n.Subtype.creditDebt.localized),
        .init(value: "consumer-loan", label: L10n.Subtype.consumerLoan.localized),
        .init(value: "personal-loan", label: L10n.Subtype.personalLoan.localized),
        .init(value: "other", label: L10n.Subtype.otherDebt.localized)
    ] }
}

import SwiftUI
import UIKit
import StoreKit

struct CheckupFlowView: View {
    @EnvironmentObject var store: AssetStore
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.dismiss) private var dismiss
    @StateObject private var iap = IAPManager.shared

    let startAtQuestions: Bool

    @State private var stage: Stage = .intro
    @State private var currentIndex = 0
    @State private var answers: [String: Double] = [:]
    @State private var sliderValue = 0.0
    @State private var report: CheckupReport?
    @State private var showRestoreAlert = false

    private enum Stage {
        case intro
        case question
        case report
    }

    private let sliderMax = 1000.0

    // Dynamic questions based on currency
    private var questions: [CheckupQuestion] {
        let isCNY = currencyManager.currentCurrency.id == "CNY"

        if isCNY {
            // Chinese market values (in 万)
            return [
                .init(
                    key: "cash",
                    mode: .slider,
                    title: L10n.Checkup.questionCash.localized,
                    defaultSlider: 500,
                    anchors: [
                        .init(ratio: 0, label: "0"),
                        .init(ratio: 0.25, label: "5万"),
                        .init(ratio: 0.5, label: "20万"),
                        .init(ratio: 0.75, label: "50万"),
                        .init(ratio: 1, label: "100万+")
                    ],
                    options: []
                ),
                .init(
                    key: "invest",
                    mode: .slider,
                    title: L10n.Checkup.questionInvest.localized,
                    defaultSlider: 250,
                    anchors: [
                        .init(ratio: 0, label: "0"),
                        .init(ratio: 0.25, label: "5万"),
                        .init(ratio: 0.5, label: "20万"),
                        .init(ratio: 0.75, label: "50万"),
                        .init(ratio: 1, label: "100万+")
                    ],
                    options: []
                ),
                .init(
                    key: "fixed",
                    mode: .options,
                    title: L10n.Checkup.questionFixed.localized,
                    defaultSlider: 0,
                    anchors: [],
                    options: [
                        .init(label: L10n.CheckupOption.fixedNone.localized, value: 0),
                        .init(label: L10n.CheckupOption.fixedLow.localized, value: 150),
                        .init(label: L10n.CheckupOption.fixedMid.localized, value: 550),
                        .init(label: L10n.CheckupOption.fixedHigh.localized, value: 1000)
                    ]
                ),
                .init(
                    key: "debt",
                    mode: .options,
                    title: L10n.Checkup.questionDebt.localized,
                    defaultSlider: 0,
                    anchors: [],
                    options: [
                        .init(label: L10n.CheckupOption.debtNone.localized, value: 0),
                        .init(label: L10n.CheckupOption.debtLow.localized, value: 50),
                        .init(label: L10n.CheckupOption.debtMid.localized, value: 200),
                        .init(label: L10n.CheckupOption.debtHigh.localized, value: 450)
                    ]
                )
            ]
        } else {
            // International market values (in local currency, e.g., USD)
            return [
                .init(
                    key: "cash",
                    mode: .slider,
                    title: L10n.Checkup.questionCash.localized,
                    defaultSlider: 500,
                    anchors: [
                        .init(ratio: 0, label: "0"),
                        .init(ratio: 0.25, label: "$10K"),
                        .init(ratio: 0.5, label: "$50K"),
                        .init(ratio: 0.75, label: "$150K"),
                        .init(ratio: 1, label: "$500K+")
                    ],
                    options: []
                ),
                .init(
                    key: "invest",
                    mode: .slider,
                    title: L10n.Checkup.questionInvest.localized,
                    defaultSlider: 250,
                    anchors: [
                        .init(ratio: 0, label: "0"),
                        .init(ratio: 0.25, label: "$10K"),
                        .init(ratio: 0.5, label: "$50K"),
                        .init(ratio: 0.75, label: "$150K"),
                        .init(ratio: 1, label: "$500K+")
                    ],
                    options: []
                ),
                .init(
                    key: "fixed",
                    mode: .options,
                    title: L10n.Checkup.questionFixed.localized,
                    defaultSlider: 0,
                    anchors: [],
                    options: [
                        .init(label: L10n.CheckupOption.fixedNone.localized, value: 0),
                        .init(label: L10n.CheckupOption.fixedLow.localized, value: 150),
                        .init(label: L10n.CheckupOption.fixedMid.localized, value: 400),
                        .init(label: L10n.CheckupOption.fixedHigh.localized, value: 750)
                    ]
                ),
                .init(
                    key: "debt",
                    mode: .options,
                    title: L10n.Checkup.questionDebt.localized,
                    defaultSlider: 0,
                    anchors: [],
                    options: [
                        .init(label: L10n.CheckupOption.debtNone.localized, value: 0),
                        .init(label: L10n.CheckupOption.debtLow.localized, value: 25),
                        .init(label: L10n.CheckupOption.debtMid.localized, value: 150),
                        .init(label: L10n.CheckupOption.debtHigh.localized, value: 400)
                    ]
                )
            ]
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                switch stage {
                case .intro:
                    introView
                case .question:
                    questionView
                case .report:
                    reportView
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(L10n.Common.close.localized) { dismiss() }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .alert(L10n.Subscription.purchaseSuccessTitle.localized, isPresented: Binding(
            get: { iap.purchaseSuccess },
            set: { if !$0 { iap.purchaseSuccess = false } }
        )) {
            Button(L10n.Common.done.localized) { dismiss() }
        } message: {
            Text(L10n.Subscription.purchaseSuccessMessage.localized)
        }
        .alert(L10n.Common.error.localized, isPresented: Binding(
            get: { iap.errorMessage != nil },
            set: { if !$0 { iap.errorMessage = nil } }
        )) {
            Button(L10n.Common.done.localized) {}
        } message: {
            Text(iap.errorMessage ?? "")
        }
        .alert(L10n.Subscription.restoredTitle.localized, isPresented: $showRestoreAlert) {
            Button(L10n.Common.done.localized) {}
        } message: {
            Text(L10n.Subscription.restoredMessage.localized)
        }
        .onAppear {
            if startAtQuestions {
                startCheckup()
            }
        }
    }

    private var introView: some View {
        VStack(alignment: .leading, spacing: 24) {
            Spacer()

            Text(L10n.Checkup.welcomeTitle.localized)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color(hex: "#3A7BFF"))

            Text(L10n.Checkup.welcomeDesc.localized)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundColor(Color(hex: "#1F2A44"))

            Spacer()

            VStack(spacing: 12) {
                Button(action: { startCheckup() }) {
                    Text(L10n.Checkup.start.localized)
                        .font(.system(size: 17, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color(hex: "#3A7BFF"))
                        .foregroundColor(.white)
                        .cornerRadius(24)
                        .shadow(color: Color(hex: "#3A7BFF").opacity(0.25), radius: 12, x: 0, y: 6)
                }

                Button(action: { dismiss() }) {
                    Text(L10n.Checkup.skip.localized)
                        .font(.system(size: 16, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.white)
                        .foregroundColor(Color(hex: "#64748B"))
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
                }
            }
        }
        .padding(24)
        .background(Color(hex: "#f5f7fa").ignoresSafeArea())
    }

    private var questionView: some View {
        let question = questions[currentIndex]
        return ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(currentIndex + 1)/\(questions.count)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#9ca3af"))
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color(hex: "#e5e7eb"))
                                .frame(height: 6)
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color(hex: "#3A7BFF"))
                                .frame(width: geo.size.width * Double(currentIndex + 1) / Double(questions.count), height: 6)
                        }
                    }
                    .frame(height: 6)
                }

                VStack(alignment: .leading, spacing: 20) {
                    Text(question.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color(hex: "#1F2A44"))

                    if question.mode == .slider {
                        VStack(alignment: .leading, spacing: 18) {
                            let amount = amountForSlider(question.key, sliderValue)
                            let isCNY = currencyManager.currentCurrency.id == "CNY"
                            let displayAmount = isCNY ? amount : amount * 1000 // Convert K to actual for non-CNY
                            Text("\(currencyManager.formatAmount(displayAmount))")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "#3A7BFF"))

                            Text(L10n.Checkup.sliderHint.localized)
                                .font(.system(size: 14))
                                .foregroundColor(Color(uiColor: .secondaryLabel))

                            Slider(value: $sliderValue, in: 0...sliderMax, step: 1)
                                .tint(Color(hex: "#3A7BFF"))

                            HStack {
                                ForEach(question.anchors, id: \.label) { anchor in
                                    Text(anchor.label)
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(uiColor: .secondaryLabel))
                                        .frame(maxWidth: .infinity, alignment: anchorAlignment(anchor.ratio))
                                }
                            }

                            Button(action: { nextSliderQuestion() }) {
                                Text(L10n.Checkup.next.localized)
                                    .font(.system(size: 17, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color(hex: "#3A7BFF"))
                                    .foregroundColor(.white)
                                    .cornerRadius(24)
                                    .shadow(color: Color(hex: "#3A7BFF").opacity(0.25), radius: 12, x: 0, y: 6)
                            }

                            if currentIndex == 0, store.hasLocalAssessmentData() {
                                Button(L10n.Checkup.useLocalData.localized) {
                                    report = store.buildCheckupReportFromLocalData()
                                    stage = .report
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#3A7BFF"))
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.06), radius: 16, x: 0, y: 8)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(question.options, id: \.label) { option in
                                Button {
                                    selectOption(option.value)
                                } label: {
                                    HStack {
                                        Text(option.label)
                                            .font(.system(size: 17, weight: .medium))
                                            .foregroundColor(Color(hex: "#374151"))
                                        Spacer()
                                    }
                                    .padding(18)
                                    .background(Color(hex: "#f9fafb"))
                                    .cornerRadius(16)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.clear, lineWidth: 2)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(24)
        }
        .background(Color(hex: "#f5f7fa").ignoresSafeArea())
    }

    private var reportView: some View {
        ZStack {
            Color(hex: "#f5f7fa").ignoresSafeArea()

            VStack(spacing: 0) {
                if let report {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            // Title
                            Text(L10n.Checkup.reportTitle.localized)
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(Color.jiaTextPrimary)

                            // Diagnosis Card - simplified
                            VStack(alignment: .leading, spacing: 6) {
                                Text(L10n.Checkup.currentStatus.localized)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(Color.jiaTextSecondary)
                                    .textCase(.uppercase)

                                Text(report.assetStyle.label)
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(Color.jiaTextPrimary)

                                Text(report.assetStyle.desc)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color.jiaTextSecondary)
                                    .lineLimit(2)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white)
                            .cornerRadius(20)

                            // Metrics Grid - compact
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(report.metrics, id: \.label) { metric in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(metric.label)
                                            .font(.system(size: 12))
                                            .foregroundColor(Color.jiaTextSecondary)
                                        Text(metric.value)
                                            .font(.system(size: 18, weight: .bold, design: .rounded))
                                            .foregroundColor(Color.jiaTextPrimary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(Color.white)
                                    .cornerRadius(16)
                                }
                            }

                            // Asset Structure - smaller chart
                            VStack(alignment: .leading, spacing: 12) {
                                Text(L10n.Checkup.assetStructure.localized)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color.jiaTextPrimary)

                                HStack(spacing: 20) {
                                    DonutChartView(parts: report.segments.map { ($0.color, $0.value) })
                                        .frame(width: 120, height: 120)

                                    VStack(alignment: .leading, spacing: 8) {
                                        ForEach(report.segments, id: \.label) { segment in
                                            HStack(spacing: 6) {
                                                Circle()
                                                    .fill(segment.color)
                                                    .frame(width: 8, height: 8)
                                                Text(segment.label)
                                                    .font(.system(size: 13))
                                                    .foregroundColor(Color.jiaTextSecondary)
                                                Spacer()
                                                Text(segment.percentText)
                                                    .font(.system(size: 13))
                                                    .foregroundColor(Color.jiaTextPrimary)
                                            }
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white)
                            .cornerRadius(20)

                            // Advice - simplified bullet list
                            VStack(alignment: .leading, spacing: 10) {
                                Text(L10n.Checkup.nextSteps.localized)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color.jiaTextPrimary)

                                ForEach(report.adviceList, id: \.self) { advice in
                                    HStack(alignment: .top, spacing: 8) {
                                        Text("•")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(Color.jiaPrimary)
                                            .padding(.top, 2)
                                        Text(advice)
                                            .font(.system(size: 14))
                                            .foregroundColor(Color.jiaTextSecondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                        Spacer()
                                    }
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white)
                            .cornerRadius(20)

                            // Bridge: connect checkup result to HomeWorth
                            bridgeSection

                            // Bottom spacing so content doesn't hide behind sticky buttons
                            Color.clear.frame(height: 20)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    }
                } else {
                    Spacer()
                }

                // Sticky bottom buttons
                VStack(spacing: 12) {
                    if iap.isSubscribed {
                        // Subscribed user: start recording
                        Button(action: {
                            store.startRecordFromCheckup()
                            dismiss()
                        }) {
                            Text(L10n.Checkup.startRecording.localized)
                                .font(.system(size: 17, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.jiaPrimary)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .shadow(color: Color.jiaPrimary.opacity(0.25), radius: 8, x: 0, y: 4)
                        }

                        Button(action: { dismiss() }) {
                            Text(L10n.Checkup.viewDemo.localized)
                                .font(.system(size: 16, weight: .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.white)
                                .foregroundColor(Color.jiaTextSecondary)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.jiaDivider, lineWidth: 1)
                                )
                                .cornerRadius(12)
                        }
                    } else {
                        // Non-subscribed user: yearly subscription CTA + start recording
                        let yearlyProduct = iap.products.first(where: { $0.subscription?.subscriptionPeriod.unit == .year })
                        Button(action: {
                            if let yearly = yearlyProduct {
                                Task { await iap.purchase(yearly) }
                            }
                        }) {
                            VStack(spacing: 2) {
                                Text(L10n.Checkup.subscribeTrialTitle.localized)
                                    .font(.system(size: 17, weight: .semibold))
                                if let product = yearlyProduct {
                                    Text(L10n.Checkup.subscribeTrialSubtitle.localized(with: product.displayPrice))
                                        .font(.system(size: 13))
                                } else {
                                    Text(L10n.Subscription.unableToLoad.localized)
                                        .font(.system(size: 13))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.jiaPrimary)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .shadow(color: Color.jiaPrimary.opacity(0.25), radius: 8, x: 0, y: 4)
                        }
                        .disabled(iap.isLoading || yearlyProduct == nil)

                        Button(action: {
                            store.startRecordFromCheckup()
                            dismiss()
                        }) {
                            Text(L10n.Checkup.startRecordingFree.localized)
                                .font(.system(size: 16, weight: .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.white)
                                .foregroundColor(Color.jiaTextSecondary)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.jiaDivider, lineWidth: 1)
                                )
                                .cornerRadius(12)
                        }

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
                                .foregroundColor(Color.jiaTextMuted)
                                .padding(.vertical, 4)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color(hex: "#f5f7fa"))
            }
        }
    }

    private func adviceCardConfig(for index: Int, advice: String) -> (emoji: String, title: String, subtitle: String) {
        let emojis = ["🎯", "💡", "⚡", "🔥", "🚀", "💰"]
        let emoji = emojis[index % emojis.count]
        let sentences = advice.split(separator: ".").map { $0.trimmingCharacters(in: .whitespaces) }
        if sentences.count > 1 {
            let title = String(sentences[0])
            let subtitle = sentences.dropFirst().joined(separator: ". ") + "."
            return (emoji, title, subtitle)
        }
        let words = advice.split(separator: " ")
        if words.count > 6 {
            let titleWords = words.prefix(5)
            let subtitleWords = words.dropFirst(5)
            return (emoji, titleWords.joined(separator: " "), subtitleWords.joined(separator: " "))
        }
        return (emoji, advice, "")
    }

    // MARK: - Bridge Section

    private var bridgeSection: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 22))
                    .foregroundColor(Color.jiaPrimary)
                    .frame(width: 40, height: 40)
                    .background(Color.jiaPrimary.opacity(0.1))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.Checkup.bridgeTitle.localized)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Color.jiaTextPrimary)
                    Text(bridgeSubtitle)
                        .font(.system(size: 13))
                        .foregroundColor(Color.jiaTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color(hex: "#F5F8FF"), Color.white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.jiaPrimary.opacity(0.15), lineWidth: 1)
        )
    }

    private var bridgeSubtitle: String {
        guard let styleKey = report?.assetStyle.key else { return "" }

        if styleKey == "balanced" {
            let cashAmt = answers["cash"] ?? 0
            let investAmt = answers["invest"] ?? 0
            let fixedAmt = answers["fixed"] ?? 0
            let debtAmt = answers["debt"] ?? 0
            let netAssets = cashAmt + investAmt + fixedAmt - debtAmt
            let symbol = currencyManager.currentCurrency.symbol
            let formatted = formatNetAssets(netAssets)
            return L10n.Checkup.bridgeBalanced.localized(with: symbol, formatted)
        } else if styleKey == "conservative" {
            return L10n.Checkup.bridgeConservative.localized
        } else if styleKey == "growth" {
            return L10n.Checkup.bridgeGrowth.localized
        } else if styleKey == "tight" {
            return L10n.Checkup.bridgeTight.localized
        } else if styleKey == "pressure" {
            return L10n.Checkup.bridgePressure.localized
        } else {
            return L10n.Checkup.bridgeBalanced.localized(with: currencyManager.currentCurrency.symbol, formatNetAssets(0))
        }
    }

    private func formatNetAssets(_ value: Double) -> String {
        let absValue = abs(value)
        if absValue >= 1_000_000 {
            return String(format: "%.1fM", absValue / 1_000_000)
        } else if absValue >= 1_000 {
            return String(format: "%.0fK", absValue / 1_000)
        } else {
            return "\(Int(absValue))"
        }
    }

    private func startCheckup() {
        stage = .question
        currentIndex = 0
        answers = [:]
        sliderValue = questions[0].defaultSlider
    }

    private func selectOption(_ value: Double) {
        answers[questions[currentIndex].key] = value
        if currentIndex < questions.count - 1 {
            currentIndex += 1
            if questions[currentIndex].mode == .slider {
                sliderValue = answers[questions[currentIndex].key] ?? questions[currentIndex].defaultSlider
            }
        } else {
            finishCheckup()
        }
    }

    private func nextSliderQuestion() {
        answers[questions[currentIndex].key] = sliderValue
        if currentIndex < questions.count - 1 {
            currentIndex += 1
            if questions[currentIndex].mode == .slider {
                sliderValue = answers[questions[currentIndex].key] ?? questions[currentIndex].defaultSlider
            }
        } else {
            finishCheckup()
        }
    }

    private func finishCheckup() {
        report = store.buildCheckupReport(
            cash: amountForSlider("cash", answers["cash"] ?? 0),
            investment: amountForSlider("invest", answers["invest"] ?? 0),
            fixed: answers["fixed"] ?? 0,
            debt: answers["debt"] ?? 0,
            estimateTip: L10n.Checkup.estimateTip.localized
        )
        stage = .report
    }

    private func anchorAlignment(_ ratio: Double) -> Alignment {
        if ratio == 0 { return .leading }
        if ratio == 1 { return .trailing }
        return .center
    }

    private func amountForSlider(_ key: String, _ value: Double) -> Double {
        let ratio = max(0, min(1, value / sliderMax))
        let isCNY = currencyManager.currentCurrency.id == "CNY"

        switch key {
        case "cash", "invest":
            if isCNY {
                // CNY: 0-100万 (in 万 units)
                if ratio <= 0.25 { return ratio / 0.25 * 5 }
                if ratio <= 0.5 { return 5 + (ratio - 0.25) / 0.25 * 15 }
                if ratio <= 0.75 { return 20 + (ratio - 0.5) / 0.25 * 30 }
                return 50 + (ratio - 0.75) / 0.25 * 50
            } else {
                // International: 0-500K (in K units, so 0-500)
                if ratio <= 0.25 { return ratio / 0.25 * 10 }
                if ratio <= 0.5 { return 10 + (ratio - 0.25) / 0.25 * 40 }
                if ratio <= 0.75 { return 50 + (ratio - 0.5) / 0.25 * 100 }
                return 150 + (ratio - 0.75) / 0.25 * 350
            }
        default:
            return 0
        }
    }

    private func formatSliderValue(_ value: Double) -> String {
        let isCNY = currencyManager.currentCurrency.id == "CNY"
        let symbol = currencyManager.currentCurrency.symbol

        if isCNY {
            // CNY: display in 万
            return "\(Int(round(value)).formatted(.number.locale(Locale(identifier: "zh_CN")))) 万"
        } else {
            // International: display with K notation or full amount
            if value >= 1000 {
                return "\(symbol)\(String(format: "%.1f", value / 1000))M"
            } else {
                return "\(symbol)\(Int(round(value)))K"
            }
        }
    }
}

struct LanguagePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("app_language") private var appLanguage: String = "en"

    let languages: [(code: String, name: String)] = [
        ("en", "English"),
        ("zh-Hans", "简体中文"),
        ("auto", "System Default")
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(languages, id: \.code) { lang in
                    Button {
                        appLanguage = lang.code
                        dismiss()
                    } label: {
                        HStack {
                            Text(lang.name)
                            Spacer()
                            if appLanguage == lang.code {
                                Image(systemName: "checkmark")
                                    .foregroundColor(Color(hex: "#3A7BFF"))
                            }
                        }
                    }
                    .foregroundColor(Color(uiColor: .label))
                }
            }
            .navigationTitle(L10n.Language.title.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.Common.done.localized) { dismiss() }
                }
            }
        }
    }
}

struct CurrencyPickerView: View {
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Currency.allCurrencies) { currency in
                    Button {
                        currencyManager.setCurrency(currency)
                        dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(currency.symbol) \(currency.id)")
                                    .font(.system(size: 16, weight: .semibold))
                                Text(currency.nameLocalized)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(uiColor: .secondaryLabel))
                            }
                            Spacer()
                            if currencyManager.currentCurrency.id == currency.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(Color(hex: "#3A7BFF"))
                            }
                        }
                    }
                    .foregroundColor(Color(uiColor: .label))
                }
            }
            .navigationTitle(L10n.Settings.currency.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.Common.done.localized) { dismiss() }
                }
            }
        }
    }
}

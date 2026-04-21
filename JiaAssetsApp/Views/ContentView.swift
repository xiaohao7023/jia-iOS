import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject var store: AssetStore
    @EnvironmentObject var currencyManager: CurrencyManager

    @State private var activeTab = "trend"
    @State private var expanded: Set<AssetType> = []
    @State private var showAddModal = false
    @State private var editAsset: Asset?
    @State private var selectedAddType: AssetType = .cash
    @State private var showGuide = false
    @State private var guidePreviewMode = false
    @State private var showCheckup = false
    @State private var startCheckupAtQuestions = true
    @State private var statusMessage = ""
    @State private var showStatusAlert = false
    @State private var previousAssetCount = 0

    // Trend point selection
    @State private var showTrendPointModal = false
    @State private var selectedTrendPoint: (index: Int, value: Double, label: String)?
    @State private var showCelebrate = false
    @State private var showSubscriptionSheet = false
    @Environment(\.scenePhase) private var scenePhase

    private var dimmed: Bool {
        showAddModal || editAsset != nil || showTrendPointModal || showSubscriptionSheet
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.jiaBackground
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        if store.showSubscriptionTip {
                            SubscriptionTipView(
                                onUpgrade: { showSubscriptionSheet = true },
                                onDismiss: { store.dismissSubscriptionTip() }
                            )
                        }

                        if !store.isPremium {
                            subscriptionBanner
                        }

                        headerCard
                        chartCard
                        categories
                        footer
                        bottomSpace
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }

                if showCelebrate {
                    CelebrateView()
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }

                addButton

                if dimmed {
                    Color.black.opacity(0.45)
                        .ignoresSafeArea()
                        .onTapGesture {
                            showAddModal = false
                            editAsset = nil
                            showTrendPointModal = false
                        }
                }

                if showTrendPointModal, let point = selectedTrendPoint {
                    TrendPointModal(point: point) { showTrendPointModal = false }
                        .environmentObject(store)
                        .environmentObject(currencyManager)
                }
            }
            .navigationDestination(for: String.self) { value in
                if value == "settings" {
                    SettingsView()
                        .environmentObject(store)
                        .environmentObject(currencyManager)
                }
            }
            .sheet(isPresented: $showAddModal) {
                AddAssetModal(isPresented: $showAddModal, initialType: selectedAddType)
                    .environmentObject(store)
            }
            .sheet(item: $editAsset) { asset in
                EditAssetModal(
                    isPresented: Binding(
                        get: { editAsset != nil },
                        set: { newValue in if !newValue { editAsset = nil } }
                    ),
                    asset: asset
                )
                .environmentObject(store)
            }
            .sheet(isPresented: $showSubscriptionSheet) {
                SupportSheetView()
            }
            .fullScreenCover(isPresented: $showGuide) {
                GuideIntroView(
                    previewMode: guidePreviewMode,
                    onStartAssessment: {
                        if !guidePreviewMode { store.completeGuide() }
                        showGuide = false
                        startCheckupAtQuestions = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            showCheckup = true
                        }
                    },
                    onDismiss: {
                        if !guidePreviewMode { store.skipGuide() }
                        showGuide = false
                    }
                )
            }
            .fullScreenCover(isPresented: $showCheckup) {
                CheckupFlowView(startAtQuestions: startCheckupAtQuestions)
                    .environmentObject(store)
                    .environmentObject(currencyManager)
            }
            .alert(statusMessage, isPresented: $showStatusAlert) {
                Button(L10n.Common.confirm.localized, role: .cancel) {}
            }
            .onAppear {
                previousAssetCount = store.assets.count
                if store.shouldPresentGuide() {
                    guidePreviewMode = false
                    showGuide = true
                }
                store.checkSubscriptionSheetOnOpen()
            }
            .onChange(of: store.showSubscriptionSheetOnce) { newValue in
                if newValue {
                    showSubscriptionSheet = true
                    store.dismissSubscriptionSheetOnce()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .showSubscriptionSheet)) { _ in
                showSubscriptionSheet = true
            }
            .onChange(of: store.assets.count) { newValue in
                if newValue == 1 && previousAssetCount == 0 {
                    triggerCelebrate()
                }
                previousAssetCount = newValue
            }
            .onChange(of: scenePhase) { newPhase in
                if newPhase == .active {
                    Task {
                        await IAPManager.shared.updateSubscriptionStatus()
                    }
                }
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(L10n.Home.totalAssets.localized)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.92))
                Spacer()
                NavigationLink(value: "settings") {
                    Text(L10n.Common.settings.localized)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.18))
                        .cornerRadius(12)
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(CurrencyManager.shared.currentCurrency.symbol)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                AmountText(value: store.totalAmount(), show: store.showAmount, font: .system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }

            HStack {
                Text(store.getRecordDaysText())
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.85))
                Spacer()
                Text(L10n.Home.localStorage.localized)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(20)
        .background(Color.jiaPrimary)
        .cornerRadius(20)
        .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
    }

    private var chartCard: some View {
        let legend = store.compositionLegend(scope: store.chartScope)
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    tabButton(L10n.Chart.trend.localized, tab: "trend")
                    tabButton(L10n.Chart.composition.localized, tab: "composition")
                }
                .padding(6)
                .background(Color.jiaDivider)
                .cornerRadius(16)

                Spacer(minLength: 12)

                Menu {
                    ForEach(ChartScope.allCases) { scope in
                        Button(scope.title) {
                            store.chartScope = scope
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(store.chartScope.title)
                            .font(.system(size: 12))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.jiaDivider)
                    .foregroundColor(Color(uiColor: .secondaryLabel))
                    .cornerRadius(12)
                }
            }

            if activeTab == "trend" {
                let labels = store.trendLabels()
                let isEmptyState = store.trend.isEmpty && store.assets.isEmpty
                let trendValues = isEmptyState ? mockTrendValues() : store.trendValues(scope: store.chartScope)
                VStack(spacing: 8) {
                    LineChartView(
                        values: trendValues,
                        color: store.trendColor(scope: store.chartScope),
                        isMockData: isEmptyState,
                        onPointSelected: { index, value in
                            if !isEmptyState && index < labels.count {
                                if store.isPremium {
                                    selectedTrendPoint = (index, value, labels[index])
                                    showTrendPointModal = true
                                } else {
                                    showSubscriptionSheet = true
                                }
                            }
                        }
                    )
                    .frame(height: 150)

                    if isEmptyState {
                        HStack(spacing: 0) {
                            Text(L10n.Chart.now.localized)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(L10n.Chart.future.localized)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                        .font(.system(size: 10))
                        .foregroundColor(Color.jiaTextMuted)
                    } else {
                        HStack(spacing: 0) {
                            ForEach(labels, id: \.self) { label in
                                Text(label)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .font(.system(size: 10))
                        .foregroundColor(Color.jiaTextMuted)
                    }
                }
                .frame(height: 180)
            } else {
                HStack(spacing: 20) {
                    DonutChartView(parts: store.compositionParts(scope: store.chartScope))
                        .frame(width: 130, height: 130)

                    if legend.isEmpty {
                        Text(L10n.Chart.noDistributionData.localized)
                            .font(.system(size: 12))
                            .foregroundColor(Color.jiaTextMuted)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(legend, id: \.label) { item in
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(item.color)
                                        .frame(width: 8, height: 8)
                                    Text(item.label)
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(uiColor: .secondaryLabel))
                                    Spacer()
                                    Text("\(item.value)%")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color.jiaTextPrimary)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(height: 180)
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
    }

    private var categories: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.Home.categories.localized)
                .font(.system(size: 18, weight: .bold))
                .padding(.leading, 4)

            ForEach(AssetType.allCases, id: \.self) { type in
                categoryCard(type)
            }
        }
    }

    private func categoryCard(_ type: AssetType) -> some View {
        let totals = store.totalsByType()
        let total = totals[type] ?? 0
        let percent = store.percentages()[type] ?? 0
        let list = store.filteredAssets(type: type)

        return VStack(spacing: 0) {
            Button {
                if expanded.contains(type) { expanded.remove(type) } else { expanded.insert(type) }
            } label: {
                HStack(spacing: 12) {
                    IconBadge(symbol: type.emoji, bg: Color(hex: type.iconBackgroundHex), fg: Color(hex: type.colorHex), isEmoji: true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(type.title)（\(percent)%）")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color.jiaTextPrimary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(store.showAmount ? currencyManager.formatAmount(total) : "****")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(type == .debt ? Color(hex: type.colorHex) : Color(hex: "#0F172A"))
                        Text(expanded.contains(type) ? "▾" : "▸")
                            .font(.system(size: 11))
                            .foregroundColor(Color(hex: "#CBD5E1"))
                    }
                }
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .padding(16)

            if expanded.contains(type) {
                Divider().background(Color.jiaDivider)
                if list.isEmpty {
                    Button {
                        openCreate(type: type)
                    } label: {
                        Text(L10n.Asset.addFirst.localized)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: type.colorHex))
                            .frame(maxWidth: .infinity)
                            .padding(12)
                    }
                    .buttonStyle(.plain)
                } else {
                    ForEach(list) { asset in
                        Button {
                            editAsset = asset
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(asset.name)
                                        .font(.system(size: 14, weight: .semibold))
                                    let subtype = store.subtypeLabel(type: asset.type, value: asset.subtype)
                                    if asset.name != subtype {
                                        Text("(\(subtype))")
                                            .font(.system(size: 11))
                                            .foregroundColor(Color(uiColor: .secondaryLabel))
                                    }
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(store.showAmount ? currencyManager.formatAmount(asset.amount) : "****")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundColor(asset.type == .debt ? Color(hex: asset.type.colorHex) : Color(uiColor: .secondaryLabel))
                                    Text(L10n.Asset.updatedAt.localized(with: store.shortDate(asset.updatedAt)))
                                        .font(.system(size: 10))
                                        .foregroundColor(Color(uiColor: .secondaryLabel))
                                }
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
    }

    private var footer: some View {
        Color.clear.frame(height: 80)
    }

    // MARK: - Subscription Banner

    private var subscriptionBanner: some View {
        Button(action: { showSubscriptionSheet = true }) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.Subscription.bannerTitle.localized)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.jiaTextPrimary)
                    Text(L10n.Subscription.bannerSubtitle.localized)
                        .font(.system(size: 12))
                        .foregroundColor(Color.jiaTextSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color.jiaPrimary)
            }
            .padding(14)
            .background(
                LinearGradient(
                    colors: [Color(hex: "#FFFDF5"), Color.white],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(hex: "#D4AF37").opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var bottomSpace: some View {
        Color.clear.frame(height: 80)
    }

    private var addButton: some View {
        VStack {
            Spacer()
            Button(action: {
                store.clearFABHighlight()
                selectedAddType = .cash
                showAddModal = true
            }) {
                Text(L10n.Home.addAsset.localized)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.jiaPrimary)
                    .foregroundColor(.white)
                    .cornerRadius(20)
                    .padding(.horizontal, 16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(store.highlightFAB ? Color.white.opacity(0.9) : .clear, lineWidth: 2)
                            .padding(.horizontal, 16)
                    )
                    .shadow(color: Color(hex: "#2F6FB8").opacity(0.28), radius: 24, x: 0, y: 12)
                    .scaleEffect(store.highlightFAB ? 1.02 : 1)
                    .animation(store.highlightFAB ? .easeInOut(duration: 0.9).repeatForever(autoreverses: true) : .default, value: store.highlightFAB)
            }
            .padding(.bottom, 16)
        }
    }

    private func tabButton(_ title: String, tab: String) -> some View {
        Button(action: { activeTab = tab }) {
            Text(title)
                .font(.system(size: 12, weight: activeTab == tab ? .semibold : .regular))
                .padding(.vertical, 6)
                .padding(.horizontal, 12)
                .background(activeTab == tab ? Color(uiColor: .systemBackground) : .clear)
                .cornerRadius(12)
                .foregroundColor(activeTab == tab ? Color(hex: "#2E6EF2") : Color(uiColor: .secondaryLabel))
                .shadow(color: activeTab == tab ? Color.black.opacity(0.04) : .clear, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func openCreate(type: AssetType) {
        store.clearFABHighlight()
        selectedAddType = type
        showAddModal = true
    }

    private func triggerCelebrate() {
        withAnimation {
            showCelebrate = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation {
                showCelebrate = false
            }
        }
    }

    private func presentStatus(_ message: String) {
        statusMessage = message
        showStatusAlert = true
    }

    private func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmm"
        return formatter.string(from: Date())
    }

    private func mockTrendValues() -> [Double] {
        var values: [Double] = []
        let base: Double = 15
        for i in 0..<30 {
            let trend = Double(i) * 2.6
            let cycle = sin(Double(i) * 0.7) * 5
            let noise = cos(Double(i) * 1.4) * 2.5
            let dip = (i == 8 || i == 18) ? -6.0 : 0.0
            let spike = (i == 14 || i == 26) ? 7.0 : 0.0
            let value = base + trend + cycle + noise + dip + spike
            values.append(max(value, 8))
        }
        return values
    }

    private func mockTrendLabels() -> [String] {
        let count = 30
        return (0..<count).map { i in
            if i == 0 { return L10n.Chart.now.localized }
            if i == count - 1 { return L10n.Chart.future.localized }
            return ""
        }
    }
}

private struct FlexibleLegend: View {
    let items: [(label: String, value: Int, color: Color)]

    var body: some View {
        ViewThatFits {
            HStack(spacing: 10) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    legendItem(item)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    legendItem(item)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func legendItem(_ item: (label: String, value: Int, color: Color)) -> some View {
        HStack(spacing: 6) {
            Circle().fill(item.color).frame(width: 8, height: 8)
            Text("\(item.label) \(item.value)%")
                .font(.system(size: 11))
                .foregroundColor(Color(uiColor: .secondaryLabel))
        }
    }
}

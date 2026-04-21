import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject var store: AssetStore
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.dismiss) private var dismiss

    @State private var showLanguagePicker = false
    @State private var showCurrencyPicker = false
    @State private var showCheckup = false
    @State private var showGuide = false
    @State private var guidePreviewMode = false
    @State private var startCheckupAtQuestions = true
    @State private var showDeleteConfirm = false
    @State private var showPrivacyPolicy = false
    @State private var showAbout = false
    @StateObject private var iap = IAPManager.shared
    @StateObject private var notificationManager = NotificationManager.shared
    @State private var showRestoreAlert = false
    @State private var showManageSheet = false
    @State private var showSubscriptionSheet = false
    @State private var showReminderPicker = false
    @State private var importExportError: String? = nil

    // iOS 16 compatible import / export
    @State private var showActivitySheet = false
    @State private var activityItems: [Any] = []
    @State private var showDocumentPicker = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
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
                            .tint(Color.jiaPrimary)
                    }
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(18)
                    .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 0) {
                    Text(L10n.Settings.title.localized)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(uiColor: .secondaryLabel))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 12)

                    Button(action: { showLanguagePicker = true }) {
                        settingsValueRow(
                            title: L10n.Settings.language.localized,
                            value: languageDisplayName
                        )
                    }
                    Divider().padding(.leading, 16)
                    Button(action: { showCurrencyPicker = true }) {
                        settingsValueRow(
                            title: L10n.Settings.currency.localized,
                            value: currencyManager.currentCurrency.nameLocalized
                        )
                    }
                }
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)

                settingsActionCard(title: L10n.Settings.checkup.localized, subtitle: L10n.Settings.checkupSubtitle.localized) {
                    startCheckupAtQuestions = true
                    showCheckup = true
                }
                settingsActionCard(title: L10n.Settings.guide.localized, subtitle: L10n.Settings.guideSubtitle.localized) {
                    guidePreviewMode = true
                    showGuide = true
                }

                VStack(alignment: .leading, spacing: 0) {
                    Text(L10n.Settings.dataManagement.localized)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(uiColor: .secondaryLabel))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 12)

                    Button(action: {
                        if store.isPremium {
                            doExport()
                        } else {
                            showSubscriptionSheet = true
                        }
                    }) {
                        drawerRow(title: L10n.Settings.exportBackup.localized, subtitle: store.isPremium ? L10n.Settings.exportBackupSubtitle.localized : L10n.Settings.proFeatureSubtitle.localized)
                    }
                    Divider().padding(.leading, 16)
                    Button(action: {
                        if store.isPremium {
                            showDocumentPicker = true
                        } else {
                            showSubscriptionSheet = true
                        }
                    }) {
                        drawerRow(title: L10n.Settings.importBackup.localized, subtitle: store.isPremium ? L10n.Settings.importBackupSubtitle.localized : L10n.Settings.proFeatureSubtitle.localized)
                    }
                    Divider().padding(.leading, 16)
                    Button(action: { showDeleteConfirm = true }) {
                        drawerRow(title: L10n.Settings.deleteAllData.localized, subtitle: L10n.Settings.deleteAllDataSubtitle.localized)
                    }
                }
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)

                VStack(alignment: .leading, spacing: 0) {
                    Text(L10n.Settings.subscription.localized)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(uiColor: .secondaryLabel))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 12)

                    if iap.isSubscribed {
                        HStack {
                            Text(L10n.Subscription.statusActive.localized)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color.jiaPrimary)
                            Spacer()
                        }
                        .padding(16)
                        Divider().padding(.leading, 16)
                    } else {
                        Button(action: { showSubscriptionSheet = true }) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(L10n.Subscription.upgradeShort.localized)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(Color.jiaTextPrimary)
                                    Text(L10n.Subscription.headerSubtitle.localized)
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(uiColor: .secondaryLabel))
                                        .lineLimit(1)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(uiColor: .tertiaryLabel))
                            }
                            .padding(16)
                        }
                        .buttonStyle(.plain)
                        Divider().padding(.leading, 16)
                    }

                    Button(action: { showManageSheet = true }) {
                        drawerRow(title: L10n.Subscription.manage.localized, subtitle: "")
                    }
                    Divider().padding(.leading, 16)
                    Button(action: {
                        Task {
                            let success = await iap.restorePurchases()
                            if success {
                                showRestoreAlert = true
                            }
                        }
                    }) {
                        drawerRow(title: L10n.Subscription.restore.localized, subtitle: "")
                    }
                }
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)

                VStack(alignment: .leading, spacing: 0) {
                    Text(L10n.Notification.reminder.localized)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(uiColor: .secondaryLabel))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 12)

                    Button(action: {
                        notificationManager.isEnabled.toggle()
                    }) {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(L10n.Notification.reminder.localized)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(uiColor: .label))
                                Text(notificationManager.isEnabled ? L10n.Notification.enabled.localized : L10n.Notification.disabled.localized)
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(uiColor: .secondaryLabel))
                            }
                            Spacer()
                            Toggle("", isOn: .constant(notificationManager.isEnabled))
                                .labelsHidden()
                                .allowsHitTesting(false)
                                .tint(Color.jiaPrimary)
                        }
                        .padding(16)
                    }
                    .buttonStyle(.plain)

                    if notificationManager.isEnabled {
                        Divider().padding(.leading, 16)
                        Button(action: { showReminderPicker = true }) {
                            settingsValueRow(
                                title: L10n.Notification.selectTime.localized,
                                value: weekdayTimeString(from: notificationManager.reminderTime)
                            )
                        }
                    }
                }
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)

                VStack(alignment: .leading, spacing: 0) {
                    Text(L10n.Settings.info.localized)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(uiColor: .secondaryLabel))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 12)

                    Button(action: { showPrivacyPolicy = true }) {
                        drawerRow(title: L10n.Settings.privacyPolicy.localized, subtitle: "")
                    }
                    Divider().padding(.leading, 16)
                    Button(action: { showAbout = true }) {
                        drawerRow(title: L10n.Settings.about.localized, subtitle: "")
                    }
                }
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: Color.jiaCardShadow, radius: 10, x: 0, y: 4)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
        .background(Color.jiaBackground.ignoresSafeArea())
        .navigationTitle(L10n.Common.settings.localized)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L10n.Common.done.localized) { dismiss() }
            }
        }
        .sheet(isPresented: $showActivitySheet) {
            ActivityView(activityItems: activityItems)
        }
        .sheet(isPresented: $showDocumentPicker) {
            DocumentPicker(allowedContentTypes: [.json, .jiaBackup]) { url in
                handleImport(url: url)
            }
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
        .sheet(isPresented: $showLanguagePicker) {
            LanguagePickerView()
        }
        .sheet(isPresented: $showCurrencyPicker) {
            CurrencyPickerView()
                .environmentObject(currencyManager)
        }
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
        .sheet(isPresented: $showPrivacyPolicy) {
            PrivacyPolicyView()
        }
        .sheet(isPresented: $showManageSheet) {
            SubscriptionManagementView()
        }
        .sheet(isPresented: $showSubscriptionSheet) {
            SupportSheetView()
        }
        .sheet(isPresented: $showReminderPicker) {
            NavigationStack {
                Form {
                    Section {
                        Picker(L10n.Notification.selectWeekday.localized, selection: Binding(
                            get: { Calendar.current.component(.weekday, from: notificationManager.reminderTime) },
                            set: { newWeekday in
                                var components = Calendar.current.dateComponents([.weekday, .hour, .minute], from: notificationManager.reminderTime)
                                components.weekday = newWeekday
                                if let newDate = Calendar.current.date(from: components) {
                                    notificationManager.reminderTime = newDate
                                }
                            }
                        )) {
                            ForEach(1..<8, id: \.self) { weekday in
                                Text(weekdayName(weekday)).tag(weekday)
                            }
                        }
                    }

                    Section {
                        DatePicker(
                            L10n.Notification.selectTime.localized,
                            selection: Binding(
                                get: { notificationManager.reminderTime },
                                set: { newTime in
                                    let calendar = Calendar.current
                                    var components = calendar.dateComponents([.weekday, .hour, .minute], from: notificationManager.reminderTime)
                                    let newComponents = calendar.dateComponents([.hour, .minute], from: newTime)
                                    components.hour = newComponents.hour
                                    components.minute = newComponents.minute
                                    if let newDate = calendar.date(from: components) {
                                        notificationManager.reminderTime = newDate
                                    }
                                }
                            ),
                            displayedComponents: [.hourAndMinute]
                        )
                        .datePickerStyle(.wheel)
                        .environment(\.locale, Locale(identifier: appLanguage.hasPrefix("zh") ? "zh_CN" : "en_US"))
                    } footer: {
                        Text(L10n.Notification.everyWeek.localized)
                            .font(.system(size: 12))
                    }
                }
                .navigationTitle(L10n.Notification.selectTime.localized)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(L10n.Common.done.localized) {
                            showReminderPicker = false
                        }
                    }
                }
            }
        }
        .alert(L10n.Subscription.restoredTitle.localized, isPresented: $showRestoreAlert) {
            Button(L10n.Common.done.localized) {}
        } message: {
            Text(L10n.Subscription.restoredMessage.localized)
        }
        .alert(L10n.Common.error.localized, isPresented: Binding(
            get: { importExportError != nil },
            set: { if !$0 { importExportError = nil } }
        )) {
            Button(L10n.Common.done.localized) { importExportError = nil }
        } message: {
            Text(importExportError ?? "")
        }
        .alert(L10n.DeleteConfirm.title.localized, isPresented: $showDeleteConfirm) {
            Button(L10n.Common.cancel.localized, role: .cancel) {}
            Button(L10n.DeleteConfirm.confirm.localized, role: .destructive) {
                store.deleteAllData()
            }
        } message: {
            Text(L10n.DeleteConfirm.message.localized)
        }
    }

    private func doExport() {
        do {
            let document = try store.makeBackupDocument()
            let filename = "JiaAssets-Backup-\(formattedDate()).json"
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
            try document.data.write(to: tempURL, options: .atomic)
            activityItems = [tempURL]
            showActivitySheet = true
        } catch {
            importExportError = L10n.Settings.exportFailed.localized
        }
    }

    private func handleImport(url: URL) {
        let shouldStopAccessing = url.startAccessingSecurityScopedResource()
        defer {
            if shouldStopAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }
        do {
            let data = try Data(contentsOf: url)
            let document = BackupFileDocument(data: data)
            try store.importBackup(from: document)
        } catch {
            importExportError = L10n.Settings.importFailed.localized
        }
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

    private func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmm"
        return formatter.string(from: Date())
    }

    private func weekdayTimeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: appLanguage.hasPrefix("zh") ? "zh_CN" : "en_US")
        formatter.dateFormat = "EEEE HH:mm"
        let timeString = formatter.string(from: date)
        return "\(L10n.Notification.everyWeek.localized) \(timeString)"
    }

    private func weekdayName(_ weekday: Int) -> String {
        var components = DateComponents()
        components.weekday = weekday
        guard let date = Calendar.current.date(from: components) else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: appLanguage.hasPrefix("zh") ? "zh_CN" : "en_US")
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
}

// MARK: - iOS 16 Compatible UIKit Bridges

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct DocumentPicker: UIViewControllerRepresentable {
    let allowedContentTypes: [UTType]
    let onPicked: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: allowedContentTypes, asCopy: true)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onPicked: onPicked)
    }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPicked: (URL) -> Void

        init(onPicked: @escaping (URL) -> Void) {
            self.onPicked = onPicked
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            onPicked(url)
        }
    }
}

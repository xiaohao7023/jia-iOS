import SwiftUI

@main
struct JiaAssetsApp: App {
    @StateObject private var store = AssetStore()
    @AppStorage("app_language") var appLanguage: String = "en"

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(CurrencyManager.shared)
                .id(appLanguage)
                .onAppear {
                    // Notification permission is requested only when user manually enables reminders in Settings
                }
        }
    }
}


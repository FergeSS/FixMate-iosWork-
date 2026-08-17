import SwiftUI
import UserNotifications

@main
struct FixMateApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var store = AppStore()

    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(store)
                .preferredColorScheme(.light)
        }
    }
}


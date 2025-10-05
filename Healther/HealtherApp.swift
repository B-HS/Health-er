import SwiftUI
import WidgetKit

@main
struct HealtherApp: App {
    init() {
        WidgetCenter.shared.reloadAllTimelines()
    }

    var body: some Scene {
        WindowGroup {
            Layout()
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                    WidgetCenter.shared.reloadAllTimelines()
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
                    WidgetCenter.shared.reloadTimelines(ofKind: "ServerWidget")
                }
        }.modelContainer(for: Server.self)
    }
}

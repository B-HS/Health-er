import Foundation

public struct WidgetServer: Codable, Hashable {
    public let name: String
    public let address: String
}

public enum WidgetBridge {
    public static let suite = "group.dev.hyns"

    private static let keyTop3 = "top3_servers"

    @inline(__always)
    private static func defaults() -> UserDefaults {
        if let ud = UserDefaults(suiteName: suite) {
            return ud
        } else {
            return .standard
        }
    }

    public static func saveTop3(_ servers: [WidgetServer]) {
        let data = try? JSONEncoder().encode(servers)
        defaults().set(data, forKey: keyTop3)
    }

    public static func loadTop3() -> [WidgetServer] {
        guard
            let data = defaults().data(forKey: keyTop3),
            let list = try? JSONDecoder().decode([WidgetServer].self, from: data)
        else { return [] }
        return list
    }
}
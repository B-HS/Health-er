import WidgetKit
import SwiftUI

struct ServerEntry: TimelineEntry {
    let date: Date
    let rows: [(name: String, ms: Int)]
}

struct ServerProvider: TimelineProvider {
    func placeholder(in context: Context) -> ServerEntry {
        return ServerEntry(date: .now, rows: [("server1", 42), ("server2", 88), ("server3", 125)])
    }

    func getSnapshot(in context: Context, completion: @escaping (ServerEntry) -> ()) {
        Task {
            let widgetFamily = getWidgetFamilyString(context.family)
            let rows = await measureTop3(widgetFamily: widgetFamily)
            completion(ServerEntry(date: .now, rows: rows))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ServerEntry>) -> ()) {
        Task {
            let widgetFamily = getWidgetFamilyString(context.family)
            let isLockScreen = context.family == .accessoryCircular ||
                               context.family == .accessoryRectangular ||
                               context.family == .accessoryInline

            let initialRows = await measureTop3(widgetFamily: widgetFamily)

            var entries: [ServerEntry] = []
            let currentDate = Date()

            if isLockScreen {
                for minuteOffset in stride(from: 0, through: 60, by: 5) {
                    let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: currentDate)!
                    entries.append(ServerEntry(date: entryDate, rows: initialRows))
                }

                let timeline = Timeline(entries: entries, policy: .atEnd)
                completion(timeline)
            } else {
                for secondOffset in stride(from: 0, through: 300, by: 30) {
                    let entryDate = Calendar.current.date(byAdding: .second, value: secondOffset, to: currentDate)!
                    entries.append(ServerEntry(date: entryDate, rows: initialRows))
                }

                let timeline = Timeline(entries: entries, policy: .atEnd)
                completion(timeline)
            }
        }
    }

    private func measureTop3(widgetFamily: String) async -> [(String, Int)] {
        let top3 = WidgetBridge.loadTop3()

        guard !top3.isEmpty else {
            return []
        }

        async let measurements = withTaskGroup(of: (String, Int).self) { group in
            for server in top3 {
                group.addTask {
                    let ms = await self.quickPing(for: server.address, widgetFamily: widgetFamily)
                    return (server.name, ms)
                }
            }

            var results: [(String, Int)] = []
            for await result in group {
                results.append(result)
            }
            return results
        }

        return await measurements
    }

    private func quickPing(for url: String, widgetFamily: String = "unknown") async -> Int {
        guard let url = URL(string: url) else { return -1 }
        var req = URLRequest(url: url)
        req.httpMethod = "HEAD"
        req.timeoutInterval = 1
        req.setValue("Healther-Widget/\(widgetFamily)", forHTTPHeaderField: "User-Agent")
        let t0 = CFAbsoluteTimeGetCurrent()
        do {
            _ = try await URLSession.shared.data(for: req)
            return Int((CFAbsoluteTimeGetCurrent() - t0) * 1000)
        } catch { return -1 }
    }

    private func averagePing(for url: String) async -> Int {
        let trials = 3
        var times: [Int] = []
        for _ in 0..<trials {
            times.append(await headLatency(url))
        }
        let valid = times.filter { $0 >= 0 }
        return valid.isEmpty ? -1 : valid.reduce(0, +) / valid.count
    }

    private func headLatency(_ addr: String) async -> Int {
        guard let url = URL(string: addr) else { return -1 }
        var req = URLRequest(url: url)
        req.httpMethod = "HEAD"
        req.timeoutInterval = 2
        let t0 = CFAbsoluteTimeGetCurrent()
        do {
            _ = try await URLSession.shared.data(for: req)
            return Int((CFAbsoluteTimeGetCurrent() - t0) * 1000)
        } catch { return -1 }
    }

    private func getWidgetFamilyString(_ family: WidgetFamily) -> String {
        switch family {
        case .systemSmall:
            return "Home-Small"
        case .systemMedium:
            return "Home-Medium"
        case .systemLarge:
            return "Home-Large"
        case .accessoryCircular:
            return "Lock-Circular"
        case .accessoryRectangular:
            return "Lock-Rectangular"
        case .accessoryInline:
            return "Lock-Inline"
        @unknown default:
            return "Unknown"
        }
    }
}

struct ServerWidgetView: View {
    var entry: ServerEntry
    @Environment(\.widgetFamily) var widgetFamily

    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            systemSmallView
        case .accessoryCircular:
            accessoryCircularView
        case .accessoryRectangular:
            accessoryRectangularView
        case .accessoryInline:
            accessoryInlineView
        default:
            systemSmallView
        }
    }

    var systemSmallView: some View {
        VStack(spacing: 0) {
            ForEach(Array(entry.rows.prefix(6).enumerated()), id: \.offset) { _, row in
                HStack(spacing: 6) {
                    SignalStrengthView(value: row.1 >= 0 ? row.1 : nil)

                    Text(row.0)
                        .lineLimit(1)
                        .font(.system(size: 12, weight: .medium))
                        .minimumScaleFactor(0.7)

                    Spacer(minLength: 2)

                    Text(row.1 >= 0 ? "\(row.1)ms" : "Error")
                        .monospacedDigit()
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                .frame(maxHeight: .infinity)
            }

            if entry.rows.isEmpty {
                HStack {
                    Image(systemName: "wifi.slash")
                        .font(.system(size: 16))
                    Text("No servers")
                        .font(.system(size: 12))
                }
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var accessoryCircularView: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 2) {
                Image(systemName: "server.rack")
                    .font(.system(size: 16))
                if let first = entry.rows.first {
                    Text("\(first.1)ms")
                        .font(.system(size: 10))
                        .fontWeight(.semibold)
                    Text(first.0)
                        .font(.system(size: 8))
                        .lineLimit(1)
                }
            }
        }
    }

    var accessoryRectangularView: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Servers")
                .font(.system(size: 10))
                .fontWeight(.semibold)

            ForEach(Array(entry.rows.prefix(3).enumerated()), id: \.offset) { _, row in
                HStack(spacing: 4) {
                    Text(row.0)
                        .font(.system(size: 9))
                        .lineLimit(1)
                    Spacer()
                    Text("\(row.1)ms")
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                }
            }

            if entry.rows.isEmpty {
                Text("No data")
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var accessoryInlineView: some View {
        if let first = entry.rows.first {
            Text("\(first.0): \(first.1)ms")
        } else {
            Text("No server data")
        }
    }
}
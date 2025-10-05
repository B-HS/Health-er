import WidgetKit
import SwiftUI

@main
struct ServerWidget: Widget {
    let kind: String = "ServerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ServerProvider()) { entry in
            if #available(iOSApplicationExtension 16.0, *) {
                ServerWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                ServerWidgetView(entry: entry)
                    .background(Color(UIColor.systemBackground))
            }
        }
        .configurationDisplayName("Server Status")
        .description("Monitor your top servers")
        .supportedFamilies([
            .systemSmall,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
        .contentMarginsDisabled()
    }
}

#Preview(as: .systemSmall) {
    ServerWidget()
} timeline: {
    ServerEntry(date: .now, rows: [("Server 1", 45), ("Server 2", 120), ("Server 3", 250)])
    ServerEntry(date: .now, rows: [("Server 1", 35), ("Server 2", 95), ("Server 3", 180)])
}
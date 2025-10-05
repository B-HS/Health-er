import WidgetKit
import SwiftUI

@main
struct ServerWidgetBundle: WidgetBundle {
    var body: some Widget {
        ServerWidget()
    }
}

struct ServerWidget: Widget {
    let kind = "ServerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ServerProvider()) { entry in
            ServerWidgetView(entry: entry)
        }
        .configurationDisplayName("Server Ping")
        .description("Shows order 1,2,3 servers with 3× HEAD ping average.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

import SwiftUI
import SwiftData

struct ServerListItem: View {
    @Bindable var server: Server

    var body: some View {
        HStack(spacing: 10) {
            SignalStrengthView(value: server.ms ?? nil)
            VStack(alignment: .leading) {
                Text(server.name)
                Text("\(server.ms ?? 0) ms").font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

import SwiftUI
import SwiftData

struct ServerDetailView: View {
    @Bindable var server: Server

    var body: some View {
        Form {
            Section("Server Info") {
                TextField("Name", text: $server.name)
                TextField("Address", text: $server.adress)
                Text("\(String(describing: server.ms)) ms")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(server.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

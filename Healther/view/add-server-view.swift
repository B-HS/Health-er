import SwiftUI
import SwiftData

struct AddServerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query(sort: \Server.order) private var servers: [Server]

    @State private var name = ""
    @State private var address = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Server Info") {
                    TextField("Name", text: $name)
                    TextField("Address", text: $address)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                }
            }
            .navigationTitle("Add Server")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        addServer()
                        dismiss()
                    }
                    .disabled(name.isEmpty || address.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func addServer() {
        let maxOrder = servers.map { $0.order }.max() ?? -1
        let newServer = Server(name: name, adress: address, ms: 0, order: maxOrder + 1)
        context.insert(newServer)
        try? context.save()
    }
}

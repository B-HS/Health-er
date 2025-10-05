import SwiftUI
import SwiftData
import WidgetKit

struct ServerListView: View {
    @Query(sort: \Server.order) private var servers: [Server]
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = ServerListViewModel()
    @State private var showingAddSheet = false

    var body: some View {
        List {
            ForEach(servers) { server in
                NavigationLink {
                    ServerDetailView(server: server)
                } label: {
                    ServerListItem(server: server)
                }
            }
            .onDelete { indexSet in
                viewModel.delete(indexSet, from: servers, in: context)
                updateWidgetData()
            }
            .onMove { source, destination in
                viewModel.move(source, destination, in: servers)
                updateWidgetData()
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Server List")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) { EditButton() }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showingAddSheet = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddServerView().presentationDetents([.medium])
        }
        .onAppear {
            viewModel.startMonitoring(servers: servers)
            updateWidgetData()
        }
        .onChange(of: servers) { _, _ in
            updateWidgetData()
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .active:
                viewModel.startMonitoring(servers: servers)
                WidgetCenter.shared.reloadAllTimelines()
            case .inactive:
                viewModel.stopMonitoring()
                updateWidgetData()
                WidgetCenter.shared.reloadAllTimelines()
            case .background:
                viewModel.stopMonitoring()
                updateWidgetData()
            @unknown default:
                break
            }
        }
        .onDisappear { viewModel.stopMonitoring() }
    }

    private func updateWidgetData() {
        let top6 = servers.prefix(6).map { server in
            WidgetServer(name: server.name, address: server.adress)
        }


        WidgetBridge.saveTop3(Array(top6))


        WidgetCenter.shared.reloadTimelines(ofKind: "ServerWidget")

        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}

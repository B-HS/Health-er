import Foundation
import SwiftData

@MainActor
final class ServerListViewModel: ObservableObject {
    private var monitorTask: Task<Void, Never>?

    func startMonitoring(servers: [Server]) {
        stopMonitoring()
        monitorTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                await self.updatePing(for: servers)
                try? await Task.sleep(nanoseconds: 3_000_000_000)
            }
        }
    }

    func stopMonitoring() {
        monitorTask?.cancel()
        monitorTask = nil
    }

    func updatePing(for servers: [Server]) async {
        for s in servers {
            s.ms = await measureHeadLatency(s.adress)
        }
    }

    private func measureHeadLatency(_ address: String) async -> Int {
        guard let url = URL(string: address) else { return -1 }
        var req = URLRequest(url: url)
        req.httpMethod = "HEAD"
        req.timeoutInterval = 2
        req.setValue("Healther-App/Monitor", forHTTPHeaderField: "User-Agent")
        let t0 = CFAbsoluteTimeGetCurrent()
        do {
            _ = try await URLSession.shared.data(for: req)
            return Int((CFAbsoluteTimeGetCurrent() - t0) * 1000)
        } catch { return -1 }
    }

    func delete(_ indexSet: IndexSet, from servers: [Server], in context: ModelContext) {
        for i in indexSet { context.delete(servers[i]) }
    }

    func move(_ source: IndexSet, _ destination: Int, in servers: [Server]) {
        var reordered = servers
        reordered.move(fromOffsets: source, toOffset: destination)
        for (idx, s) in reordered.enumerated() { s.order = idx }
    }
}

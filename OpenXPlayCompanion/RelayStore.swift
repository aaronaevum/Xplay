import Foundation

struct RelayEndpoint: Codable, Identifiable, Equatable, Hashable {
    var host: String
    var port: Int

    var id: String { "\(host):\(port)" }

    var adminURL: URL? {
        let trimmed = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, port > 0, port <= 65535 else { return nil }
        return URL(string: "http://\(trimmed):\(port)/")
    }
}

@MainActor
final class RelayStore: ObservableObject {
    @Published var host: String = ""
    @Published var portText: String = "6975"
    @Published var recents: [RelayEndpoint] = []

    private let recentsKey = "recentRelays"

    init() {
        loadRecents()
    }

    var port: Int { Int(portText) ?? 6975 }

    var currentEndpoint: RelayEndpoint? {
        let trimmed = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return RelayEndpoint(host: trimmed, port: port)
    }

    var adminURL: URL? { currentEndpoint?.adminURL }

    func rememberCurrent() {
        guard let endpoint = currentEndpoint else { return }
        recents.removeAll { $0 == endpoint }
        recents.insert(endpoint, at: 0)
        recents = Array(recents.prefix(10))
        saveRecents()
    }

    func use(_ endpoint: RelayEndpoint) {
        host = endpoint.host
        portText = String(endpoint.port)
    }

    func removeRecents(at offsets: IndexSet) {
        recents.remove(atOffsets: offsets)
        saveRecents()
    }

    private func loadRecents() {
        guard let data = UserDefaults.standard.data(forKey: recentsKey),
              let decoded = try? JSONDecoder().decode([RelayEndpoint].self, from: data) else { return }
        recents = decoded
    }

    private func saveRecents() {
        if let data = try? JSONEncoder().encode(recents) {
            UserDefaults.standard.set(data, forKey: recentsKey)
        }
    }
}

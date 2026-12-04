import SwiftUI

enum Reachability: Equatable {
    case unknown
    case checking
    case reachable
    case unreachable(String)

    var label: String {
        switch self {
        case .unknown: return "尚未检查"
        case .checking: return "检查中…"
        case .reachable: return "可达"
        case .unreachable(let reason): return "不可达（\(reason)）"
        }
    }

    var color: Color {
        switch self {
        case .reachable: return .green
        case .unreachable: return .red
        case .checking: return .orange
        case .unknown: return .secondary
        }
    }
}

struct ConnectView: View {
    @EnvironmentObject private var store: RelayStore
    @State private var reachability: Reachability = .unknown
    var goToManage: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("中继地址") {
                    TextField("192.168.1.1", text: $store.host)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    HStack {
                        Text("端口")
                        Spacer()
                        TextField("6975", text: $store.portText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 100)
                    }
                    Text("中继（Android 应用或 Linux 小设备）的管理页默认在 6975 端口。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("连接检查") {
                    HStack {
                        Circle().fill(reachability.color).frame(width: 10, height: 10)
                        Text(reachability.label)
                        Spacer()
                        if reachability == .checking { ProgressView() }
                    }
                    Button("检查连接") { Task { await check() } }
                        .disabled(store.adminURL == nil || reachability == .checking)
                }

                Section {
                    Button {
                        store.rememberCurrent()
                        goToManage()
                    } label: {
                        Label("打开管理页", systemImage: "safari")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(store.adminURL == nil)
                }

                if !store.recents.isEmpty {
                    Section("最近用过的中继") {
                        ForEach(store.recents) { endpoint in
                            Button {
                                store.use(endpoint)
                                reachability = .unknown
                            } label: {
                                HStack {
                                    Image(systemName: "clock.arrow.circlepath")
                                    Text(endpoint.host)
                                    Spacer()
                                    Text(":\(endpoint.port)").foregroundStyle(.secondary)
                                }
                            }
                            .foregroundStyle(.primary)
                        }
                        .onDelete { store.removeRecents(at: $0) }
                    }
                }
            }
            .navigationTitle("连接中继")
        }
    }

    private func check() async {
        guard let url = store.adminURL else { return }
        reachability = .checking
        var request = URLRequest(url: url)
        request.timeoutInterval = 3
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 3
        config.timeoutIntervalForResource = 4
        do {
            let (_, response) = try await URLSession(configuration: config).data(for: request)
            if let http = response as? HTTPURLResponse {
                reachability = (200..<600).contains(http.statusCode) ? .reachable : .unreachable("HTTP \(http.statusCode)")
            } else {
                reachability = .reachable
            }
            if reachability == .reachable { store.rememberCurrent() }
        } catch {
            reachability = .unreachable(error.localizedDescription)
        }
    }
}

#Preview {
    ConnectView(goToManage: {}).environmentObject(RelayStore())
}

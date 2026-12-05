import SwiftUI

struct GuideView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("两条路线") {
                    Label("iPhone 直连（Beta）：用官方 App 直接连接，仍在测试中。", systemImage: "iphone")
                    Label("中继（Relay）：先由一个中继设备接收 iPhone 的画面，再转给车机。本 App 主要配合这条路线使用。", systemImage: "arrow.triangle.swap")
                }

                Section("中继平台") {
                    Label("Android 应用：在一台 Android 设备上运行中继 App。", systemImage: "smartphone")
                    Label("Linux 小设备：例如 UFI003 这类随身设备，刷入/运行 Linux 中继。", systemImage: "cpu")
                    Text("两种平台提供同一个网页管理页（6975 端口），用来做 Wi-Fi 设置、iPhone 配对、输出选择和 MyLink 配对。")
                        .font(.footnote).foregroundStyle(.secondary)
                }

                Section("输出方式（Stream）") {
                    Label("Web：车机自带浏览器打开输出页（H.264 / WebSocket / WebCodecs）。", systemImage: "globe")
                    Label("MyLink：OpenXPlay 自有连接方式，借车机自带的 CarLink 类互联功能走 Wi-Fi，实验中。", systemImage: "car")
                    Label("MyLife：OpenXPlay 自有连接方式，借车机自带的 CarLife 功能连接。", systemImage: "car.fill")
                    Label("投屏 / DLNA：规划中，尚未可用。", systemImage: "tv")
                }

                Section("设置步骤") {
                    StepRow(number: 1, text: "给中继供电并让它联网（或先连它的热点做初始设置）。")
                    StepRow(number: 2, text: "让 iPhone 和中继连到同一个 Wi-Fi。")
                    StepRow(number: 3, text: "在本 App「连接」页填中继地址，打开 6975 管理页，完成 Wi-Fi 设置与 iPhone 配对。")
                    StepRow(number: 4, text: "在车机浏览器打开 Web 输出页，或按管理页提示用 MyLink 打开输出。")
                }

                Section("链接") {
                    Link(destination: URL(string: "https://openxplay.org/quick-start")!) {
                        LinkRow(title: "官方快速开始", subtitle: "openxplay.org/quick-start")
                    }
                    ForEach(UpstreamRepo.all) { repo in
                        Link(destination: repo.url) { LinkRow(title: repo.name, subtitle: repo.detail) }
                    }
                }
            }
            .navigationTitle("使用指南")
        }
    }
}

struct StepRow: View {
    let number: Int
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.headline).foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(Circle().fill(Color.accentColor))
            Text(text)
        }
    }
}

struct LinkRow: View {
    let title: String
    let subtitle: String
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(subtitle).font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "arrow.up.forward.square").foregroundStyle(.secondary)
        }
    }
}

struct UpstreamRepo: Identifiable {
    let name: String
    let detail: String
    let path: String
    var id: String { path }
    var url: URL { URL(string: "https://github.com/\(path)")! }

    static let all: [UpstreamRepo] = [
        .init(name: "OpenXPlay", detail: "主仓库：总览与方案说明", path: "OpenXPlay/OpenXPlay"),
        .init(name: "OpenXPlay-Relay", detail: "中继：Android 应用与 Linux 中继", path: "OpenXPlay/OpenXPlay-Relay"),
        .init(name: "OpenXPlay-Stream", detail: "输出：浏览器 / MyLink / 投屏", path: "OpenXPlay/OpenXPlay-Stream"),
        .init(name: "OpenXPlay-Hardware", detail: "硬件：中继设备支持文件", path: "OpenXPlay/OpenXPlay-Hardware"),
        .init(name: "OpenXPlay-Flasher", detail: "刷机工具：给设备安装中继", path: "OpenXPlay/OpenXPlay-Flasher"),
        .init(name: "OpenXPlay-Web-Plugins", detail: "Web 接收端插件", path: "OpenXPlay/OpenXPlay-Web-Plugins"),
        .init(name: "OpenXPlay-DiPlay", detail: "DiPlay 相关仓库", path: "OpenXPlay/OpenXPlay-DiPlay"),
    ]
}

#Preview { GuideView() }

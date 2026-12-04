import SwiftUI
import UIKit

// MARK: - Design tokens sampled from the official OpenXPlay iPhone app (v0.2.0) screenshot

private enum OXP {
    static let pageBG = Color(red: 0.953, green: 0.949, blue: 0.973)   // #F3F2F8
    static let cardBG = Color(red: 0.933, green: 0.953, blue: 0.937)   // #EEF3EF
    static let cardBorder = Color(red: 0.851, green: 0.894, blue: 0.855)
    static let green = Color(red: 0.173, green: 0.416, blue: 0.271)    // #2C6A45
    static let track = Color(red: 0.882, green: 0.898, blue: 0.894)    // #E1E5E4
    static let backPill = Color(red: 0.784, green: 0.812, blue: 0.780)  // #C8CFC7
    static let stopBG = Color(red: 0.875, green: 0.871, blue: 0.894)   // #DFDEE4
    static let stopRed = Color(red: 0.847, green: 0.251, blue: 0.235)  // #D8403C
    static let orange = Color(red: 0.941, green: 0.576, blue: 0.039)   // #F0930A
    static let grayText = Color(red: 0.522, green: 0.522, blue: 0.541)
}

// MARK: - Models

private enum LinkMode: String, CaseIterable {
    case wirelessOld = "无线（旧版）"
    case wirelessNew = "无线（新版）"
    case wired = "有线"

    var note: String {
        switch self {
        case .wired: return "有线为实验性方案，可能不稳定，也可能不生效。"
        case .wirelessNew: return "无线（新版）为推荐方案，连接更快、延迟更低。"
        case .wirelessOld: return "无线（旧版）兼容性较好，新版连不上时用它。"
        }
    }
}

private enum Scheme: String, CaseIterable, Identifiable {
    case carLife = "CarLife"
    case web = "浏览器"
    case carlink = "Carlink"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .carLife: return "car"
        case .web: return "globe"
        case .carlink: return "link"
        }
    }

    var tipTitle: String {
        switch self {
        case .carLife, .carlink: return "iPhone"
        case .web: return "车机浏览器"
        }
    }

    var tipBody: String {
        switch self {
        case .carLife:
            return "用蓝牙把这台 iPhone 连上车机，并在车机上把音源切到蓝牙，CarPlay 的声音就会从车里播放。"
        case .web:
            return "在车机自带的浏览器里打开中继的 Web 接收页，CarPlay 画面会通过浏览器显示，触摸可以回传到 iPhone。"
        case .carlink:
            return "在车机上打开 Carlink 应用，让 iPhone 与车机连在同一个 Wi-Fi 下，等待配对完成。"
        }
    }
}

private enum SheetKind: Identifiable {
    case guide, feedback, about, schemes
    var id: Int { hashValue }
}

// MARK: - Main screen (1:1 replica of the official app screenshot)

struct ContentView: View {
    @State private var mode: LinkMode = .wired
    @State private var scheme: Scheme = .carLife
    @State private var isRunning = true
    @State private var sheet: SheetKind?

    // 8-hex session id shown at the top left, generated once and persisted.
    private var sessionID: String {
        let key = "oxp.sessionID"
        if let saved = UserDefaults.standard.string(forKey: key) { return saved }
        let generated = String(UUID().uuidString.replacingOccurrences(of: "-", with: "").prefix(8)).lowercased()
        UserDefaults.standard.set(generated, forKey: key)
        return generated
    }

    var body: some View {
        ZStack {
            OXP.pageBG.ignoresSafeArea()

            VStack(spacing: 0) {
                topRow
                title
                pillsRow
                mainCard
                Spacer(minLength: 24)
                stopButton
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 10)
        }
        .sheet(item: $sheet) { kind in
            switch kind {
            case .guide:
                GuideView()
            case .about:
                AboutView()
            case .feedback:
                FeedbackView(scheme: scheme.rawValue, mode: mode.rawValue)
            case .schemes:
                SchemesView(selected: $scheme)
            }
        }
        .onAppear {
            LogStore.shared.log("App 启动：方案 \(scheme.rawValue)，模式 \(mode.rawValue)，等待车机连接")
        }
        .onChange(of: mode) { _, newValue in
            LogStore.shared.log("切换连接模式：\(newValue.rawValue)")
        }
        .onChange(of: scheme) { _, newValue in
            LogStore.shared.log("切换方案：\(newValue.rawValue)")
        }
        .onChange(of: isRunning) { _, newValue in
            LogStore.shared.log(newValue ? "开始等待车机连接（\(scheme.rawValue) / \(mode.rawValue)）" : "用户停止了连接等待")
        }
    }

    // Top row: session id · AI答疑 · 反馈问题 · gear
    private var topRow: some View {
        HStack(alignment: .center, spacing: 22) {
            Text(sessionID)
                .font(.system(size: 15))
                .foregroundStyle(OXP.grayText)
            Spacer()
            Button("AI答疑") { sheet = .guide }
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(OXP.green)
            Button("反馈问题") { sheet = .feedback }
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(OXP.green)
            Button { sheet = .about } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 28))
                    .foregroundStyle(OXP.green)
            }
        }
        .buttonStyle(.plain)
    }

    private var title: some View {
        HStack {
            Text("Xplay")
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(.black)
            Spacer()
        }
        .padding(.top, 16)
    }

    // Wi-Fi status pill + FAQ ticker pill
    private var pillsRow: some View {
        HStack(spacing: 10) {
            HStack {
                Spacer()
                ZStack(alignment: .bottomTrailing) {
                    Image(systemName: "wifi")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(OXP.green)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(OXP.green)
                        .background(Circle().fill(.white))
                        .offset(x: 5, y: 4)
                }
                Spacer()
            }
            .frame(width: 104, height: 42)
            .background(Capsule().fill(.white))

            HStack(spacing: 8) {
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 20))
                    .foregroundStyle(OXP.green)
                Text("问？").foregroundStyle(.black).fixedSize()
                Text("•").foregroundStyle(OXP.grayText).fixedSize()
                Text("怎么使用手机流量？").foregroundStyle(.black).fixedSize()
                Text("•").foregroundStyle(OXP.grayText).fixedSize()
                Text("特其他品牌能用吗？").foregroundStyle(.black)
            }
            .font(.system(size: 17, weight: .medium))
            .lineLimit(1)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 42)
            .background(Capsule().fill(.white))
            .clipped()
        }
        .padding(.top, 22)
    }

    // Main mint card
    private var mainCard: some View {
        VStack(spacing: 0) {
            HStack {
                Button { sheet = .schemes } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .semibold))
                        Text("返回所有方案")
                            .font(.system(size: 17))
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(OXP.backPill))
                }
                .buttonStyle(.plain)
                Spacer()
            }

            Image(systemName: scheme.icon)
                .font(.system(size: 44, weight: .regular))
                .foregroundStyle(OXP.green)
                .padding(.top, 26)

            Text(scheme.rawValue)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.black)
                .padding(.top, 10)

            RoundedRectangle(cornerRadius: 4)
                .fill(isRunning ? OXP.green : OXP.track)
                .frame(height: 8)
                .padding(.top, 24)

            Text(isRunning ? "等待车机连接" : "已停止")
                .font(.system(size: 17))
                .foregroundStyle(OXP.grayText)
                .padding(.top, 10)

            segmentedControl
                .padding(.top, 16)

            Text(mode.note)
                .font(.system(size: 15))
                .foregroundStyle(OXP.grayText)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 14)

            HStack(spacing: 10) {
                if isRunning {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(OXP.grayText)
                        .scaleEffect(1.15)
                } else {
                    Image(systemName: "pause.circle")
                        .font(.system(size: 22))
                        .foregroundStyle(OXP.grayText)
                }
                Text(isRunning ? "等待车机连接" : "已停止")
                    .font(.system(size: 19))
                    .foregroundStyle(.black)
                Spacer()
            }
            .padding(.top, 12)

            tipCard
                .padding(.top, 12)
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 18)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(OXP.cardBG)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(OXP.cardBorder, lineWidth: 1)
                )
        )
        .padding(.top, 26)
    }

    private var segmentedControl: some View {
        HStack(spacing: 0) {
            ForEach(LinkMode.allCases, id: \.self) { item in
                Button {
                    mode = item
                } label: {
                    Text(item.rawValue)
                        .font(.system(size: 16))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 30)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(mode == item ? Color.white : Color.clear)
                                .shadow(color: mode == item ? .black.opacity(0.12) : .clear, radius: 2, y: 1)
                        )
                }
                .buttonStyle(.plain)
                if item == .wirelessOld {
                    Rectangle()
                        .fill(Color.black.opacity(0.08))
                        .frame(width: 1, height: 16)
                }
            }
        }
        .padding(3)
        .background(RoundedRectangle(cornerRadius: 10).fill(OXP.track))
    }

    private var tipCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "speaker.slash.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(OXP.orange)
                Text(scheme.tipTitle)
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(.black)
            }
            Text(scheme.tipBody)
                .font(.system(size: 16))
                .foregroundStyle(OXP.grayText)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 20).fill(.white))
    }

    private var stopButton: some View {
        Button {
            isRunning.toggle()
        } label: {
            Text(isRunning ? "停止" : "开始")
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(isRunning ? OXP.stopRed : OXP.green)
                .frame(maxWidth: .infinity)
                .frame(height: 59)
                .background(RoundedRectangle(cornerRadius: 18).fill(OXP.stopBG))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Sheets

private struct SchemesView: View {
    @Binding var selected: Scheme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Scheme.allCases) { scheme in
                    Button {
                        selected = scheme
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: scheme.icon)
                                .foregroundStyle(OXP.green)
                            Text(scheme.rawValue)
                                .foregroundStyle(.black)
                            Spacer()
                            if scheme == selected {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(OXP.green)
                            }
                        }
                    }
                }
            }
            .navigationTitle("所有方案")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct FeedbackView: View {
    let scheme: String
    let mode: String

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var logStore = LogStore.shared
    @State private var copied = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Link(destination: logStore.issueURL(scheme: scheme, mode: mode)) {
                        Label("把连接日志发到仓库（AI 修复）", systemImage: "waveform.path.ecg")
                    }
                    Button {
                        UIPasteboard.general.string = logStore.plainText
                        copied = true
                    } label: {
                        Label(copied ? "已复制" : "复制日志", systemImage: "doc.on.doc")
                    }
                    if !logStore.entries.isEmpty {
                        Button(role: .destructive) {
                            logStore.clear()
                        } label: {
                            Label("清空日志", systemImage: "trash")
                        }
                    }
                } header: {
                    Text("CarLife 连接出问题？")
                } footer: {
                    Text("App 会把你的操作和等待过程记成本地日志。连接出问题时点上面第一项，日志会自动填进仓库的 Issue 里，维护方（AI）会据此诊断修复。日志只存在这台手机上，不点发送不会上传。")
                }

                Section("最近日志") {
                    if logStore.entries.isEmpty {
                        Text("暂无日志").foregroundStyle(.secondary)
                    } else {
                        ForEach(Array(logStore.entries.suffix(30).enumerated()), id: \.offset) { _, line in
                            Text(line)
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section {
                    Link("在 GitHub 仓库提交其他 Issue",
                         destination: URL(string: "https://github.com/aaronaevum/Xplay/issues")!)
                } header: {
                    Text("其他反馈")
                } footer: {
                    Text("请附上你的车型、车机系统和复现步骤，不要附带任何账号、密码或密钥。")
                }
            }
            .navigationTitle("反馈问题")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}

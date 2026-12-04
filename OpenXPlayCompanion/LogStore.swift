import Foundation
import UIKit

/// In-app connection log.
///
/// Records what the app did — app launches, scheme/mode switches, start/stop,
/// waiting periods — so that when a CarLife connection misbehaves, the user can
/// share the log straight into the Xplay GitHub repo as an issue, where it is
/// picked up for AI-assisted diagnosis and repair.
///
/// Stored locally only (UserDefaults, last 200 entries). Nothing is sent
/// anywhere until the user taps the share button in the feedback sheet.
final class LogStore: ObservableObject {
    static let shared = LogStore()

    @Published private(set) var entries: [String] = []

    private let storageKey = "xplay.connectionLog"
    private let maxEntries = 200

    private init() {
        entries = UserDefaults.standard.stringArray(forKey: storageKey) ?? []
    }

    func log(_ message: String) {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MM-dd HH:mm:ss"
        let line = "[\(formatter.string(from: Date()))] \(message)"
        entries.append(line)
        if entries.count > maxEntries {
            entries.removeFirst(entries.count - maxEntries)
        }
        UserDefaults.standard.set(entries, forKey: storageKey)
    }

    func clear() {
        entries = []
        UserDefaults.standard.removeObject(forKey: storageKey)
    }

    var plainText: String {
        entries.isEmpty ? "（暂无日志）" : entries.joined(separator: "\n")
    }

    // MARK: - Sharing to the repo

    static var appVersion: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(short) (\(build))"
    }

    /// A prefilled "new issue" URL for aaronaevum/Xplay carrying the recent log.
    /// GitHub URLs have practical length limits, so only the last 80 entries go in.
    func issueURL(scheme: String, mode: String) -> URL {
        let recent = entries.suffix(80).joined(separator: "\n")
        let body = """
        ## 连接问题日志（由 Xplay App 自动生成）

        - App 版本：Xplay \(Self.appVersion)
        - 系统：iOS \(UIDevice.current.systemVersion)
        - 当前方案：\(scheme)
        - 连接模式：\(mode)

        请补充：车型 / 车机系统、问题出现的时机（刚连上就断 / 用一会儿断 / 一直连不上）：

        ## 日志

        ```
        \(recent.isEmpty ? "（暂无日志）" : recent)
        ```
        """
        var components = URLComponents(string: "https://github.com/aaronaevum/Xplay/issues/new")!
        components.queryItems = [
            URLQueryItem(name: "title", value: "[CarLife 连接问题] \(scheme) / \(mode)"),
            URLQueryItem(name: "body", value: body),
        ]
        return components.url!
    }
}

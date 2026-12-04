import SwiftUI
import WebKit

final class WebController: ObservableObject {
    weak var webView: WKWebView?
    @Published var canGoBack = false
    @Published var canGoForward = false

    func reload() { webView?.reload() }
    func goBack() { webView?.goBack() }
    func goForward() { webView?.goForward() }
    func load(_ url: URL) { webView?.load(URLRequest(url: url)) }
}

struct WebView: UIViewRepresentable {
    let url: URL
    @ObservedObject var controller: WebController

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.navigationDelegate = context.coordinator
        controller.webView = webView
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        controller.webView = webView
        if webView.url == nil {
            webView.load(URLRequest(url: url))
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(controller: controller) }

    final class Coordinator: NSObject, WKNavigationDelegate {
        let controller: WebController
        init(controller: WebController) { self.controller = controller }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { sync(webView) }
        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) { sync(webView) }
        private func sync(_ webView: WKWebView) {
            DispatchQueue.main.async {
                self.controller.canGoBack = webView.canGoBack
                self.controller.canGoForward = webView.canGoForward
            }
        }
    }
}

struct ManageView: View {
    @EnvironmentObject private var store: RelayStore
    @StateObject private var controller = WebController()

    var body: some View {
        NavigationStack {
            Group {
                if let url = store.adminURL {
                    WebView(url: url, controller: controller)
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "antenna.radiowaves.left.and.right.slash")
                            .font(.system(size: 44)).foregroundStyle(.secondary)
                        Text("还没有设置中继").font(.headline)
                        Text("先到「连接」页填写中继的地址和端口（默认 6975），再回到这里打开管理页。")
                            .font(.subheadline).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                }
            }
            .navigationTitle("中继管理页")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button { controller.goBack() } label: { Image(systemName: "chevron.backward") }
                        .disabled(!controller.canGoBack)
                    Button { controller.goForward() } label: { Image(systemName: "chevron.forward") }
                        .disabled(!controller.canGoForward)
                    Spacer()
                    Button { controller.reload() } label: { Image(systemName: "arrow.clockwise") }
                        .disabled(store.adminURL == nil)
                    if let url = store.adminURL {
                        Link(destination: url) { Image(systemName: "safari") }
                    }
                }
            }
        }
        .onChange(of: store.adminURL) { newURL in
            if let newURL { controller.load(newURL) }
        }
    }
}

#Preview {
    ManageView().environmentObject(RelayStore())
}

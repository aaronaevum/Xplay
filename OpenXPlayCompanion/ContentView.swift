import SwiftUI

enum AppTab: Hashable {
    case connect
    case manage
    case guide
    case about
}

struct ContentView: View {
    @EnvironmentObject private var store: RelayStore
    @State private var selectedTab: AppTab = .connect

    var body: some View {
        TabView(selection: $selectedTab) {
            ConnectView(goToManage: { selectedTab = .manage })
                .tabItem { Label("连接", systemImage: "antenna.radiowaves.left.and.right") }
                .tag(AppTab.connect)

            ManageView()
                .tabItem { Label("管理", systemImage: "globe") }
                .tag(AppTab.manage)

            GuideView()
                .tabItem { Label("指南", systemImage: "book") }
                .tag(AppTab.guide)

            AboutView()
                .tabItem { Label("关于", systemImage: "info.circle") }
                .tag(AppTab.about)
        }
    }
}

#Preview {
    ContentView().environmentObject(RelayStore())
}

import SwiftUI

@main
struct OpenXPlayCompanionApp: App {
    @StateObject private var store = RelayStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}

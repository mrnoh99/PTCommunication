import SwiftUI

@main
struct PTCommApp: App {
    @StateObject private var vm = PTViewModel()

    var body: some Scene {
        WindowGroup {
            Group {
                if vm.isAuthenticated {
                    MainTabView()
                        .environmentObject(vm)
                } else {
                    LoginView()
                        .environmentObject(vm)
                }
            }
            .task { await vm.restoreSession() }
        }
    }
}

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var vm: PTViewModel

    var body: some View {
        TabView(selection: Binding(
            get: { vm.selectedTab },
            set: { vm.selectedTab = $0 }
        )) {
            AppointmentView()
                .tabItem { Label("예약", systemImage: "calendar") }
                .tag(PTViewModel.Tab.appointments)

            ScaleSurveyView()
                .tabItem { Label("설문", systemImage: "square.and.pencil") }
                .badge(vm.pendingScales.count)
                .tag(PTViewModel.Tab.scales)

            MessagingView()
                .tabItem { Label("문의", systemImage: "message") }
                .tag(PTViewModel.Tab.messages)

            RemindersView()
                .tabItem { Label("알림", systemImage: "bell") }
                .tag(PTViewModel.Tab.reminders)

            ProfileView()
                .tabItem { Label("내 정보", systemImage: "person") }
                .tag(PTViewModel.Tab.profile)
        }
    }
}

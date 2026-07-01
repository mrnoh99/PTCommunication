import SwiftUI

@MainActor
class PTViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var account: PatientAccount?
    @Published var appointments: [Appointment] = []
    @Published var messages: [Message] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTab: Tab = .appointments

    private let repo = PTRepository.shared

    enum Tab { case appointments, messages, reminders, profile }

    func restoreSession() async {
        if await repo.currentSession() != nil {
            do {
                account = try await repo.myAccount()
                isAuthenticated = true
                await loadAppointments()
                await loadMessages()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func signIn(email: String, password: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            _ = try await repo.signIn(email: email, password: password)
            account = try await repo.myAccount()
            isAuthenticated = true
            await loadAppointments()
        } catch {
            errorMessage = "로그인 실패: " + error.localizedDescription
        }
    }

    func signOut() async {
        try? await repo.signOut()
        isAuthenticated = false
        account = nil
        appointments = []
        messages = []
    }

    func loadAppointments() async {
        do { appointments = try await repo.fetchAppointments() }
        catch { errorMessage = error.localizedDescription }
    }

    func loadMessages() async {
        do { messages = try await repo.fetchMessages() }
        catch { errorMessage = error.localizedDescription }
    }

    var upcomingAppointments: [Appointment] {
        appointments.filter { $0.scheduled_at > Date() && $0.status != .cancelled }
            .sorted { $0.scheduled_at < $1.scheduled_at }
    }
}

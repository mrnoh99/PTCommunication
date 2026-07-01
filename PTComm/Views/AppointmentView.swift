import SwiftUI

struct AppointmentView: View {
    @EnvironmentObject private var vm: PTViewModel

    var body: some View {
        NavigationStack {
            Group {
                if vm.appointments.isEmpty {
                    ContentUnavailableView(
                        "예약이 없습니다",
                        systemImage: "calendar.badge.plus",
                        description: Text("병원에서 예약을 잡아드리면 여기에 표시됩니다.")
                    )
                } else {
                    List(vm.appointments) { appt in
                        AppointmentRow(appointment: appt)
                    }
                    .refreshable { await vm.loadAppointments() }
                }
            }
            .navigationTitle("내 예약")
        }
    }
}

struct AppointmentRow: View {
    @EnvironmentObject private var vm: PTViewModel
    let appointment: Appointment
    @State private var showChangeRequest = false
    @State private var showCancelConfirm = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(appointment.scheduled_at.formatted(date: .complete, time: .shortened))
                    .font(.headline)
                Spacer()
                StatusBadge(status: appointment.status)
            }

            HStack(spacing: 12) {
                Label(appointment.appointment_type.label, systemImage: "stethoscope")
                if let doc = appointment.doctor_name {
                    Label(doc + " 선생님", systemImage: "person")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            // 예약 변경·취소 (예정된 예약만)
            if appointment.scheduled_at > Date() && appointment.status == .confirmed {
                HStack(spacing: 12) {
                    Button("변경 요청") { showChangeRequest = true }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    Button("취소") { showCancelConfirm = true }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(.vertical, 4)
        .confirmationDialog("예약을 취소하시겠습니까?", isPresented: $showCancelConfirm, titleVisibility: .visible) {
            Button("예약 취소", role: .destructive) {
                Task {
                    try? await PTRepository.shared.cancelAppointment(id: appointment.id)
                    await vm.loadAppointments()
                }
            }
        }
    }
}

struct StatusBadge: View {
    let status: Appointment.AppointmentStatus
    var body: some View {
        Text(status.label)
            .font(.caption2)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15), in: Capsule())
            .foregroundStyle(color)
    }
    private var color: Color {
        switch status {
        case .confirmed:        return .green
        case .pending:          return .orange
        case .cancelled:        return .red
        case .completed:        return .secondary
        case .change_requested: return .blue
        }
    }
}

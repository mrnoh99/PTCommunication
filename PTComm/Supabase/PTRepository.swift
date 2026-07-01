import Foundation
import Supabase

class PTRepository {
    static let shared = PTRepository()
    private init() {}

    // MARK: - 인증

    func signUp(email: String, password: String, name: String, phone: String, birthDate: String) async throws {
        try await supabase.auth.signUp(
            email: email,
            password: password,
            data: ["name": .string(name), "phone": .string(phone), "birth_date": .string(birthDate)]
        )
    }

    func signIn(email: String, password: String) async throws -> Session {
        try await supabase.auth.signIn(email: email, password: password)
    }

    func signOut() async throws {
        try await supabase.auth.signOut()
    }

    func currentSession() async -> Session? {
        try? await supabase.auth.session
    }

    func myAccount() async throws -> PatientAccount {
        let uid = try await supabase.auth.session.user.id
        return try await supabase.from("patient_accounts")
            .select()
            .eq("id", value: uid)
            .single()
            .execute()
            .value
    }

    // MARK: - 예약 (본인 것만 - RLS)

    func fetchAppointments() async throws -> [Appointment] {
        try await supabase.from("appointments")
            .select()
            .neq("status", value: "cancelled")
            .order("scheduled_at", ascending: true)
            .execute()
            .value
    }

    func requestChange(appointmentId: UUID, notes: String) async throws {
        try await supabase.from("appointments")
            .update(["status": "change_requested", "notes": notes])
            .eq("id", value: appointmentId)
            .execute()
    }

    func cancelAppointment(id: UUID) async throws {
        try await supabase.from("appointments")
            .update(["status": "cancelled"])
            .eq("id", value: id)
            .execute()
    }

    // MARK: - 문의 메시지 (예약 관련만)

    func fetchMessages() async throws -> [Message] {
        try await supabase.from("patient_messages")
            .select()
            .order("created_at", ascending: true)
            .limit(100)
            .execute()
            .value
    }

    func sendMessage(content: String, appointmentId: UUID? = nil) async throws {
        let uid = try await supabase.auth.session.user.id
        struct NewMsg: Encodable {
            let patient_id: UUID
            let content: String
            let is_from_patient: Bool
            let appointment_id: UUID?
        }
        try await supabase.from("patient_messages")
            .insert(NewMsg(patient_id: uid, content: content,
                           is_from_patient: true, appointment_id: appointmentId))
            .execute()
    }

    // MARK: - 동의 이력 기록 (개인정보보호법)

    func recordConsent(type: String, consented: Bool) async throws {
        let uid = try await supabase.auth.session.user.id
        struct Consent: Encodable {
            let patient_id: UUID; let consent_type: String; let consented: Bool
        }
        try await supabase.from("patient_consents")
            .insert(Consent(patient_id: uid, consent_type: type, consented: consented))
            .execute()
    }
}

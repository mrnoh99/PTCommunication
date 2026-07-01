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

    // MARK: - 대기 중 자가설문 (한국인 정신건강 척도)

    // 병원이 요청한 설문 중 응답 대기(requested) 목록
    func fetchPendingScales() async throws -> [ScaleRequest] {
        try await supabase.from("scale_requests")
            .select()
            .eq("status", value: "requested")
            .order("requested_at", ascending: true)
            .execute()
            .value
    }

    // 이미 제출한 설문 이력 (본인 차트번호 — 상태 무관)
    func fetchSubmittedScales() async throws -> [ScaleRequest] {
        try await supabase.from("scale_requests")
            .select()
            .neq("status", value: "requested")
            .order("submitted_at", ascending: false)
            .execute()
            .value
    }

    // 응답 제출 → 병원 차트로 전송 (status: requested → submitted)
    // raw_score 는 합산만 저장하며 환자에게는 표시하지 않음.
    func submitScale(requestId: UUID, responses: [Int]) async throws {
        struct Submission: Encodable {
            let status: String
            let item_responses: [Int]
            let raw_score: Int
            let submitted_at: String
        }
        let payload = Submission(
            status: "submitted",
            item_responses: responses,
            raw_score: responses.reduce(0, +),
            submitted_at: ISO8601DateFormatter().string(from: Date())
        )
        try await supabase.from("scale_requests")
            .update(payload)
            .eq("id", value: requestId)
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

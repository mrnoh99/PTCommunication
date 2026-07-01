import Foundation

// 환자 계정 (진단·처방 정보 없음 - 개인정보보호법·정신건강복지법)
struct PatientAccount: Identifiable, Codable {
    let id: UUID
    var name: String
    var birth_date: String        // YYYY-MM-DD
    var phone: String
    var email: String
    var chart_number: String?     // 병원에서 연결된 차트번호
    var consent_personal_info: Bool    // 개인정보 수집 동의
    var consent_sensitive: Bool        // 민감정보 처리 동의
    var consented_at: Date?
    var created_at: Date
}

// 예약 (진단명 표시 없음)
struct Appointment: Identifiable, Codable {
    let id: UUID
    var patient_id: UUID
    var scheduled_at: Date
    var appointment_type: AppointmentType
    var status: AppointmentStatus
    var doctor_name: String?      // 담당 의사 이름만 (진단 없음)
    var notes: String?            // 환자가 입력하는 메모
    var created_at: Date
    var updated_at: Date

    enum AppointmentType: String, Codable, CaseIterable {
        case outpatient = "outpatient"   // 외래
        case checkup = "checkup"         // 검사
        case consultation = "consultation" // 상담
        var label: String {
            switch self {
            case .outpatient:    return "외래 진료"
            case .checkup:       return "검사"
            case .consultation:  return "상담"
            }
        }
    }

    enum AppointmentStatus: String, Codable {
        case confirmed = "confirmed"     // 예약 확정
        case pending = "pending"         // 대기 중
        case cancelled = "cancelled"     // 취소됨
        case completed = "completed"     // 진료 완료
        case change_requested = "change_requested" // 변경 요청 중
        var label: String {
            switch self {
            case .confirmed:         return "예약 확정"
            case .pending:           return "대기 중"
            case .cancelled:         return "취소됨"
            case .completed:         return "진료 완료"
            case .change_requested:  return "변경 요청 중"
            }
        }
        var color: String {
            switch self {
            case .confirmed:        return "green"
            case .pending:          return "orange"
            case .cancelled:        return "red"
            case .completed:        return "gray"
            case .change_requested: return "blue"
            }
        }
    }
}

// 진료팀 문의 메시지 (예약 관련만, 의료 상담 아님)
struct Message: Identifiable, Codable {
    let id: UUID
    var patient_id: UUID
    var content: String
    var is_from_patient: Bool     // true=환자 발신, false=직원 발신
    var appointment_id: UUID?     // 관련 예약
    var created_at: Date

    // 의료 상담 관련 키워드 감지 (클라이언트 1차 경고)
    static let medicalKeywords = ["처방", "약", "진단", "증상", "치료", "부작용", "용량"]
    var hasMedicalContent: Bool {
        Message.medicalKeywords.contains { content.contains($0) }
    }
}

// 복약 알림 스케줄 (약 이름 없음, 시간만)
struct MedicationReminder: Identifiable, Codable {
    let id: UUID
    var patient_id: UUID
    var reminder_label: String    // 예: "아침 약", "저녁 약" (약품명 없음)
    var time_of_day: String       // HH:mm
    var is_enabled: Bool
    var created_at: Date
}

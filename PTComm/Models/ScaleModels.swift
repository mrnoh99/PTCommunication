import Foundation

// =====================================================
// 대기 중 자가설문 (한국인 정신건강 척도 — 환자 응답용)
// 병원(HospitalChart)이 요청한 척도를 환자가 대기 중 직접 응답 → 전송.
//
// 낙인 방지(정신건강복지법)·개인정보보호법:
//  - 환자 앱은 점수·심각도·진단·해석을 절대 표시하지 않는다.
//  - 문항 응답만 수집해 병원 차트로 전송하며, 판정은 진료실에서 이뤄진다.
//  - 문항 문구도 '우울/불안' 등 진단명 대신 '설문'으로만 안내.
// =====================================================

// 병원이 환자에게 요청한 척도 (chart_number 로 연결)
struct ScaleRequest: Identifiable, Codable {
    let id: UUID
    var chart_number: String
    var scale_type: String          // NDS / NAS / NSS
    var status: String              // requested / submitted / imported
    var item_responses: [Int]?      // 제출한 응답 (0~3)
    var raw_score: Int?             // 합산 점수 (환자에게 미표시)
    var requested_at: Date?
    var submitted_at: Date?
    var created_at: Date

    var isPending: Bool { status == "requested" }
}

// 환자에게 보여줄 설문지 (문항만, 해석 없음)
struct ScaleQuestionnaire {
    let type: String                // NDS / NAS / NSS
    let title: String               // 환자 안내용 중립 제목
    let items: [String]

    // 4점 응답 (최근 2주 빈도) — 세 척도 공통
    static let responses: [(value: Int, label: String, detail: String)] = [
        (0, "전혀 그렇지 않다", "없음"),
        (1, "가끔 그렇다",     "2일 이상"),
        (2, "자주 그렇다",     "1주 이상"),
        (3, "거의 매일 그렇다", "거의 2주")
    ]

    static let all: [String: ScaleQuestionnaire] = [
        "NDS": ScaleQuestionnaire(type: "NDS", title: "마음건강 설문 (기분)", items: [
            "하루 종일 우울하다",
            "평소에는 즐겁던 일이 재미 없어졌다",
            "죽고 싶다",
            "마음속에서 뭔가 치밀어 오르는 것 같다",
            "사소한 일도 결정하기가 어렵다",
            "자신감을 잃었다",
            "앞으로도 좋은 일이 생길 것 같지 않다",
            "안절부절못하거나 느려졌다는 말을 듣는다",
            "잠을 지나치게 많이 자거나 적게 잔다",
            "식욕이 지나치게 늘거나 줄었다",
            "피곤하고 기진맥진한 상태이다",
            "하루를 생활하기가 버겁다"
        ]),
        "NAS": ScaleQuestionnaire(type: "NAS", title: "마음건강 설문 (긴장)", items: [
            "이유 없이 불안하다",
            "안절부절못한다",
            "불안이나 걱정으로 일상생활이 안된다",
            "나쁜 일이 일어날까 두렵다",
            "걱정이 많다는 것을 알면서도 걱정을 멈출 수 없다",
            "집중하는 것이 어렵다",
            "금방 피로해진다",
            "신경이 날카롭다",
            "근육이 긴장된다",
            "잠들기가 어렵거나 자는 도중 자꾸 깬다",
            "두근거림, 떨림, 입마름 등의 증상이 있다"
        ]),
        "NSS": ScaleQuestionnaire(type: "NSS", title: "마음건강 설문 (스트레스)", items: [
            "스트레스를 많이 받는다",
            "변화에 적응하기 어렵다",
            "문제가 생기면 직접 처리할 자신이 없다",
            "머리가 아프다",
            "어지럽다",
            "소화가 안 된다",
            "가슴이 답답하다",
            "불안하고 초조하다",
            "쉽게 화가 난다",
            "쉽게 짜증이 난다",
            "뭘 자꾸 먹게 된다"
        ])
    ]

    static func forType(_ type: String) -> ScaleQuestionnaire? { all[type] }
}

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var vm: PTViewModel

    var body: some View {
        NavigationStack {
            Form {
                if let acc = vm.account {
                    Section("내 정보") {
                        LabeledContent("이름", value: acc.name)
                        LabeledContent("생년월일", value: acc.birth_date)
                        LabeledContent("전화번호", value: acc.phone)
                        LabeledContent("이메일", value: acc.email)
                        if let cn = acc.chart_number {
                            LabeledContent("차트번호", value: cn)
                        }
                    }

                    Section("개인정보 동의 현황") {
                        LabeledContent("개인정보 수집 동의", value: acc.consent_personal_info ? "동의" : "미동의")
                        LabeledContent("민감정보 처리 동의", value: acc.consent_sensitive ? "동의" : "미동의")
                        if let d = acc.consented_at {
                            LabeledContent("동의일", value: d.formatted(date: .abbreviated, time: .omitted))
                        }
                    }

                    Section {
                        Button("로그아웃", role: .destructive) {
                            Task { await vm.signOut() }
                        }
                    }
                } else {
                    ProgressView("불러오는 중...")
                }
            }
            .navigationTitle("내 정보")
        }
    }
}

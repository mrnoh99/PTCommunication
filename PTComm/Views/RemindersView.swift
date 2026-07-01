import SwiftUI

// 복약 알림: 시간만 표시, 약 이름 없음 (개인정보보호법)
struct RemindersView: View {
    @State private var reminders: [MedicationReminder] = []
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if reminders.isEmpty {
                    ContentUnavailableView(
                        "복약 알림 없음",
                        systemImage: "bell",
                        description: Text("+를 눌러 알림 시간을 설정하세요.\n약 이름은 표시되지 않습니다.")
                    )
                } else {
                    List {
                        ForEach(reminders) { r in
                            HStack {
                                Image(systemName: "pill.fill").foregroundStyle(.blue)
                                Text(r.reminder_label)
                                Spacer()
                                Text(r.time_of_day).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("복약 알림")
            .toolbar {
                Button(action: { showAdd = true }) {
                    Image(systemName: "plus")
                }
            }
        }
    }
}

import SwiftUI

// 의료 상담이 아님을 명확히 고지 (의료법 준수)
struct MessagingView: View {
    @EnvironmentObject private var vm: PTViewModel
    @State private var inputText = ""
    @State private var showMedicalWarning = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 의료 상담 아님 안내 배너
                HStack {
                    Image(systemName: "info.circle.fill").foregroundStyle(.blue)
                    Text("예약·행정 문의만 가능합니다. 증상·치료 상담은 진료실에서.")
                        .font(.caption)
                }
                .padding(10)
                .background(.blue.opacity(0.08))

                Divider()

                // 메시지 목록
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(vm.messages) { msg in
                                MessageBubble(message: msg)
                                    .id(msg.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: vm.messages.count) { _, _ in
                        if let last = vm.messages.last {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }

                Divider()

                // 입력창
                HStack(spacing: 8) {
                    TextField("예약 관련 문의를 입력하세요", text: $inputText, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(1...4)

                    Button(action: sendMessage) {
                        Image(systemName: "paperplane.fill")
                    }
                    .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
            }
            .navigationTitle("진료팀 문의")
            .alert("의료 상담 안내", isPresented: $showMedicalWarning) {
                Button("확인") {}
                Button("그래도 보내기") { Task { await doSend() } }
            } message: {
                Text("입력하신 내용에 의료 상담 관련 키워드가 포함되어 있습니다.\n증상·처방 관련 질문은 진료 시 직접 말씀해 주세요.\n행정·예약 관련 내용만 문의 가능합니다.")
            }
            .task { await vm.loadMessages() }
        }
    }

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        // 의료 관련 키워드 1차 감지
        let tempMsg = Message(id: UUID(), patient_id: UUID(), content: text,
                               is_from_patient: true, appointment_id: nil, created_at: Date())
        if tempMsg.hasMedicalContent {
            showMedicalWarning = true
        } else {
            Task { await doSend() }
        }
    }

    private func doSend() async {
        let text = inputText.trimmingCharacters(in: .whitespaces)
        inputText = ""
        try? await PTRepository.shared.sendMessage(content: text)
        await vm.loadMessages()
    }
}

struct MessageBubble: View {
    let message: Message
    var body: some View {
        HStack {
            if message.is_from_patient { Spacer(minLength: 40) }
            VStack(alignment: message.is_from_patient ? .trailing : .leading, spacing: 2) {
                Text(message.content)
                    .padding(10)
                    .background(
                        message.is_from_patient ? Color.blue.opacity(0.15) : Color(.systemGray5),
                        in: RoundedRectangle(cornerRadius: 12)
                    )
                Text(message.created_at, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            if !message.is_from_patient { Spacer(minLength: 40) }
        }
    }
}

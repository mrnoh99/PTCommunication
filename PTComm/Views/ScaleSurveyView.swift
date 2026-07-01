import SwiftUI

// =====================================================
// 대기 중 자가설문 목록 + 응답 화면
// 낙인 방지: 점수·심각도·진단·해석 일절 표시하지 않음.
// 환자는 문항에 응답 후 제출만 하며, 결과는 진료실에서 확인.
// =====================================================
struct ScaleSurveyView: View {
    @EnvironmentObject private var vm: PTViewModel
    @State private var activeRequest: ScaleRequest?

    var body: some View {
        NavigationStack {
            Group {
                if vm.pendingScales.isEmpty {
                    ContentUnavailableView(
                        "대기 중 설문 없음",
                        systemImage: "checkmark.circle",
                        description: Text("병원에서 요청한 설문이 있으면 여기에 표시됩니다.")
                    )
                } else {
                    List {
                        Section {
                            Text("진료 전 아래 설문에 응답해 주세요. 응답 내용은 진료팀에게 전달됩니다.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        ForEach(vm.pendingScales) { req in
                            Button {
                                activeRequest = req
                            } label: {
                                HStack {
                                    Image(systemName: "square.and.pencil")
                                        .foregroundStyle(PTColor.accent)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(ScaleQuestionnaire.forType(req.scale_type)?.title ?? "마음건강 설문")
                                            .font(.headline)
                                        Text("응답 대기").font(.caption).foregroundStyle(PTColor.caution)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("설문")
            .refreshable { await vm.loadPendingScales() }
            .task { await vm.loadPendingScales() }
            .sheet(item: $activeRequest) { req in
                ScaleAnswerView(request: req)
                    .environmentObject(vm)
            }
        }
    }
}

// 개별 설문 응답 화면
struct ScaleAnswerView: View {
    @EnvironmentObject private var vm: PTViewModel
    @Environment(\.dismiss) private var dismiss
    let request: ScaleRequest

    @State private var responses: [Int?]
    @State private var isSubmitting = false
    @State private var showConfirm = false

    private var questionnaire: ScaleQuestionnaire? {
        ScaleQuestionnaire.forType(request.scale_type)
    }

    init(request: ScaleRequest) {
        self.request = request
        let count = ScaleQuestionnaire.forType(request.scale_type)?.items.count ?? 0
        _responses = State(initialValue: Array(repeating: nil, count: count))
    }

    private var allAnswered: Bool { responses.allSatisfy { $0 != nil } }

    var body: some View {
        NavigationStack {
            if let q = questionnaire {
                Form {
                    Section {
                        Text("이 설문은 마음 상태를 알아보기 위한 것입니다.\n최근 2주간 각 문항을 얼마나 자주 경험했는지 선택해 주세요.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    ForEach(Array(q.items.enumerated()), id: \.offset) { idx, item in
                        Section {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("\(idx + 1). \(item)").font(.callout)
                                Picker("", selection: Binding(
                                    get: { responses[idx] },
                                    set: { responses[idx] = $0 }
                                )) {
                                    Text("선택").tag(Int?.none)
                                    ForEach(ScaleQuestionnaire.responses, id: \.value) { opt in
                                        Text(opt.label).tag(Int?.some(opt.value))
                                    }
                                }
                                .pickerStyle(.segmented)
                                .labelsHidden()
                            }
                        }
                    }
                    Section {
                        Button {
                            showConfirm = true
                        } label: {
                            if isSubmitting { ProgressView() }
                            else { Text("제출").frame(maxWidth: .infinity) }
                        }
                        .disabled(!allAnswered || isSubmitting)
                    } footer: {
                        Text("제출한 응답은 진료팀에게 전달되며, 결과는 진료 시 설명해 드립니다.")
                            .font(.caption2)
                    }
                }
                .navigationTitle(q.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("닫기") { dismiss() }
                    }
                }
                .alert("응답을 제출할까요?", isPresented: $showConfirm) {
                    Button("취소", role: .cancel) {}
                    Button("제출") { Task { await submit() } }
                } message: {
                    Text("제출 후에는 수정할 수 없습니다.")
                }
            } else {
                Text("설문을 불러올 수 없습니다.").foregroundStyle(.secondary)
            }
        }
    }

    private func submit() async {
        isSubmitting = true
        defer { isSubmitting = false }
        await vm.submitScale(request: request, responses: responses.map { $0 ?? 0 })
        dismiss()
    }
}

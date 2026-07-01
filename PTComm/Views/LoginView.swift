import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var vm: PTViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showSignUp = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Spacer()

                VStack(spacing: 8) {
                    Image(systemName: "cross.case.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(.blue)
                    Text("아주 클리닉")
                        .font(.largeTitle.bold())
                    Text("정신건강의학과 외래")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 12) {
                    TextField("이메일", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .textFieldStyle(.roundedBorder)

                    SecureField("비밀번호", text: $password)
                        .textContentType(.password)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal, 32)

                if let err = vm.errorMessage {
                    Text(err).foregroundStyle(.red).font(.caption)
                }

                Button(action: { Task { await vm.signIn(email: email, password: password) } }) {
                    if vm.isLoading {
                        ProgressView().frame(maxWidth: .infinity)
                    } else {
                        Text("로그인").frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(vm.isLoading || email.isEmpty || password.isEmpty)
                .padding(.horizontal, 32)

                Button("처음 오셨나요? 가입하기") { showSignUp = true }
                    .font(.footnote)

                Spacer()

                Text("모든 접속 이력은 의료법에 따라 기록됩니다.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 16)
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView()
            }
        }
    }
}

struct SignUpView: View {
    @EnvironmentObject private var vm: PTViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var birthDate = ""
    @State private var password = ""
    @State private var consentPersonal = false
    @State private var consentSensitive = false

    var body: some View {
        Form {
            Section("기본 정보") {
                TextField("이름", text: $name)
                TextField("생년월일 (YYYY-MM-DD)", text: $birthDate)
                    .keyboardType(.numbersAndPunctuation)
                TextField("전화번호", text: $phone)
                    .keyboardType(.phonePad)
                TextField("이메일", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                SecureField("비밀번호 (8자 이상)", text: $password)
            }

            // 개인정보보호법 필수 동의
            Section {
                Toggle(isOn: $consentPersonal) {
                    VStack(alignment: .leading) {
                        Text("[필수] 개인정보 수집·이용 동의")
                            .font(.subheadline)
                        Text("이름, 생년월일, 연락처 수집 (예약·연락 목적, 3년 보관)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Toggle(isOn: $consentSensitive) {
                    VStack(alignment: .leading) {
                        Text("[필수] 민감정보 처리 동의")
                            .font(.subheadline)
                        Text("병원 방문 이력 (예약 서비스 제공 목적)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("개인정보 동의 (개인정보보호법 제15조)")
            } footer: {
                Text("동의를 거부할 수 있으나, 앱 사용이 제한됩니다.")
                    .font(.caption)
            }

            Section {
                Button("가입하기") {
                    // TODO: repo.signUp 연동
                }
                .disabled(!consentPersonal || !consentSensitive || name.isEmpty || email.isEmpty || password.count < 8)
            }
        }
        .navigationTitle("신규 가입")
    }
}

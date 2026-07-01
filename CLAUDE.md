# CLAUDE.md — 아주 정신과 환자 앱 (PTCommunication)

정신건강의학과 외래 환자용 예약·연락 iOS 앱

## 프로젝트 개요
- **무엇**: 외래 환자가 예약 확인·변경, 진료팀 문의, 복약 알림을 받는 iOS 앱
- **기술**: iOS 16+ · SwiftUI · Supabase (Auth/Postgres)
- **브랜치**: `claude/psychiatric-emr-system-g4d3o3`

## 법령 준수 (반드시 유지)

### 개인정보보호법
- 가입 시 **정보 수집 동의** 필수 (동의 없이 가입 차단)
- 수집 항목: 이름·생년월일·전화번호·이메일 (최소화 원칙)
- **진단명·처방 내용 앱 내 절대 표시 금지** (낙인 방지 + 개인정보보호)

### 정신건강복지법
- **낙인 방지**: 앱 내 어디에도 진단명(우울증·조현병 등) 표기 금지
- 앱 소개는 '정신건강의학과 외래 환자' 또는 '아주 클리닉 환자'로만 표시
- 채팅 내용: 예약 관련 문의만 허용, 증상·치료 상담은 진료실에서

### 의료법
- 앱에서 의료 상담·진단·처방 금지
- 채팅 메시지에 '이것은 의료 상담이 아닙니다' 고지 필수

## 저장소 구조
```
PTComm/
  App/        PTCommApp.swift (진입점)
  Models/     PatientModels.swift
  Views/      LoginView · MainTabView · AppointmentView
              MessagingView · ProfileView · ConsentView
  ViewModel/  PTViewModel.swift
  Supabase/   SupabaseClient · PTRepository
  Design/     AppDesign.swift
supabase/     01_schema.sql · 02_rls.sql · 03_scales.sql
docs/         개인정보처리방침.md
```

### 탭 순서 (MainTabView)
`예약` · `설문`(대기 중 자가설문, 요청 수 배지) · `문의` · `알림` · `내 정보`

## 핵심 기능
1. **예약 확인·변경·취소**: 예약 목록 조회, 날짜 변경 요청
2. **대기 중 자가설문**: 병원이 요청한 한국인 정신건강 척도(NDS·NAS·NSS)를 내원 후 대기 중 응답 → 병원 차트로 전송
3. **진료팀 문의 채팅**: 예약 관련 질문만 (의료 상담 아님 고지)
4. **복약 알림**: 로컬 알림 (처방 내용 표시 안 함, 시간만)
5. **동의서 관리**: 수집 동의 이력 확인·철회
6. **내 정보**: 연락처 업데이트

## 대기 중 자가설문 (한국인 정신건강 척도) — HospitalChart 연동
- **흐름**: 병원(HospitalChart)이 척도 요청 → 환자가 대기 중 PTComm '설문' 탭에서 응답·제출 → 병원 차트에 자동 반영.
- **연결 키**: `patient_accounts.chart_number` ↔ 병원 `patients.chart_number`. 공유 테이블 `scale_requests`.
- **SQL**: `supabase/03_scales.sql` (`scale_requests` + RLS: 본인 차트번호 설문만 조회, requested→submitted 제출만 허용).
- **낙인 방지 원칙(절대)**: 환자 앱은 **점수·심각도·진단·해석을 일절 표시하지 않음**. 문항 응답만 수집·전송하고, 결과 해석은 진료실(의사)에서만. 문항 제목도 진단명 대신 '마음건강 설문'으로 중립 표기.
- 코드: `Models/ScaleModels.swift`(문항·요청) · `Views/ScaleSurveyView.swift`(목록·응답) · `PTRepository.submitScale`.

## 주의
- 환자 앱이므로 진단·처방 정보는 **절대** 백엔드에서 조회하지 않음
- 예약 테이블만 접근 (RLS로 본인 예약만)
- 모든 채팅은 직원이 검토 후 답변 (자동 답변 금지)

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
supabase/     01_schema.sql · 02_rls.sql
docs/         개인정보처리방침.md
```

## 핵심 기능
1. **예약 확인·변경·취소**: 예약 목록 조회, 날짜 변경 요청
2. **진료팀 문의 채팅**: 예약 관련 질문만 (의료 상담 아님 고지)
3. **복약 알림**: 로컬 알림 (처방 내용 표시 안 함, 시간만)
4. **동의서 관리**: 수집 동의 이력 확인·철회
5. **내 정보**: 연락처 업데이트

## 주의
- 환자 앱이므로 진단·처방 정보는 **절대** 백엔드에서 조회하지 않음
- 예약 테이블만 접근 (RLS로 본인 예약만)
- 모든 채팅은 직원이 검토 후 답변 (자동 답변 금지)

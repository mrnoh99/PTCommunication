# 아주 정신과 환자 앱 (PTCommunication)

정신건강의학과 외래 환자용 예약·연락 iOS 앱

## 기술 스택
- **플랫폼**: iOS 16.0+
- **UI**: SwiftUI
- **백엔드**: Supabase
- **빌드**: XcodeGen (`project.yml`)

## 시작하기
```bash
brew install xcodegen
cp local.properties.example local.properties  # Supabase 설정 입력
xcodegen generate
open PTComm.xcodeproj
```

## 법령 안내
- 개인정보 최소 수집 (개인정보보호법)
- 진단명 비표시 (정신건강복지법 낙인 방지)
- 의료 상담 기능 없음 (의료법)

# 🏠 한수네 가족 클라우드 (Hansu Home Cloud)

우리 가족만을 위한 프라이빗 사진/동영상 클라우드 앱입니다.

## TL;DR (Quickstart)
1) 서버: `docs/SERVER_SETUP.md`대로 **PocketBase** 세팅
2) 앱: `lib/core/config.dart`에서 `pocketbaseUrl`을 내 서버 URL로 변경
3) 실행: `flutter run`

> 이 저장소는 “가족용 프라이빗 미디어”가 핵심이라, 공개 배포보다는 **개인 서버 + 가족 계정** 운영을 전제로 합니다.

## ✨ 주요 기능

- 📸 **사진 업로드**: 갤러리에서 사진을 선택하여 업로드
- 📅 **날짜별 자동 정리**: 촬영 날짜 기준으로 사진을 자동 그룹화
- 📍 **위치 정보 추출**: EXIF 메타데이터에서 GPS 좌표 자동 추출
- 🔒 **프라이빗**: 우리 가족만 접근 가능한 개인 서버
- 📱 **크로스 플랫폼**: Android, iOS 동시 지원

## 🛠 기술 스택

### 앱 (Frontend)
- **Flutter** - 크로스플랫폼 모바일 앱 개발
- **Riverpod** - 상태 관리
- **CachedNetworkImage** - 이미지 캐싱
- **PhotoView** - 확대/축소 가능한 이미지 뷰어

### 서버 (Backend)
- **PocketBase** - 경량 백엔드 (DB + 파일 저장 + 인증)
- **Cloudflare Tunnel** - 안전한 외부 접속

## 📁 프로젝트 구조

```
lib/
├── main.dart                 # 앱 진입점
├── core/
│   └── config.dart           # 설정 (서버 URL 등)
├── models/
│   └── photo.dart            # 사진 데이터 모델
├── services/
│   ├── exif_service.dart     # EXIF 메타데이터 추출
│   └── pocketbase_service.dart # PocketBase API 연동
├── providers/
│   └── providers.dart        # Riverpod 상태 관리
└── features/
    ├── auth/
    │   └── login_screen.dart # 로그인/회원가입 화면
    ├── gallery/
    │   └── gallery_screen.dart # 메인 갤러리 화면
    └── photo_detail/
        └── photo_detail_screen.dart # 사진 상세 화면
```

## 🚀 시작하기

### 1. 서버 설정 (집 컴퓨터)
`docs/SERVER_SETUP.md` 파일을 참고하여 PocketBase 서버를 설정하세요.

### 2. 앱 설정
`lib/core/config.dart`에서 서버 URL을 수정하세요:

```dart
static const String pocketbaseUrl = 'https://cloud.yourdomain.com';
```

### 3. 앱 빌드 및 실행

```bash
# 개발 모드 실행
flutter run

# Android APK 빌드
flutter build apk --release

# iOS 빌드 (Mac 필요)
flutter build ios --release
```

## 📝 할 일 목록

- [x] 기본 앱 구조
- [x] 로그인/회원가입
- [x] 사진 업로드
- [x] 날짜별 그룹화
- [x] EXIF 메타데이터 추출
- [ ] 지도 뷰 (위치별 사진 보기)
- [ ] 동영상 지원
- [ ] 자동 백업 기능
- [ ] 공유 앨범

## 💡 비용

| 항목 | 비용 |
|------|------|
| 서버 하드웨어 | 기존 PC 활용 = $0 |
| 저장 공간 | 기존 HDD 활용 = $0 |
| 도메인 | ~$10/년 (선택) |
| **월간 총비용** | **$0** |

## 🔐 보안/운영 메모
- 사진/영상은 민감 데이터라서 **공개 저장소/공개 버킷에 원본을 올리지 않기**
- 외부 노출은 Cloudflare Tunnel 같은 방식으로 최소화하고, 인증/권한을 우선
- 백업(오프사이트/2중화) 없이 운영하면 리스크가 큼: 자동 백업 기능(할 일)에 포함

## 📄 라이선스

이 프로젝트는 가족용 개인 프로젝트입니다.

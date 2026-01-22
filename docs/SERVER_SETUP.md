# 가족 클라우드 - 서버 설정 가이드

집에 있는 컴퓨터(서버)에서 이 가이드를 따라해주세요!

---

## 📋 준비물
- 인터넷에 연결된 컴퓨터 (Windows, Mac, 또는 Linux)
- 사진을 저장할 충분한 하드디스크 용량

---

## 1단계: PocketBase 설치하기

PocketBase는 우리 클라우드의 "두뇌" 역할을 합니다. 데이터베이스와 파일 저장을 담당해요.

### 1-1. 다운로드
1. 웹 브라우저에서 [https://pocketbase.io/docs/](https://pocketbase.io/docs/) 접속
2. 우측 상단 **Download** 버튼 클릭
3. 운영체제에 맞는 버전 선택:
   - Windows: `pocketbase_x.xx.x_windows_amd64.zip`
   - Mac (Intel): `pocketbase_x.xx.x_darwin_amd64.zip`
   - Mac (M1/M2): `pocketbase_x.xx.x_darwin_arm64.zip`
   - Linux: `pocketbase_x.xx.x_linux_amd64.zip`

### 1-2. 압축 풀기
다운받은 파일을 원하는 폴더에 압축 해제합니다.
- 예: `C:\FamilyCloud` (Windows) 또는 `~/FamilyCloud` (Mac/Linux)

### 1-3. 실행하기

**Windows:**
1. 시작 메뉴에서 "PowerShell" 검색 후 실행
2. 아래 명령어 입력:
```powershell
cd C:\FamilyCloud
.\pocketbase.exe serve
```

**Mac/Linux:**
1. 터미널 앱 실행
2. 아래 명령어 입력:
```bash
cd ~/FamilyCloud
chmod +x pocketbase  # 처음 한 번만
./pocketbase serve
```

### 1-4. 관리자 계정 만들기
1. 브라우저에서 `http://127.0.0.1:8090/_/` 접속
2. 이메일과 비밀번호를 입력해서 **관리자 계정** 생성
3. 이 계정은 서버 관리용이에요. 앱 사용자 계정과는 달라요!

---

## 2단계: 데이터베이스 설정하기

앱에서 사용할 "photos" 컬렉션을 만들어야 해요.

### 2-1. 컬렉션 생성
1. PocketBase 관리자 페이지 (`http://127.0.0.1:8090/_/`)에 로그인
2. 좌측 **Collections** 메뉴 클릭
3. **+ New collection** 버튼 클릭
4. 이름: `photos` 입력
5. **Create** 클릭

### 2-2. 필드 추가
`photos` 컬렉션에 아래 필드들을 추가하세요:

| 필드 이름 | 타입 | 옵션 |
|----------|------|------|
| `file` | File | Required, Max 50MB, 이미지/동영상 허용 |
| `thumbnail` | File | (선택) 썸네일용 |
| `taken_at` | DateTime | (선택) 촬영일시 |
| `latitude` | Number | (선택) 위도 |
| `longitude` | Number | (선택) 경도 |
| `location_name` | Text | (선택) 위치 이름 |

### 2-3. API 규칙 설정
1. `photos` 컬렉션 클릭
2. **API Rules** 탭 클릭
3. 아래처럼 설정 (로그인한 사용자만 사용 가능하게):
   - **List/Search rule**: `@request.auth.id != ""`
   - **View rule**: `@request.auth.id != ""`
   - **Create rule**: `@request.auth.id != ""`
   - **Update rule**: `@request.auth.id != ""`
   - **Delete rule**: `@request.auth.id != ""`

---

## 3단계: 외부 접속 설정 (Cloudflare Tunnel)

집 밖에서도 사진을 볼 수 있게 해주는 마법의 터널이에요! 🚇

### 3-1. Cloudflare 가입
1. [https://dash.cloudflare.com/sign-up](https://dash.cloudflare.com/sign-up) 접속
2. 무료 계정 생성

### 3-2. 도메인 연결 (무료 도메인 또는 기존 도메인)
- 무료 도메인: [Freenom](https://www.freenom.com) 등에서 무료 도메인 획득 후 Cloudflare에 등록
- 또는 Cloudflare에서 저렴한 도메인 구매 (~$10/년)

### 3-3. Tunnel 생성
1. Cloudflare 대시보드에서 **Zero Trust** 클릭
2. **Networks** → **Tunnels** 이동
3. **Create a tunnel** 클릭
4. 이름 입력 (예: `family-cloud`)
5. **Save tunnel** 클릭

### 3-4. Connector 설치
Cloudflare가 보여주는 명령어를 복사해서 서버 컴퓨터 터미널에 붙여넣기!

### 3-5. Public Hostname 설정
1. Tunnel 설정에서 **Public Hostname** 탭 이동
2. **Add a public hostname** 클릭
3. 설정:
   - Subdomain: `cloud` (또는 원하는 이름)
   - Domain: 본인 도메인 선택
   - Service Type: `HTTP`
   - URL: `localhost:8090`
4. **Save** 클릭

---

## 4단계: 앱 설정 변경

앱에서 서버 주소를 변경해야 해요!

`lib/core/config.dart` 파일을 열고:

```dart
static const String pocketbaseUrl = 'https://cloud.yourdomain.com';
```

`yourdomain.com`을 본인의 도메인으로 변경하세요.

---

## 5단계: 테스트

1. 핸드폰 Wi-Fi 끄기 (LTE/5G 사용)
2. 브라우저에서 `https://cloud.yourdomain.com/_/` 접속
3. PocketBase 로그인 화면이 보이면 **성공!** 🎉

---

## 🔧 자동 시작 설정 (선택)

컴퓨터를 켤 때마다 자동으로 서버가 실행되게 하려면:

**Windows (작업 스케줄러):**
1. 작업 스케줄러 열기
2. 새 작업 만들기
3. 트리거: "시스템 시작 시"
4. 동작: `C:\FamilyCloud\pocketbase.exe serve`

**Mac (launchd):**
```bash
# ~/Library/LaunchAgents/io.hansu.pocketbase.plist 파일 생성
```

**Linux (systemd):**
```bash
sudo nano /etc/systemd/system/pocketbase.service
# 서비스 파일 작성 후
sudo systemctl enable pocketbase
sudo systemctl start pocketbase
```

---

## 💡 팁

- **백업**: `pb_data` 폴더를 정기적으로 백업하세요. 모든 데이터가 여기에 있어요!
- **용량 확인**: 하드디스크 용량이 부족하면 사진 업로드가 실패해요.
- **보안**: PocketBase 관리자 비밀번호는 강력하게 설정하세요.

---

문제가 있으면 언제든 물어보세요! 🙌

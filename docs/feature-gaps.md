# Chrome과 다른 점과 해결 방법 (2026-12-13 확인)

## 1. 피싱·악성 사이트 차단: 내 Google API 키를 넣으면 켤 수 있음 (실제 키로는 아직 미확인)
1. https://groups.google.com/a/chromium.org/g/chromium-dev 에 가입 (메일 수신은 꺼도 됨)
2. 같은 계정으로 https://console.cloud.google.com 에서 프로젝트 생성
3. "Safe Browsing API" 사용 설정 (약관 확인. 비상업 용도 제한이 있는지 여기서 확인)
4. 사용자 인증 정보 → API 키 생성 → 키 복사
5. 터미널에서: `mkdir -p ~/.config/swash && pbpaste > ~/.config/swash/google-api-key`
6. `./scripts/set-google-api-key.sh` 실행 후 Swash 다시 열기 (빌드할 때마다 다시 실행)

키는 저장소에 넣지 않는다. release-mac.sh는 배포본에서 키를 지운다.

## 2. Touch ID 패스키: Apple Developer 계정 필요 (연 $99)
Developer ID 서명, 프로비저닝 프로파일, 키체인 그룹 설정이 필요하다. 계정이 생기면 빌드 설정을 작업한다.
공증도 함께 하면 처음 열 때 뜨는 경고가 없어진다. iCloud 키체인 패스키는 Apple의 별도 승인이 필요하다.

## 3. DRM 영상 (인프런, OTT): Google Widevine 라이선스 필요
Google에 라이선스를 신청해야 한다. 작은 개인 프로젝트는 거절된 사례가 있다. 다른 앱의 Widevine을 복사해 넣는 방법은 쓰지 않는다.

## 음성 입력: 해결 (2026-12-13, 내 Mac 빌드)
웹페이지 음성 입력은 Apple 음성 인식(Speech 프레임워크)을 쓴다. 기기 안 처리를 지원하는 언어(ko-KR, en-US 확인)는
음성이 밖으로 나가지 않고, 그 밖의 언어는 Apple 서버로 간다. 처음 쓸 때 macOS가 허용을 묻는다.
확인: 음성 파일을 오디오 트랙으로 넣어 한국어 인식. 실제 마이크로 말하는 확인은 남아 있다. 0.1.5부터 들어 있다.

## 4. 보안 업데이트
`./scripts/check-chromium-update.sh` 로 확인한다. "UPDATE NEEDED"면 새 Chromium에 패치를 다시 적용해 빌드·배포한다.

## 해결할 수 없는 것
- Google 계정 동기화: Chromium 빌드의 로그인은 제한되어 있다. https://github.com/chromium/chromium/blob/main/docs/api_keys.md

## 미확인
- 웹 알림: 시험 환경에서는 Chrome도 시간 초과여서 판단할 수 없었다. 실제 사이트에서 확인해야 한다.
- 위치: 소스상 macOS 위치 서비스를 먼저 쓴다. 실제 동작은 확인하지 않았다.

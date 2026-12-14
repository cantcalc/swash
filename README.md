# Swash

Swash는 Chromium을 기반으로 만든 macOS(Apple Silicon)용 브라우저입니다. 흑백 톤의 디자인, 워크스페이스 전환, 한국어·영어 화면을 제공합니다.

Swash is a Chromium-based browser for Apple Silicon Macs, with a monochrome design, workspaces and a Korean or English interface.

## 설치

1. [Releases](https://github.com/cantcalc/swash/releases/latest)에서 `Swash-<버전>-mac-arm64.zip`을 받습니다.
2. 압축을 풀고 `Swash.app`을 **응용 프로그램** 폴더로 옮깁니다. 다른 폴더에서 실행하면 자동 업데이트가 동작하지 않습니다.
3. 처음 열 때 macOS가 "확인할 수 없는 개발자"라며 막으면 **시스템 설정 → 개인정보 보호 및 보안**에서 **그래도 열기**를 누릅니다. Swash는 아직 Apple Developer ID로 서명·공증하지 않았습니다.
4. 처음 실행할 때 저장된 비밀번호를 보호하는 키체인 접근을 묻습니다. 로그인 암호를 입력하고 **항상 허용**을 누릅니다. 업데이트 후에도 한 번 더 물을 수 있습니다.

## 주요 기능

- **워크스페이스**: 툴바의 워크스페이스 버튼을 누르면 워크스페이스 화면이 열립니다. 다른 워크스페이스를 고르면 지금 창이 닫히고, 다시 돌아오면 닫혔던 탭이 복원됩니다. 워크스페이스마다 로그인, 쿠키, 기록, 북마크, 확장이 따로 보관됩니다.
- **디자인**: 설정 → 디자인에서 다크·화이트·회색·사용자 지정 테마, 탭 모양, 새 탭 배치를 고릅니다. 툴바의 홈·분할 보기·시크릿 창·설정·워크스페이스 버튼을 각각 보이거나 숨길 수 있습니다.
- **언어**: 설정 → 언어 → 브라우저 언어에서 한국어나 English를 고릅니다. Mac의 언어 설정과 따로 적용됩니다.
- **업데이트**: Swash가 이 저장소의 Releases에서 새 버전을 확인하고 내려받습니다. 내려받은 파일은 서명을 확인한 뒤, Swash를 종료하거나 다시 시작할 때 설치됩니다. 설정 → Swash 정보에서 바로 확인할 수도 있습니다.
- **확장 프로그램**: Chrome 웹 스토어의 확장을 그대로 사용할 수 있습니다.
- **음성 입력**: 웹페이지의 마이크 받아쓰기는 Apple 음성 인식을 씁니다.
- **아직 안 되는 것**: DRM 보호 영상, 피싱·악성 사이트 차단, Touch ID 패스키. 자세한 내용은 [docs/feature-gaps.md](docs/feature-gaps.md)에 있습니다.

## 소스에서 빌드

Swash는 고정한 Chromium 리비전(`chromium-revision`)에 `patches/null-mac.patch`와 `branding/`을 적용해 빌드합니다. Chromium의 [macOS 빌드 안내](https://chromium.googlesource.com/chromium/src/+/main/docs/mac_build_instructions.md)에 따라 전체 Xcode와 `depot_tools`를 준비한 뒤 실행합니다.

```sh
./scripts/build-mac.sh
```

- 체크아웃 위치는 기본으로 `checkout/`이며, `NULL_CHROMIUM_CHECKOUT`에 공백 없는 절대 경로를 지정해 바꿀 수 있습니다. 상위 폴더에 `node_modules`가 있으면 Chromium의 TypeScript 검사와 섞이므로 피합니다.
- 동시 작업 수는 `NULL_CHROMIUM_JOBS=4`처럼 줄일 수 있습니다.
- 결과물은 `checkout/src/out/NullMac/Swash.app`입니다.
- 내부 이름(`null-chromium`, `null-mac.patch`, `out/NullMac`)과 앱 식별자 `com.cantcalc.nullbrowser`, 데이터 폴더 `~/Library/Application Support/NULL Chromium`은 이전 이름(NULL) 시절의 데이터를 잇기 위해 그대로 둡니다.

## 릴리스

1. `VERSION`을 올리고 `./scripts/build-mac.sh`로 빌드합니다.
2. `docs/release-notes/<버전>.md`에 릴리스 노트를 씁니다.
3. `./scripts/release-mac.sh --publish`로 앱을 압축·서명하고 GitHub 릴리스 `v<버전>`을 만듭니다.

업데이트 파일은 Ed25519 키로 서명하며, 앱에는 공개 키만 들어 있습니다. 비밀 키(`~/.config/swash/update-signing-key`)는 저장소에 올리지 않습니다. 이 키를 잃어버리면 이미 설치된 Swash가 새 릴리스를 받을 수 없으므로 안전한 곳에 백업합니다.

## 라이선스

Swash의 스크립트와 패치는 [BSD 라이선스](LICENSE)를 따릅니다. Chromium과 포함된 서드파티 구성 요소는 각자의 라이선스를 따르며, 전체 목록은 앱의 `chrome://credits`에서 볼 수 있습니다.

개발 과정의 기록은 [docs/development-notes.md](docs/development-notes.md)에 있습니다.

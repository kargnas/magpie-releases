# magpie-releases (한국어판)

이 저장소는 [kargnas/magpie](https://github.com/kargnas/magpie)를 빌드하고 서명해서 [Releases](https://github.com/kargnas/magpie-releases/releases)에 올립니다. kargnas/magpie는 [yetone/magpie](https://github.com/yetone/magpie)에 한국어 번역을 더한 포크입니다. kargnas/magpie로 빌드한 앱은 이 저장소의 릴리스에서만 업데이트를 받습니다.

릴리스 태그는 `v<yetone/magpie 버전>-ko.<n>` 형식입니다. 예를 들어 `v0.1.6059-ko.1`은 yetone/magpie v0.1.6059를 바탕으로 한 첫 한국어판입니다. 버전은 숫자 단위로 비교합니다. `v0.1.6059-ko.2`는 `v0.1.6059-ko.1`보다 높고, `v0.1.6125-ko.1`은 `v0.1.6059-ko.9`보다 높습니다.

## 설치

### 직접 받기

[최신 릴리스](https://github.com/kargnas/magpie-releases/releases/latest)에서 받습니다.

- macOS, Apple Silicon: `magpie-darwin-arm64.dmg`
- macOS, Intel: `magpie-darwin-amd64.dmg`
- Windows: `magpie-windows-amd64.exe`, ARM은 `magpie-windows-arm64.exe`
- Linux: `magpie-linux-amd64`, `magpie-linux-arm64` (GTK 3과 WebKitGTK 4.1이 필요합니다)
- 터미널 전용: `magpie-cli-<os>-<arch>`

Windows 파일은 서명하지 않습니다. Windows가 실행을 막으면 "추가 정보"를 누른 뒤 "실행"을 누르세요. macOS 앱은 Apple 서명 시크릿이 있을 때만 Developer ID로 서명하고 공증합니다. 시크릿이 없으면 ad-hoc 서명만 하므로, 처음 열 때 Finder에서 앱을 오른쪽 클릭하고 "열기"를 고르세요.

설치한 앱은 스스로 업데이트합니다.

### Homebrew

```sh
brew tap kargnas/magpie-releases https://github.com/kargnas/magpie-releases
brew trust --tap kargnas/magpie-releases
```

`brew trust`는 Homebrew 7의 명령입니다. 그보다 오래된 Homebrew에서는 건너뛰세요.

터미널 전용 빌드를 macOS와 Linux에 `magpie`로 설치합니다.

```sh
brew install kargnas/magpie-releases/magpie
```

macOS 앱을 `/Applications`에 설치합니다.

```sh
brew install --cask kargnas/magpie-releases/magpie-app
```

yetone/magpie-releases 탭에도 같은 이름의 formula와 cask가 있습니다. 그래서 이름 앞에 탭을 붙입니다. 두 cask는 같은 `magpie.app`을 설치하므로, yetone/magpie-releases의 `magpie-app`이 이미 있으면 먼저 지우세요.

새 릴리스가 Latest가 되면 워크플로가 `Formula/magpie.rb`와 `Casks/magpie-app.rb`를 그 버전으로 바꿉니다. 그래서 `brew upgrade`로 새 버전을 받습니다.

## 업데이트 채널

앱 설정의 업데이트 채널마다 보는 곳이 다릅니다.

- 모든 버전(기본값): 이 저장소의 Latest 릴리스. 워크플로는 게시된 릴리스 중 가장 높은 버전에만 Latest 표시를 붙입니다.
- Daily: `channels` 브랜치의 `daily.json`. 가장 높은 한국어판입니다.
- Stable: `channels` 브랜치의 `stable.json`. yetone/magpie의 Stable 선택(yetone/magpie `channels` 브랜치의 `stable.json`)과 같거나 더 낮은 yetone/magpie 버전을 바탕으로 한 한국어판 중 가장 높은 것입니다.

두 파일의 형식은 `{"version":"0.1.6059-ko.1","urgent":false}`입니다. 워크플로는 릴리스를 게시할 때마다 두 파일을 다시 계산해 한 커밋으로 씁니다. 브랜치가 없으면 만듭니다. Stable 조건에 맞는 한국어판이 아직 없으면 `stable.json`은 그대로 둡니다.

## 릴리스 만들기

1. kargnas/magpie에 `v<yetone/magpie 버전>-ko.<n>` 태그를 push합니다. 워크플로는 그 태그의 커밋을 그대로 빌드합니다.
2. 예약 실행이 30분마다(UTC 기준 매시 7분과 37분) kargnas/magpie의 태그를 봅니다. 가장 높은 태그가 이 저장소에 게시된 모든 릴리스보다 높으면 그 태그를 빌드하고 게시합니다. 그런 태그가 없으면 실행은 바로 성공으로 끝납니다.
3. 직접 실행하려면 Actions → Release → Run workflow에서 `version`에 `v` 없는 버전(예: `0.1.6059-ko.1`)을 넣습니다. `publish`를 끄면 빌드만 하고 게시하지 않습니다.

예약 실행은 가장 높은 태그만 봅니다. 그보다 낮은 태그는 직접 실행으로만 빌드합니다. 빌드나 게시가 실패하면 게시된 릴리스가 생기지 않으므로, 다음 예약 실행이 같은 태그를 다시 빌드합니다.

실행은 한 번에 하나만 돕니다. 빌드가 도는 동안 기다리는 실행은 하나만 남고, 더 새로운 실행이 오면 그 자리를 차지합니다. 그래서 빌드 중에 직접 실행을 걸어 두면, 그 사이에 온 예약 실행 때문에 취소될 수 있습니다.

이 저장소의 Actions가 켜져 있어야 합니다. GitHub는 공개 저장소에 60일 동안 활동이 없으면 예약 워크플로를 끕니다. 그때는 Actions 탭에서 Release 워크플로를 다시 켜세요.

릴리스 하나는 이렇게 만들어집니다.

- macOS(arm64, amd64), Windows, Linux 앱과 터미널 전용 빌드를 만들고, 각 앱을 자기 플랫폼에서 실행해 게이트웨이가 응답하는지 확인합니다.
- `SHA256SUMS`, 그 ed25519 서명 `SHA256SUMS.sig`, SLSA build provenance를 만듭니다. 앱은 서명과 provenance를 확인한 업데이트만 설치합니다. provenance는 이 저장소의 `.github/workflows/release.yml`이 만든 것이어야 하므로 파일 이름을 바꾸면 안 됩니다.
- 릴리스 노트는 `scripts/notes.sh`가 씁니다. 바탕이 된 yetone/magpie 버전을 밝히는 한 줄, 이전 한국어판 이후 yetone/magpie-releases 릴리스의 영어 노트(최신순), 이 릴리스의 설치 안내 순서입니다. GitHub 본문 한도(125000자)를 넘으면 오래된 노트부터 빼고 yetone/magpie-releases 링크를 남깁니다.
- `channels` 브랜치와 Homebrew 탭을 갱신합니다.

## 시크릿

`release.yml`이 읽는 시크릿입니다. `GITHUB_TOKEN`은 GitHub가 자동으로 줍니다.

| 시크릿 | 필수 여부 | 용도 |
| --- | --- | --- |
| `UPDATE_SIGNING_KEY` | 필수 | `SHA256SUMS`를 서명하는 ed25519 개인 키(PEM). 공개 키가 kargnas/magpie `internal/update/signed.go`의 `signingKeys` 첫 항목과 같아야 합니다. 없거나 다르면 게시 단계가 실패합니다. |
| `MAC_CERTIFICATE_P12` | 선택 | Developer ID Application 인증서(.p12)의 base64. 없으면 macOS 앱을 ad-hoc 서명만 하고 공증하지 않습니다. |
| `MAC_CERTIFICATE_PASSWORD` | 선택 | 위 .p12의 비밀번호 |
| `APPLE_API_KEY_P8`, `APPLE_API_KEY_ID`, `APPLE_API_ISSUER` | 선택 | 공증에 쓰는 App Store Connect API 키. 있으면 이 키로 공증합니다. |
| `APPLE_ID`, `APPLE_APP_SPECIFIC_PASSWORD`, `APPLE_TEAM_ID` | 선택 | API 키가 없을 때 공증에 쓰는 Apple ID |

`MAC_CERTIFICATE_P12`를 넣으면 공증용 시크릿 두 묶음 중 하나도 꼭 넣어야 합니다. 없으면 공증 단계가 실패합니다.

`UPDATE_SIGNING_KEY`의 공개 키는 이렇게 확인합니다. 출력이 `signingKeys`의 첫 항목과 같아야 합니다.

```sh
openssl pkey -in update-key.pem -pubout -outform DER | tail -c 32 | base64
```

## 스크립트와 테스트

- `scripts/latest.sh`: 한국어판 태그의 순서, Latest 표시, 다음에 빌드할 태그, Stable 선택
- `scripts/notes.sh`: 릴리스 노트
- `scripts/update-tap.sh`: 게시된 릴리스의 `SHA256SUMS`로 Homebrew formula와 cask를 다시 씁니다.

`scripts/latest-test.sh`와 `scripts/notes-test.sh`는 가짜 `gh`로 두 스크립트를 확인합니다. 네트워크에 접속하지 않습니다.

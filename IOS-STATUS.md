# Astryx iOS 작업 기록

**2026-12-16 · P0–P4 완료 · P5 1·2차 완료 · 3차 보류**

## SwiftPM 연동

Xcode의 File → Add Package Dependencies에서 `https://github.com/chorim/astryx-ios.git`를 입력하고 Branch에 `main`을 지정한다. 앱 타깃에 Astryx를 추가한 뒤 `import Astryx`를 사용한다. 계약과 로직 호스트만 필요한 경우 AstryxNative를 선택한다. [패키지 안내](packages/native/apple/README.md)에 매니페스트 예제가 있다.

## 카탈로그 실행

입력 분류에서 체크박스 목록과 항목을 연다. 전체 선택과 항목별 선택, 잠금과 오류 해소를 확인할 수 있다. 상태 분류의 빈 상태에서 검색과 첫 사용 예제를, 로딩 윤곽에서 프로필·목록·카드와 동작 줄이기를 확인한다.

입력 분류에는 아이콘 버튼과 체크박스가 있다. 구성 분류에서 확인 대화상자와 하단 시트를 연다. 삭제는 예시 동작만 수행한다. 필터 열기에서 즐겨찾기만 보기를 변경한 뒤 적용하거나 닫아 차이를 확인한다.

구성 분류의 가로 스택과 세로 스택에서 정렬, 줄바꿈, 역순, 스크롤을 선택한다. 간격과 교차축 정렬, 오른쪽에서 왼쪽 방향을 변경할 수 있다. 중첩 노드에서 Chart 옆 저장 버튼을 눌러 동작 횟수를 확인한다.

우측 상단의 테마 이름을 누르면 카탈로그 설정이 열린다. 화면 모드와 글자 크기는 Selector, SwiftUI 사용 예 노출은 Switch로 제어한다. 기본값으로 재설정하면 자동 모드, 기기 글자 크기, Default 테마, 코드 표시 상태로 돌아간다. 입력 분류의 선택 메뉴 상세 화면에서 검색 상태를 고른 뒤 담당 팀을 누르면 검색 시트가 열린다.

- [AstryxCatalog.xcodeproj](packages/native/apple/Catalog/AstryxCatalog.xcodeproj)를 열고 AstryxCatalog 스킴과 iOS 17 이상 시뮬레이터를 선택한다. 앱 실행은 ⌘R, UI 테스트는 ⌘U다. 상위 패키지 상대 경로를 사용하므로 Catalog 폴더만 분리하지 않는다.
- 검색은 한국어 이름·영어 타입명·분류를 지원한다. 상단 설정에서 테마, 화면 모드, 글자 크기를 변경한다. 상세 화면 내 미리보기에서 동작을 확인한다. 목록의 축소 예제는 일정한 크기로 표시한다.
- [Login.swift](packages/native/apple/Catalog/App/Login.swift)는 저장소의 LoginTemplate을 한국어로 변형한 독립 예제다. 원본 갱신 시 입력 규칙과 접근성 변경을 비교한다. 예시 계정만 사용하고 네트워크 인증은 수행하지 않는다.
- [CatalogTests.swift](packages/native/apple/Catalog/UITests/CatalogTests.swift)는 사용자 설정과 분리한 테스트 전용 저장소를 사용한다. UI 캡처는 Xcode 테스트 리포트의 첨부 파일에 남는다. 구현 목록의 catalog 열은 셀의 접근성 식별자다.
- 저장소 루트에서 아래 명령으로 실행한다. device에 사용할 시뮬레이터 UDID를 입력한다.

```sh
device='시뮬레이터-UDID'
xcodebuild test -project packages/native/apple/Catalog/AstryxCatalog.xcodeproj -scheme AstryxCatalog -destination "platform=iOS Simulator,id=$device" -parallel-testing-enabled NO -testLanguage ko
```

처음 열면 이 파일, [계획](IOS-PLAN.md), [항목 목록](IOS-COVERAGE.tsv), 루트 [AGENTS.md](AGENTS.md)를 읽는다. 로컬 브랜치와 변경 파일, 아래 기준 커밋의 차이를 확인하고 이어간다.

## 기준점

- 저장소 [chorim/astryx-ios](https://github.com/chorim/astryx-ios) · main · `9f8959a353743653f0bd3f9c25973a79f6eb80ab`
- Mac에서 Documents/Development/Swift/astryx-ios에 클론했다. Xcode 27.1, Swift 6.4, Node 26.12.1을 사용했다.
- 최초 조사 범위는 분석과 계획 문서까지였다. 패키지 구현·테스트 소스와 생성물은 원본 그대로다. 우선순위와 지원 버전 제안은 제품 결정 전까지 잠정적이다.
- CLI 의존성만 저장소의 pnpm 11.10.0과 잠금 파일로 설치했다. 전체 웹 워크스페이스 빌드와 생성기 실행은 검증하지 않았다.

## 변경 전 실행 결과

| 대상 | 결과 |
| --- | --- |
| macOS Swift 패키지 | AstryxTests 250개와 AstryxNativeTests 10개 통과. 스크린샷은 iOS 전용 |
| macOS Templates | 로그인 테스트 2개 통과 |
| iPhone 17 Pro · iOS 26.5 영어 | 252 + 2 + 10개 모두 통과 |
| 같은 빌드 한국어 | 264개 중 4개 테스트에서 8건 실패. 스크린샷 2개와 계약 10개는 통과 |
| 기본 언어 ko-KR에서 캡처 | Button 16, TextInput 8, Card 6, Banner 4, Text 4, Heading 2로 PNG 총 40장 생성. 육안 비교와 실기기 접근성 평가는 미실시 |

### P0에서 수정한 원래 실패 사례

[현지화 구현](packages/native/apple/Sources/Astryx/Localization/AstryxStrings.swift)은 번들에서 문자열을 찾는다. [한국어 리소스](packages/native/apple/Sources/Astryx/Resources/ko.lproj/Localizable.strings)에 로드 중, 필수, 선택 사항 등이 있다. 아래 테스트는 수정 전 영어 기대값을 사용했다. 영어에서만 통과한 사실을 확인했다. 실제 한국어 결과가 모두 정확한지는 별도 검증한다.

- [ButtonTests.swift](packages/native/apple/Tests/AstryxTests/ButtonTests.swift) 16행 · 로딩 값 1건
- [TextInputTests.swift](packages/native/apple/Tests/AstryxTests/TextInputTests.swift) 43–44행, 91–92행 · 필수·선택 표시, 지우기, 오류 안내 4건
- [ThumbnailTests.swift](packages/native/apple/Tests/AstryxTests/ThumbnailTests.swift) 36–38행 · 대체 이름, 열기, 제거 3건

화면 검증에서는 사용 언어 리소스를 읽고 문자열 목록 검증에는 언어별 고정 기대값을 사용한다. 번역 기대값은 독립적으로 작성하고 보간된 필드명과 접근성 동작을 함께 검증한다. 앱 언어 강제 변경, 테스트 제외, 구현 함수를 기대값으로 다시 호출하는 방식은 피한다.

### 재현 절차

저장소 루트에서 시작한다. 기기 목록에서 사용할 시뮬레이터의 UDID를 정해 아래 변수에 넣는다. 한국어 실패가 남아 있으면 해당 명령의 종료 코드가 0이 아니다.

```sh
git status -sb
git rev-parse HEAD
cd packages/native/apple
work=$(mktemp -d)
swift test --scratch-path "$work/apple"
swift test --package-path Templates --scratch-path "$work/templates"
xcrun simctl list devices available
device='시뮬레이터-UDID'
mkdir -p "$work/png"
TEST_RUNNER_ASTRYX_SCREENSHOT_DIR="$work/png" xcodebuild test \
  -scheme AstryxNative-Package -destination "platform=iOS Simulator,id=$device" \
  -derivedDataPath "$work/ios" -parallel-testing-enabled NO -testLanguage en
xcodebuild test-without-building -scheme AstryxNative-Package \
  -destination "platform=iOS Simulator,id=$device" -derivedDataPath "$work/ios" \
  -parallel-testing-enabled NO -testLanguage ko
```

## 기록 유지

- 작업 시작 시 브랜치·커밋·로컬 변경을 확인한다. 루트 지침의 CLI 초기 조회와 편집 대상별 명세 조회를 수행한다.
- 목록은 루트에서 `node packages/cli/clients/cli/bin/astryx.mjs component --list`로 얻은 이름과 import를 기준으로 한다. 동명 공개 SwiftUI 뷰, 생성 파일, AstryxNodeView의 실제 분기, Swift 명세를 각각 확인한다. 대시 표시는 해당 파일 없음이다. wireRendered는 직접 분기가 있는 경우만 yes다.
- 단계가 끝날 때마다 이 파일에 날짜, 변경 이유, 완료 근거, 남은 위험, 다음 한 가지 작업을 기록한다. 구현 목록의 경로와 상태도 갱신한다. 계획이 바뀌면 이전 결정과 변경 근거를 함께 남긴다.
- 이번 결정은 기존 Apple 패키지를 확장하고 현지화 기준을 먼저 안정화하는 것이다. 아래 작업 일지에 이후 변경 사항을 기록한다.

## 작업 일지

- 2026-12-16 · P0 착수. main 9f8959a35 및 기존 문서 확인. 한국어와 영어 카탈로그의 접근성 문구 8개와 인자 위치를 대조했다.
- P0 변경 · 뷰 검증은 현재 언어 리소스의 키와 보간을 비교한다. 영어·한국어의 8개 기대 문구와 인자 순서는 독립된 테스트로 고정했다. 라이브러리 소스는 그대로 유지했다.
- P0 완료 · iPhone 17 Pro iOS 26.5에서 en 빌드 테스트와 ko test-without-building 각각 265개 통과. macOS 261개와 Templates 2개 통과. 다음은 P1 별도 앱 및 UI 테스트 타깃 구성.
- P1 프로젝트 · iOS 17 이상 AstryxCatalog와 UI 테스트 타깃 및 공유 스킴을 구성했다. 상위 Apple 패키지의 Astryx 제품을 로컬로 연결한다.
- P1 탐색 · 이름·한글 검색과 6개 필터, 8종 테마, 화면 모드 및 글자 크기 선택을 구현했다. 설정을 앱 로컬에 저장하고 설정 화면 자체는 기기 글자 크기를 따른다.
- P1 예제 · 12개 미리보기와 상태별 상세 화면, 긴 한국어 문구, 클릭·입력·선택·첨부 제거 및 초기화를 연결했다. 다음은 로그인 흐름과 시뮬레이터 검증이다.
- P1 로그인 · 원본 LoginTemplate을 한국어 예제로 적용했다. 빈 입력 오류와 예시 값 채우기, 2초 로딩·성공, 화면 이탈 시 작업 취소를 로컬에서 처리한다.
- P1 빌드 · SwiftPM은 arm64, 앱은 arm64와 x86_64를 함께 요구해 실패했다. Debug의 ONLY_ACTIVE_ARCH를 활성화했다.
- P1 첫 실행 · 시뮬레이터에서 상단 브랜드가 내비게이션 버튼 안에서 잘리고 미리보기 아바타가 넘치는 것을 확인했다. 머리글을 본문으로 옮기고 미리보기 크기를 줄였다.
- P1 UI 테스트 · 12개 상세 화면 이동·상태 전환·초기화, 검색·테마·최대 글자 크기, 로그인 오류·로딩·성공을 검사하는 XCUITest를 추가했다.
- P1 사용 예 · 상세 화면 12곳에 선택·복사할 수 있는 SwiftUI 최소 호출 예제를 추가했다. 데모에 입력한 내용은 코드 예제에 반영하지 않는다.
- P1 검증 · iOS 26.5의 12개 화면 순회와 두 번째 상태 선택·초기화, 버튼 반응 및 로그인 오류·예시 입력·성공 테스트가 통과했다. 실제 기기용 Release도 서명 없이 빌드했다. 실기기 설치 검증은 별도다.
- P1 검증 보강 · UI 테스트 3개는 통과했지만 캡처에서 테마·크기 미적용이 보였다. 강제 실행 인자를 없애고 테스트용 설정 저장소를 분리했다. 제목 실측 높이 증가 조건을 추가했다.
- P1 재검증 · 테스트용 설정 분리 후 Matcha 다크 배경과 한국어 장문을 캡처로 확인했다. 최대 크기에서 실측 높이 증가도 통과했다. 8개 테마 전환과 분류 필터, 실제 타이핑을 검증 항목에 추가했다.
- P1 추가 검증 · 8종 테마의 선택 상태, 카테고리 필터, 키보드 입력 확인, 로그인 중 문구와 성공 표시를 확인했다. 전체 UI 테스트에 컴포넌트별 상태 캡처를 포함했다.
- P1 문서 · 구현 목록 179개에 catalog 열을 추가하고 12개 화면에 식별자를 연결했다. 실행법과 테스트 명령을 문서화했다. 변경 후 iOS 기기용 Release 컴파일도 성공했다.
- P1 완료 · 최종 AstryxCatalog UI 테스트 4개 모두 통과. 첨부 17장 중 상세 12장의 이름과 목록의 12개 식별자가 일치한다. 앱을 iPhone 17 Pro 시뮬레이터에서 다시 실행했다.
- 검증 범위 · 영어·한국어 패키지와 한국어 카탈로그 UI를 iOS 26.5에서 확인했다. 실기기 VoiceOver, iOS 17 런타임, 모든 테마와 상태의 조합, 웹과의 픽셀 비교는 미실시다. 로그인은 서버에 접속하지 않는다.
- P1 종료 시점의 다음 작업 · P2 Badge의 생성 계약과 Core 문서를 비교하고 표시 상태, 테마, 접근성 테스트부터 설계한다. 아직 P2 코드는 작성하지 않았다.
- 2026-12-16 · P2 시작. 기존 Apple 생성 계약과 카탈로그 상태 확인. Badge 14종, Divider 두 방향, ProgressBar 5종과 marks·무한 진행을 대상으로 삼았다.
- P2 Badge·Divider · 14개 색상 쌍과 한 줄 말줄임·전체 문구 툴팁, 가로·세로 구분선과 선택적 라벨·강조를 구현했다. 전체 너비는 가장 가까운 Card 여백만 상쇄한다.
- P2 ProgressBar · 값·최댓값 정규화, 지역화된 백분율, 목표선·툴팁과 역방향 배치, 무한 진행과 모션 감소 시 제자리 점멸을 구현했다. 세 종류 모두 노드에서 같은 뷰로 렌더링한다.
- P2 테스트 · Badge 크기와 말줄임, 구분선 방향·전체 여백, 진척도 경계값과 RTL, 세 뷰의 노드·직접 호출 픽셀 비교를 추가했다.
- P2 첫 검증 · 직접 호출과 노드 픽셀 비교는 통과했다. RTL 검사에서 좌표 이중 반전을 발견해 SwiftUI의 기본 방향 처리를 사용하도록 수정했다.
- P2 RTL 수정 후 macOS DisplayTests 5개 모두 통과. 전체 macOS·영어·한국어 회귀 검증 시작.
- P2 카탈로그 · 배지 14색, 구분선 5상태·강조, 진행 막대 7상태·값·최대치·목표선·모션 설정을 추가했다. 검색·필터·코드 예제와 UI 순회도 15개로 확장했다.
- P2 회귀 · 영어·한국어 iOS 각각 270개, macOS와 템플릿 268개 통과. 읽기 전용 시스템 모션 설정은 유지하고 컴포넌트가 추가로 모션 감소를 요청할 수 있게 했다. 전용 UI 테스트를 추가했다.
- P2 전용 UI 검증 · 14번째 배지 색상, 세로 라벨·강조와 카드 전체 너비, 최대치 하향 조정·슬라이더·무한 진행·모션 감소·초기화 테스트가 통과했다. 캡처에서 18/50 = 36% 및 목표선 두 개를 확인했다.
- P2 문서 · Apple README에 API와 경계값 정책을 기록했다. IOS-COVERAGE.tsv에서 새 뷰 경로, 노드 렌더링, 카탈로그 식별자를 갱신했다. 카탈로그 15개, 노드 렌더링 14개다.
- P2 빌드 · 서명 없는 iOS 기기 Release 빌드와 15개 순회 검증이 통과했다. 모션 감소 확인을 포함해 최종 패키지 검증을 실행한다.
- P2 완료 · 최종 iPhone 17 Pro iOS 26.5에서 영어와 한국어 각각 270개 통과, 언어별 렌더링 PNG 50장 생성. macOS 패키지 266개 및 Templates 2개 통과. UI 테스트 5개 전부 통과. 상세 화면 15장의 식별자가 전체 목록과 일치한다.
- 범위 · Apple 생성 계약을 사용한다. 웹의 임의 Badge 아이콘 슬롯과 값 포맷 콜백은 Apple 계약에 없다. 실기기 VoiceOver와 iOS 17 런타임은 미검증이다.
- P2 종료 시점의 다음 작업 · P3 Switch와 Selector의 값 변경·키보드·접근성 요건을 대조한 뒤 설정 화면을 만든다. 아래에 P3 작업 결과를 기록한다.
- 2026-12-16 · P3 시작. Switch와 Selector 생성 계약 및 카탈로그 구조를 확인했다. 값 변경은 부모가 소유하고 UI와 노드가 같은 변경 경로를 사용한다.
- P3 Switch · 기본 Toggle에 제어형 바인딩, 필수·선택 문구, 로딩과 비활성 차단, 접근성 힌트와 피드백을 연결했다. 상태 표시는 Selector와 공유한다.
- P3 Selector · SwiftUI 메뉴, 검색 시트, Return 선택, 선택 해제와 중복·잠금 보호를 추가했다. 선택 해제는 SwiftUI nil 및 노드 null로 분리한다. 두 컨트롤을 노드 렌더러에 연결했다.
- P3 빌드 · 공통 필드 툴팁의 Swift 6 격리 오류를 수정해 UI 렌더링을 메인 액터에 묶었다.
- P3 테스트 · 기존 macOS 266개 통과 후 변경 횟수, 값 잠금, 빈 문자열과 nil, 이름·힌트 및 노드 이벤트를 검증하는 4개 테스트와 렌더링 캡처를 추가했다.
- P3 카탈로그 · 17개로 확장했다. 새 설정 화면에서 테마 8개와 두 Selector로 모드·글자 크기를 고르고 Switch로 사용 예를 표시한다. 상세 화면에서 검색·해제, 잠금, 오류·로딩 상태를 체험한다.
- P3 패키지 · en·ko 각각 274개, macOS와 템플릿 272개 통과. 앱 빌드 후 컨트롤 조작과 설정 유지·초기화, 필터링 후 Return 선택 UI 테스트를 추가했다.
- P3 동작 확인 · 선택/해제와 검색 후 Return 선택, 1회 변경, 잠금 상태, 설정 화면에서 코드 예 숨김 및 초기화, Matcha 다크 모드와 큰 글자 테스트가 통과했다. 17개 순회 및 XCTest 접근성 이름·특성 검사를 시작했다.
- P3 문서 · 구현 목록 179개 중 공개 뷰 및 카탈로그 17개, 노드 렌더링 16개로 갱신했다. 설정 실행 경로 및 선택 해제·중복 옵션 정책을 문서화했다.
- P3 완료 · iPhone 17 Pro, iOS 26.5의 UI 테스트 8개 모두 통과. 카탈로그 항목 17개와 상세 화면 캡처 17개를 대조했다. 패키지 화면 캡처는 언어별 58장이다. 기기용 Release 컴파일도 성공했다.
- 접근성 범위 · XCTest로 두 컨트롤과 설정 화면의 이름·특성을 검사하고 라벨 숨김, 비활성, 검색 후 Return 선택을 확인했다. 서명 설치, 실제 VoiceOver 낭독 및 외부 키보드 전체 탐색은 미검증이다.
- P3 종료 시점 · P4에 HStack과 VStack 정렬·간격·자식 렌더링을 배정했다.
- 2026-12-16 · P4 시작. 두 생성 계약과 Stack 명세를 확인했다. 기존 시스템 스택과 이름 충돌을 방지하기 위해 SwiftUI와 Astryx 모듈을 명시한다.
- P4 호환성 · 기존 기본 스택 호출에 SwiftUI 접두사를 붙였다. 두 노드 분기는 원래 키와 send 콜백을 유지한 AstryxNodeList를 자식으로 전달한다.
- P4 구현 · 가로·세로 공통 Layout에 테마 간격, 방향별 패딩, 여섯 가지 주축 정렬, 교차축 정렬, 역순 줄바꿈과 스크롤을 적용했다.
- P4 검증 · 기존 macOS 테스트 270개 통과. 정렬 분배와 우선순위, RTL, 양방향 줄바꿈, 최대 글자 크기의 회귀 테스트와 화면 캡처를 추가했다.
- P4 검증 중 · macOS의 기본 SwiftUI.Text 높이가 변하지 않아 동적 서체 검증 대상을 패키지의 Astryx.Text로 변경했다.
- P4 카탈로그 · 가로·세로 스택과 표시 상태 10개, 간격·교차축 정렬·RTL 조절, 중첩 JSON 예제를 추가했다. macOS 276개 테스트 통과.
- P4 중첩 노드 검증 · Chart 대체 표시 옆 저장 버튼의 키와 onClick 전달, 동작 1회 표시를 확인했다. 캡처 검토 후 간격·교차축 선택기에 항목명을 표시했다.
- P4 문서 · [패키지 사용 예](packages/native/apple/README.md)에 모듈명 구분, 간격·정렬의 기본값과 스크롤 방향을 정리했다. 항목 179개 중 카탈로그 19개, 노드 렌더링 18개다.
- P4 화면 검토 · iOS 26.5 한국어·영어 각 280개 테스트 통과. 언어별 캡처 64장 중 새 스택의 최대 글자 크기 문장과 RTL 배지 순서를 확인했다. 템플릿 테스트 2개와 기기용 무서명 Release 빌드도 성공했다.
- P4 추가 확인 · iPhone 17e에서 Astryx.Text로 수정한 최대 글자 테스트를 포함한 스택 테스트 6개가 모두 통과했다. iPhone 17 Pro에서 19개 카탈로그 상세 화면 순회와 초기화도 통과했다.
- P4 완료 · 카탈로그 UI 테스트 9개 모두 통과. 19개 상세 화면 캡처와 구현 목록 식별자 19개를 대조했다. 중첩 노드 이벤트, RTL 역순 배치, 세로 스크롤 예제의 접근성 명칭과 특성을 검사했다.
- 검증 범위 · 실제 기기 VoiceOver 낭독과 웹 화면 대조는 남아 있다. 스크롤은 SwiftUI ScrollView를 사용하고 줄바꿈 시 줄이 쌓이는 방향으로 이동한다.
- P4 종료 시점 · P5에 남은 160개 분류와 우선 4개 구현을 배정했다.
- 2026-12-16 · P5 시작. 기준 커밋 9f8959a35와 기존 작업을 확인했다. 우선 네 항목에는 Apple 생성 계약이 없어 SwiftUI API로 제공하고 wire 지원은 별도 표기한다.
- P5 분류 · 160개를 직접 구현 36개, 시스템 조합 55개, 내부 보조 기능 44개, 보류 25개로 분류했다. IOS-COVERAGE.tsv의 strategy와 reason 열에 권장 방식과 근거를 기록했다.
- P5 입력 · IconButton에 기존 Button의 링크·로딩·비활성 정책과 정사각형 모양을 적용했다. CheckboxInput에 선택·미선택·부분 선택과 읽기 전용 상태를 추가했다.
- P5 모달 · AlertDialog는 확인 동작과 취소 요청을 분리했다. BottomSheet는 세 높이, 본문 스크롤, 용도별 닫기 정책을 제공한다.
- P5 테스트 · 이전 macOS 테스트 276개 통과. 탭 영역·부분 선택·입력 차단·모달 콜백 검증 6개와 밝은·어두운 캡처 4쌍을 추가했다.
- P5 카탈로그 · 새 항목 4개와 표시 상태 24개를 추가했다. 필터 편집 값은 적용 시에만 확정한다. macOS 282개 통과.
- P5 동작 확인 · iPhone 17e 한국어·영어 각 286개와 템플릿 2개 통과. 언어별 72장 생성. iPhone 17 Pro에서 아이콘 로딩 중 탭 차단, 부분 선택 변경, 삭제·취소 분리, 필터 적용·취소 및 필수 시트 닫기 제한을 확인했다.
- P5 배포 점검 · 별도 임시 앱에서 로컬 Astryx 제품만 연결해 네 공개 뷰와 리소스 번들 빌드를 확인했다. 카탈로그의 기기용 무서명 Release 빌드도 성공했다.
- P5 사용법 · [SwiftUI 예제와 이전 안내](packages/native/apple/README.md)에 소유자 상태 관리, 명시적 닫기, 시스템 스택 구분을 기록했다. [MIT 고지](LICENSE)를 유지하며 native 0.1.0은 실험용 패키지 버전이다. Swift 정식 배포 태그 및 배포 경로는 미정이다.
- P5 실행 확인 · 별도 앱이 iPhone 17e에서 로컬 패키지의 아이콘·체크박스·버튼을 그리는 것을 확인했다. 한국어 다크 모드에서 최대 글자 크기 오류 문구와 아이콘도 확인했다. 카탈로그 23개 순회와 초기화 통과.
- P5 1차 완료 · 카탈로그 UI 테스트 11개 모두 통과. 상세 화면 캡처 23장과 항목 식별자 23개를 대조했다. 기존 JSON 직접 렌더링은 18개다. 우선 4개는 SwiftUI에서 사용하며 생성 계약과 직접 노드 분기는 없다.
- P5 1차 종료 시점 · 156개 중 직접 구현 34개, 시스템 조합 53개, 내부 보조 기능 44개, 보류 25개다. 권장 다음 작업은 CheckboxList와 CheckboxListItem으로 단일 체크박스의 부분 선택을 그룹에 적용하고 EmptyState와 Skeleton으로 목록 표시 상태를 보완하는 것이다.
- 제약 · iOS 알림은 시스템 액션과 로딩 문구를 사용한다. 시트는 네이티브 높이 단계와 닫기 정책을 사용한다. 웹과의 픽셀 비교, 실기기 VoiceOver 낭독 및 서명 배포는 수행하지 않았다.
- P5 2차 시작 · CheckboxList, CheckboxListItem, EmptyState, Skeleton의 코어 명세를 확인했다. SwiftUI 공개 API로 구현하고 생성 계약과 JSON 지원 여부는 분리한다.
- P5 2차 구현 · 그룹과 단독 체크박스 행, 보조 동작이 있는 빈 상태, 지연 및 동작 줄이기를 지원하는 로딩 도형을 추가했다.
- P5 2차 검증 · 기존 macOS 테스트 282개 통과. 그룹 선택·부분 선택·잠금, 빈 슬롯·큰 글자, 모션 지연·반경 검증과 화면 캡처를 추가했다.
- P5 2차 카탈로그 · 27개로 확장했다. 전체 선택·개별 선택, 별도 보조 버튼, 검색 결과 없음과 첫 사용, 로딩 윤곽의 23개 표시 상태를 추가했다. macOS 288개 통과.
- P5 2차 동작 검증 · 한국어·영어 패키지 테스트 각각 292개, 언어별 화면 캡처 80장, 템플릿 2개 통과. 전체 선택과 부분 선택, 잠금, 오류 해소, 보조 버튼 분리, 빈 화면의 두 동작, 모션 축소 UI 테스트 2개를 통과했다.
- P5 2차 문서 · [SwiftUI 패키지](packages/native/apple/README.md)에 목록의 값 관리와 보조 동작, 로딩 영역의 접근성 처리와 크기 제약을 설명했다. Swift 테마에 모션 시간 토큰이 없어 코어 기본값인 편도 550ms를 사용한다. 비동기 저장과 검색 결과 변경 안내는 호출 화면에서 관리한다.
- P5 2차 화면 검토 · 최대 글자 크기 다크 모드에서 한국어 제목·설명과 세로 배치된 두 버튼을 확인했다. 기기용 무서명 Release 빌드 성공.
- P5 2차 독립 앱 · iPhone 17e에서 네 공개 뷰를 함께 렌더링했다. Skeleton 가운데 같은 지점의 빨강 채널을 각 5회 측정했다. 기본 모드는 0.873~0.950으로 변했고 reducedMotion()에서는 0.959로 일정했다. 카탈로그 27개 전체 순회 및 초기화도 통과했다.
- P5 2차 완료 · iPhone 17 Pro 카탈로그 UI 테스트 13개 통과. 전체 179개 항목 중 카탈로그 27개와 상세 캡처를 대조했다. JSON 직접 렌더링은 18개다. 신규 4개는 SwiftUI 전용이며 실기기 VoiceOver와 웹 화면 비교는 남아 있다.
- 남은 범위 · 152개 중 직접 구현 30개, 시스템 조합 53개, 내부 보조 기능 44개, 보류 25개다. 다음 후보는 RadioList, RadioListItem, SegmentedControl, SegmentedControlItem이다.
- P5 3차 시작 · 기준 커밋 9f8959a35와 코어 명세를 확인했다. 단일 선택 그룹과 항목 4개를 SwiftUI로 구현한다. Apple 생성 계약은 없다.
- 작업 전환 · 요청에 따라 P5 3차는 명세 확인 단계에서 보류했다. RadioList·RadioListItem·SegmentedControl·SegmentedControlItem은 미구현이다. 27개 카탈로그와 테스트를 먼저 저장하고 저장소 루트에서 SwiftPM을 지원한다.
- SwiftPM · 27개 카탈로그 작업본을 c1e9c05cd로 main에 푸시했다. 별도 배포 저장소와 동기화할 필요 없이 현재 URL에서 패키지를 추가할 수 있도록 [루트 매니페스트](Package.swift)를 선택했다. 첫 다운로드에는 전체 저장소 이력이 포함된다.
- SwiftPM 검증 · 경로를 정규화한 뒤 두 매니페스트의 플랫폼·제품·타깃·리소스 설정이 동일함을 확인했다. 소스와 현지화 리소스는 기존 패키지와 공유한다.
- SwiftPM 루트 테스트 · macOS에서 swift test 288개 통과. 버전 태그를 추가하지 않고 main 브랜치와 리비전 지정 방식을 문서화했다.

# Astryx iOS · SwiftUI 디자인 시스템 계획

2026-12-16 · 조사 기준 main 9f8959a35 · 제안 단계

목표는 iOS 앱이 `import Astryx` 하나로 일관된 화면을 만들고, 테마와 언어를 바꿔도 입력·접근성 동작을 유지하는 것이다. 첫 사용 시나리오는 로그인과 설정 화면이다. 현재 상태와 재현 명령은 [진행 기록](IOS-STATUS.md), 항목별 소스와 순서는 [구현 목록](IOS-COVERAGE.tsv)에서 관리한다.

## 현재 코드에서 출발할 지점

| 확인한 근거 | 설계에 미치는 영향 |
| --- | --- |
| [Apple 패키지](packages/native/apple/Package.swift)는 Swift tools 6.0, iOS 17, macOS 14를 지정한다. 외부 Swift 패키지 의존성이 없다. | iOS 17을 잠정 하한으로 둔다. 앱은 우선 Xcode에서 packages/native/apple을 로컬 패키지로 추가하고 Astryx 제품을 선택한다. |
| [SwiftUI 모듈](packages/native/apple/Sources/Astryx)은 AstryxNative와 SwiftUI를 다시 내보낸다. | 앱 코드에서 충돌하는 이름은 Astryx.Button과 SwiftUI.Button처럼 구분한다. 기존 이름과 초기화 방식을 유지한다. |
| [계약 모듈](packages/native/apple/Sources/AstryxNative)은 생성된 Props, 노드, 이벤트와 로직 호스트를 포함한다. | 일반 SwiftUI 앱은 뷰를 직접 조합한다. 노드 기반 화면은 별도 경로로 검증한다. 앱에 JS 실행을 필수로 두지 않는다. |
| [테마](packages/native/apple/Sources/Astryx/Theme/Theme.swift)와 생성된 토큰이 있다. | 루트에 `.astryxTheme()`를 적용하고 하위 뷰는 환경의 astryx를 읽는다. 사용자 정의 색상과 크기를 개별 뷰에 흩어 놓지 않는다. |
| [로그인 템플릿](packages/native/apple/Templates)은 별도 패키지이며 배포 제품이 없다. | 데모 앱이 이 패키지를 import한다고 가정하지 않는다. 복사한 예제의 소유권과 원본 갱신 방법을 명시한다. |

### 구현 범위

CLI에 등록된 웹 이름 179개를 조사했다. 하위 요소와 환경 제공자도 포함돼 있어 이 숫자를 필요한 iOS 뷰 수로 해석하면 안 된다.

- **뷰와 생성 계약이 모두 있는 11개** — Avatar, AvatarStatusDot, Button, Card, Heading, Icon, Item, ListItem, Text, TextInput, Thumbnail. [노드 렌더러](packages/native/apple/Sources/Astryx/Wire/AstryxNodeView.swift)가 이 11개를 처리한다.
- **뷰가 있는 Banner**는 직접 작성한 API를 쓴다. 생성 계약과 노드 처리는 없다.
- **계약이 먼저 준비된 7개** — Badge, Divider, ProgressBar, Switch, Selector, HStack, VStack. 현재 노드 이름을 읽어도 지원하지 않는 항목으로 표시한다. 신규 뷰와 노드 경로를 따로 확인한다.
- **남은 160개**는 공개 동명 SwiftUI 컴포넌트와 동명 계약 파일이 없는 목록이다. Theme, 내부 TooltipPresenter, SelectorOption처럼 이미 역할의 일부가 구현된 항목부터 중복을 제거한다.
- 전용 Swift 명세가 있는 8개는 목록의 swiftSpec 열을 따른다. 공통 설계는 [Swift 라이브러리 명세](packages/native/specs/swift/library/README.md)와 각 컴포넌트의 Core 문서를 함께 읽는다.

### 테마와 리소스

Default, Butter, Chocolate, Gothic, Matcha, Neutral, Stone, Y2k 8종과 31개 언어 리소스가 들어 있다. 기본 테마의 밝은 모드와 어두운 모드를 기준으로 삼고 다른 테마 하나를 교차 검증한다. 색상·간격·반경·글꼴·그림자에는 기존 토큰을 먼저 사용한다. 한국어 줄바꿈, 큰 글씨, 명도 대비 증가, 모션 감소를 함께 검사한다.

[Apple README](packages/native/apple/README.md)는 테마별 로컬 토큰과 Theme.native 연결이 미완성이며 웹과 픽셀·행동 일치도를 측정하지 않았다고 밝힌다. 첫 카탈로그에서 누락된 토큰과 의도적인 플랫폼 차이를 구분해 기록한다. 예를 들어 스위치 조작은 시스템 Toggle의 접근성 동작을 기준으로 하고 간격과 상태 색상을 비교한다.

## 구현 순서와 완료 조건

| 단계 | 작업 | 다음 단계로 넘어가는 기준 |
| --- | --- | --- |
| P0 · 기준 안정화 | 한국어 테스트의 영어 고정 기대값을 분리한다. 영어와 한국어의 독립된 기대 문구를 유지하고 치환 순서도 검사한다. | 같은 시뮬레이터 빌드에서 en과 ko 모두 기존 264개 및 신규 테스트 통과. macOS와 템플릿도 재검증한다. |
| P1 · 카탈로그 | 별도 iOS 예제 앱을 제안한다. 구성은 검색 가능한 목록, 상태별 예제, 테마·글자 크기 선택, 로그인 화면이다. | 기존 공개 뷰 12개를 찾고 조작할 수 있다. 로그인 입력·오류·로딩, 다크 모드, 긴 한국어 문자열을 재현한다. |
| P2 · 표시 요소 | Badge의 label·variant로 첫 구현을 끝까지 검증한 뒤 Divider의 방향·라벨, ProgressBar의 값·최댓값·무한 진행·모션 감소를 구현한다. | 각 뷰의 직접 호출과 노드 렌더링이 같은 상태를 보여준다. 잘못된 입력과 경계값 정책이 명시되고 테스트가 있다. |
| P3 · 설정 화면 | Switch와 Selector를 SwiftUI 시스템 컨트롤로 조합한다. value와 onChange를 단일 상태 원천에 연결하고 설정 화면에 배치한다. | 터치·키보드·VoiceOver로 조작 가능하다. 비활성 상태에서 값이 바뀌지 않고 선택 변경은 한 번만 전달된다. |
| P4 · 레이아웃 | HStack과 VStack의 간격·정렬·자식 순서를 SwiftUI에 매핑한다. 공개 동명 타입을 추가하기 전에 이름 충돌을 검증한다. | 중첩 노드와 지원하지 않는 자식이 섞여도 형제와 이벤트가 유지된다. RTL과 큰 글자에서 잘림을 검토한다. |
| P5 · 확장과 배포 | 160개를 앱 수요별로 직접 구현, 시스템 조합, 내부 보조 기능, 보류로 분류한다. IconButton, CheckboxInput, AlertDialog, BottomSheet를 우선 비교한다. | 각 항목에 선택 이유가 있다. 빈 앱에서 패키지를 소비해 빌드하고 라이선스·버전·마이그레이션 문서를 점검한다. |

## 변경 규칙

1. [Core](packages/core/src) 문서, Swift 명세, 생성 계약을 순서대로 비교한다. 플랫폼 차이는 상태, 원인, 허용 범위와 함께 남긴다.
2. 생성된 AstryxNative/Generated, Astryx/Theme/Generated, Astryx/Resources를 직접 편집하지 않는다. 계약은 `pnpm -F @astryxdesign/native generate:apple`, 테마·문구는 `pnpm -F @astryxdesign/native generate:swift-ios`로 재생성한다. 관련 워크스페이스 의존성을 먼저 준비하고 결과 차이를 검토한다.
3. 각 변경에 기본·비활성·오류·로딩 중 해당 상태, VoiceOver 이름과 값, 한글·영문, 밝은·어두운 모드 검증을 붙인다. 스크린샷이 비어 있지 않다는 검사와 디자인 일치 판정은 별도로 관리한다.
4. 배포 전까지 저장소 루트 구조는 유지한다. 원격 SwiftPM 의존성을 제공할 때는 루트 매니페스트와 별도 배포 저장소를 비교한다. 새 앱에서 리소스와 두 모듈을 포함해 설치되는지 검증한다. MIT 고지를 유지한다.

## 확정이 필요한 제품 선택

| 항목 | 우선 제안 | 재검토 시점 |
| --- | --- | --- |
| 지원 버전 | 기존 iOS 17 이상 | iOS 16 호스트를 지원해야 할 때 API 차이 조사 |
| 시각 기준 | Default 테마와 iOS 기본 상호작용 | 카탈로그에서 브랜드 시안을 비교한 뒤 |
| 배포 | 루트 Package.swift로 원격 연동, 카탈로그는 기존 로컬 패키지 사용 | main 또는 커밋으로 고정하고 버전 태그는 별도 결정 |
| 웹 대응 범위 | 사용 화면 중심으로 순차 확장 | P1에서 실제 소비 앱과 필수 컴포넌트 목록 확인 |

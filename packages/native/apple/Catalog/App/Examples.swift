import SwiftUI
import Astryx

struct Miniature: View {
  let sample: Sample
  @ViewBuilder var body: some View {
    switch sample {
    case .choices:
      CheckboxList(label: "알림", items: [.init(label: "이메일", value: "mail"),
        .init(label: "문자", value: "sms")], value: ["mail"], isLabelHidden: true,
        density: .compact) { _ in }.padding(.horizontal, 10)
    case .choiceRow:
      CheckboxListItem(label: "전체 선택", isChecked: .indeterminate) { _ in }.padding(.horizontal, 8)
    case .empty:
      EmptyState(title: "검색 결과 없음", icon: "search", isCompact: true)
    case .skeleton:
      LoadingRow(index: 0, reduced: true).padding(12).background(.background, in: RoundedRectangle(cornerRadius: 14))
        .padding(10)
    case .iconButton:
      SwiftUI.HStack(spacing: 6) {
        IconButton(label: "검색", icon: "search", variant: .primary) {}
        IconButton(label: "달력", icon: "calendar") {}
      }
    case .checkbox:
      CheckboxInput(label: "전체 선택", value: true) { _ in }
    case .alert, .sheet:
      SwiftUI.VStack(spacing: 7) {
        if sample == .sheet { Capsule().fill(.secondary).frame(width: 28, height: 4) }
        SwiftUI.Text(sample == .alert ? "삭제할까요?" : "필터").font(.caption.bold())
        if sample == .alert {
          SwiftUI.HStack(spacing: 14) {
            SwiftUI.Text("취소")
            SwiftUI.Text("삭제").foregroundStyle(.red)
          }.font(.caption)
        } else {
          Badge(variant: .purple, label: "즐겨찾기")
        }
      }.padding(12).frame(width: sample == .alert ? 112 : 134)
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
        .frame(maxHeight: .infinity, alignment: sample == .alert ? .center : .bottom)
    case .row:
      Astryx.HStack(gap: .v1, hAlign: .center, vAlign: .center) {
        StackBlocks(row: true, mini: true)
      }
    case .column:
      Astryx.VStack(gap: .v1, hAlign: .center, vAlign: .center) {
        StackBlocks(row: false, mini: true)
      }
    case .toggle: Switch(label: "알림", value: true, onChange: { _ in }).padding(.horizontal, 16)
    case .selector:
      Astryx.Selector(label: "팀", options: [.init(value: "디자인")], value: "디자인",
                      onChange: { _ in }, isLabelHidden: true).padding(.horizontal, 12)
    case .badge:
      SwiftUI.HStack { Badge(variant: .success, label: "완료"); Badge(variant: .purple, label: "디자인") }
    case .divider: Astryx.Divider(label: "또는", variant: .strong).padding(.horizontal, 14)
    case .progress:
      ProgressBar(label: "업로드", value: 64, hasValueLabel: true).padding(.horizontal, 14)
    case .button: Astryx.Button(label: "계속하기", variant: .primary, onClick: {})
    case .textInput:
      TextInput(label: "이름", value: "이서윤", isLabelHidden: true, isReadOnly: true)
        .padding(.horizontal, 14)
    case .avatar: Avatar("Alex Kim", size: .lg, status: { AvatarStatusDot(variant: .success, label: "온라인") })
    case .status:
      SwiftUI.HStack(spacing: 16) {
        ForEach(AvatarStatusDotVariant.allCases, id: \.self) { AvatarStatusDot(variant: $0).scaleEffect(1.4) }
      }
    case .banner: Banner(status: .success, title: "저장 완료").padding(.horizontal, 10)
    case .text: Astryx.Text("가나다  Aa", size: .lg)
    case .heading: Heading("Aa", level: .v1)
    case .card: Card(padding: .v4) { Label("내 프로젝트", systemImage: "folder.fill") }
    case .icon: SwiftUI.HStack(spacing: 14) { Icon("calendar"); Icon("clock"); Icon("check") }
    case .item: Item("디자인", startContent: { Avatar("Jo Lee", size: .sm) }).padding(6)
    case .listItem: ListItem("알림", endContent: { Icon("chevronRight") }).padding(6)
    case .thumbnail: Thumbnail(label: "photo.jpg")
    }
  }
}

extension Sample {
  var options: [String] {
    switch self {
    case .choices: ["기본", "구분선", "좁게", "넓게", "읽기 전용", "비활성", "오류", "항목 잠금"]
    case .choiceRow: ["기본", "선택", "일부 선택", "비활성", "로딩", "보조 동작"]
    case .empty: ["검색 결과", "간결하게", "제목만", "첫 사용"]
    case .skeleton: ["프로필", "목록", "카드", "모서리", "동작 줄이기"]
    case .iconButton: ["기본", "강조", "투명", "위험", "작게", "크게", "로딩", "비활성"]
    case .checkbox: ["기본", "선택", "일부 선택", "읽기 전용", "비활성", "로딩", "오류", "라벨 숨김"]
    case .alert: ["삭제", "확인", "처리 중"]
    case .sheet: ["기본", "내용 맞춤", "전체 높이", "입력 양식", "필수 선택"]
    case .row, .column: ["시작", "가운데", "끝", "양끝", "둘레", "균등", "줄바꿈", "역순", "스크롤", "중첩 노드"]
    case .toggle: ["기본", "작게", "비활성", "로딩", "오류", "라벨 숨김"]
    case .selector: ["기본", "검색", "읽기 전용", "비활성", "로딩", "오류", "보조", "고스트"]
    case .badge: ["기본", "안내", "성공", "경고", "오류", "파랑", "하늘", "초록", "주황", "분홍", "보라", "빨강", "청록", "노랑"]
    case .divider: ["가로", "라벨", "세로", "세로 라벨", "전체 너비"]
    case .progress: ["기본", "성공", "경고", "오류", "중립", "무한 진행", "비활성"]
    case .button: ["기본", "보조", "위험", "로딩", "비활성"]
    case .textInput: ["기본", "오류", "읽기 전용", "비활성"]
    case .avatar: ["작게", "기본", "크게"]
    case .status: ["온라인", "자리 비움", "바쁨"]
    case .banner: ["안내", "완료", "경고", "오류"]
    case .card: ["기본", "차분하게", "파랑", "초록"]
    case .icon: ["달력", "시계", "완료", "오류"]
    case .text: ["기본", "강조", "보조", "취소선"]
    case .heading: ["제목 1", "제목 2", "제목 3"]
    case .item, .listItem: ["기본", "선택", "비활성"]
    case .thumbnail: ["기본", "로딩", "비활성"]
    }
  }
}

struct Playground: View {
  let sample: Sample
  @Environment(\.astryx) private var style
  @State private var channels = ["mail"]
  @State private var checkValue: CheckboxInput.Value = false
  @State private var presented = false
  @State private var favorites = false
  @State private var draft = false
  @State private var gap = 2
  @State private var cross = "center"
  @State private var rtl = false
  @State private var index = 0
  @State private var long = false
  @State private var input = ""
  @State private var notifications = false
  @State private var team: String?
  @AppStorage("showExamples") private var showExamples = true
  @State private var taps = 0
  @State private var removed = false
  @State private var amount = 64.0
  @State private var total = 100.0
  @State private var marks = true
  @State private var hidden = false
  @State private var showPercent = true
  @State private var reduce = false
  @State private var strong = false
  @Environment(\.accessibilityReduceMotion) private var systemReduce
  private var title: String { long ? "오늘 회의에서 함께 검토할 디자인 시스템 업데이트와 새로운 기능을 확인해 주세요." : "프로젝트 소식" }
  private var colors: ColorTokens { style.tokens.color }

  var body: some View {
    ScrollView {
      SwiftUI.VStack(alignment: .leading, spacing: 20) {
        SwiftUI.Text(sample.rawValue).font(.title.bold()).accessibilityIdentifier("detail." + sample.rawValue)
        SwiftUI.VStack(spacing: 16) {
          example
          if taps > 0 { SwiftUI.Text("동작 실행 \(taps)회").font(.footnote).accessibilityIdentifier("feedback") }
        }.padding(20).frame(maxWidth: .infinity, minHeight: 190)
          .background(colors.backgroundMuted, in: RoundedRectangle(cornerRadius: 22))
        SwiftUI.Text("표시 상태").font(.headline)
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 108), spacing: 10)], spacing: 10) {
          ForEach(sample.options.indices, id: \.self) { i in
            SwiftUI.Button {
              channels = i == 6 ? [] : ["mail"]
              checkValue = i == 2 ? .indeterminate : .init(i == 1 || i == 3)
              index = i
              removed = false
              taps = 0
            } label: {
              SwiftUI.Text(sample.options[i]).font(.subheadline.weight(.medium))
                .fixedSize(horizontal: false, vertical: true)
                .padding(8).frame(maxWidth: .infinity, minHeight: 46)
                .foregroundStyle(i == index ? colors.textAccent : colors.textPrimary)
                .background(i == index ? colors.accentMuted : colors.backgroundMuted, in: RoundedRectangle(cornerRadius: 14))
            }.buttonStyle(.plain).accessibilityIdentifier("state.\(i)")
              .accessibilityAddTraits(i == index ? .isSelected : [])
          }
        }
        if sample == .row || sample == .column {
          if index != 9 {
            LabeledContent("간격") {
              Picker("간격", selection: $gap) {
                ForEach([0, 1, 2, 4, 6], id: \.self) { value in
                  SwiftUI.Text("\(value)").tag(value)
                }
              }.accessibilityIdentifier("gap")
            }
            LabeledContent("교차축 정렬") {
              Picker("교차축 정렬", selection: $cross) {
                SwiftUI.Text("시작").tag("start")
                SwiftUI.Text("가운데").tag("center")
                SwiftUI.Text("끝").tag("end")
                SwiftUI.Text("늘이기").tag("stretch")
              }.accessibilityIdentifier("cross")
            }
          }
          Toggle("오른쪽에서 왼쪽으로", isOn: $rtl).accessibilityIdentifier("rtl")
        } else if sample == .progress {
          progressControls
        } else if sample == .divider {
          Toggle("강조 구분선", isOn: $strong).accessibilityIdentifier("strong")
        }
        if ![.skeleton,.row,.column,.icon,.status,.avatar].contains(sample) {
          Toggle("긴 한국어 문구", isOn: $long).accessibilityIdentifier("long")
        }
        SwiftUI.Button("초기화", systemImage: "arrow.counterclockwise") {
          channels = ["mail"]
          checkValue = false; presented = false; favorites = false; draft = false
          gap = 2; cross = "center"; rtl = false
          amount = 64; total = 100; marks = true; hidden = false
          showPercent = true; reduce = false; strong = false
          notifications = false; team = nil
          index = 0; long = false; taps = 0; input = ""; removed = false
        }.frame(minHeight: 44).accessibilityIdentifier("reset")
        if showExamples {
          SwiftUI.Divider()
          SwiftUI.VStack(alignment: .leading, spacing: 12) {
            SwiftUI.Text("SwiftUI 사용 예").font(.headline)
            SwiftUI.Text(verbatim: sample.snippet)
              .font(.system(.footnote, design: .monospaced))
              .textSelection(.enabled)
              .fixedSize(horizontal: false, vertical: true)
              .padding(16).frame(maxWidth: .infinity, alignment: .leading)
              .background(colors.backgroundMuted, in: RoundedRectangle(cornerRadius: 16))
          }
        }
      }.padding(20).frame(maxWidth: 640).frame(maxWidth: .infinity)
    }.scrollDismissesKeyboard(.interactively)
      .navigationTitle(sample.title).navigationBarTitleDisplayMode(.inline)
      .background(colors.backgroundBody.ignoresSafeArea())
  }

  @ViewBuilder private var example: some View {
    switch sample {
    case .choices: channelList
    case .choiceRow: channelRow
    case .empty: emptyExample
    case .skeleton: loadingExample
    case .iconButton: iconAction
    case .checkbox: choice
    case .alert: alertAction
    case .sheet: sheetAction
    case .row, .column:
      stackExample.environment(\.layoutDirection, rtl ? .rightToLeft : .leftToRight)
    case .toggle:
      Switch(label: long ? title : "업데이트 알림", value: notifications,
             onChange: { notifications = $0; taps += 1 }, isLoading: index == 3,
             isLabelHidden: index == 5, description: "새 버전이 나오면 알려줍니다.",
             isDisabled: index == 2, size: index == 1 ? .sm : .md,
             disabledMessage: "알림 권한이 필요합니다.",
             status: index == 4 ? .init(type: .error, message: "알림 설정을 확인하세요.") : nil,
             base: .init(id: "notify"))
    case .selector:
      Astryx.Selector(label: long ? title : "담당 팀",
        options: [.init(value: "design", label: "Design"), .init(value: "ios", label: "iOS"),
                  .init(value: "web", label: "Web"), .init(value: "ops", label: "운영팀", disabled: true)],
        value: team, onChange: { team = $0; taps += 1 }, hasClear: true, hasSearch: index == 1,
        searchPlaceholder: "팀 이름 검색", placeholder: "팀을 선택하세요",
        variant: index == 6 ? .secondary : index == 7 ? .ghost : .input,
        isDisabled: index == 3, isReadOnly: index == 2, disabledMessage: "변경 권한이 없습니다.",
        isRequired: index == 5,
        status: index == 5 ? .init(type: .error, message: "담당 팀을 확인하세요.") : nil,
        isLoading: index == 4, base: .init(id: "team"))
    case .badge:
      let variant = BadgeVariant.allCases[index]
      Badge(variant: variant, label: long ? title : index < 5 ? ["검토 중", "새 소식", "완료", "확인 필요", "실패"][index] : "디자인")
      SwiftUI.Text("." + variant.rawValue).font(.caption.monospaced()).foregroundStyle(colors.textSecondary)
    case .divider:
      let vertical = index == 2 || index == 3
      let label = long ? title : index == 1 || index == 3 ? "또는" : nil
      let rule = Astryx.Divider(orientation: vertical ? .vertical : .horizontal, label: label,
                                variant: strong ? .strong : .subtle, isFullBleed: index == 4)
      Card(padding: .v4) {
        if vertical {
          SwiftUI.HStack {
            Spacer()
            Astryx.Text("이전")
            rule.frame(maxWidth: 120, minHeight: 110)
            Astryx.Text("다음")
            Spacer()
          }.fixedSize(horizontal: false, vertical: true)
        } else {
          SwiftUI.VStack(spacing: 16) {
            Astryx.Text("이메일로 시작")
            rule
            Astryx.Text("계정으로 시작")
          }
        }
      }
    case .progress:
      ProgressBar(label: long ? title : "파일 업로드", value: amount, max: total,
                  isLabelHidden: hidden, hasValueLabel: showPercent,
                  variant: index < 5 ? ProgressBarVariant.allCases[index] : .accent,
                  isIndeterminate: index == 5,
                  marks: marks ? [.init(value: total / 2, label: "절반"), .init(value: total * 0.8, label: "목표 80%")] : nil,
                  isDisabled: index == 6)
        .reducedMotion(reduce)
        .padding(16).background(colors.backgroundCard, in: RoundedRectangle(cornerRadius: 16))
    case .button:
      Astryx.Button(label: long ? title : "저장하기", variant: index == 1 ? .secondary : index == 2 ? .destructive : .primary,
                    isLoading: index == 3, isDisabled: index == 4, onClick: { taps += 1 })
    case .textInput:
      TextInput(label: long ? title : "이름", value: input, onChange: { input = $0 },
                isDisabled: index == 3, isReadOnly: index == 2, placeholder: "이름을 입력하세요",
                status: index == 1 ? TextInputStatus(type: .error, message: "이름을 확인해 주세요.") : nil, hasClear: true)
    case .avatar:
      Avatar("Alex Kim", size: [AvatarSize.sm, .md, .xl][index], onClick: { taps += 1 })
    case .status:
      SwiftUI.HStack {
        Avatar("민지", size: .lg, status: {
          AvatarStatusDot(variant: [AvatarStatusDotVariant.success, .neutral, .error][index], label: sample.options[index])
        })
        Astryx.Text(sample.options[index])
      }
    case .banner:
      Banner(status: [AstryxBannerStatus.info,.success,.warning,.error][index],
             title: ["새 버전이 있어요", "저장했어요", "저장 공간이 부족해요", "연결이 끊어졌어요"][index],
             description: long ? title : nil)
    case .heading: Heading(title, level: [HeadingLevel.v1,.v2,.v3][index])
    case .text:
      Astryx.Text(title, color: index == 2 ? .secondary : nil, weight: index == 1 ? .bold : nil, hasStrikethrough: index == 3)
    case .card:
      Card(padding: .v4, variant: [CardVariant.default,.muted,.blue,.green][index]) {
        SwiftUI.VStack(alignment: .leading, spacing: 8) {
          Heading("디자인 리뷰", level: .v3)
          Astryx.Text(title)
        }
      }
    case .icon:
      Icon([IconName(rawValue: "calendar"), "clock", "success", "error"][index], size: .lg, label: sample.options[index])
    case .item:
      Item(title, description: "디자인 팀", isSelected: index == 1, isDisabled: index == 2,
           startContent: { Avatar("Alex Kim") }, onClick: { rowTapped() })
    case .listItem:
      ListItem(title, description: "업데이트 알림", isDisabled: index == 2, isSelected: index == 1,
               endContent: { Icon("chevronRight") }, onClick: { rowTapped() })
    case .thumbnail:
      if removed {
        SwiftUI.Button("첨부 복원") { removed = false }
      } else {
        Thumbnail(label: long ? title + ".pdf" : "report.pdf", isLoading: index == 1, isDisabled: index == 2,
                  showRemoveOn: .always, onClick: { taps += 1 }, onRemove: { removed = true })
      }
    }
  }

  @ViewBuilder private var progressControls: some View {
    if index == 5 {
      Toggle("모션 감소", isOn: systemReduce ? .constant(true) : $reduce).disabled(systemReduce).accessibilityIdentifier("reduce")
    } else {
      SwiftUI.VStack(alignment: .leading) {
        SwiftUI.Text("진행량 \(Int(amount)) / \(Int(total))").monospacedDigit()
        Slider(value: $amount, in: 0...total, step: 1)
          .accessibilityLabel("진행량").accessibilityIdentifier("amount")
      }
      Picker("최댓값", selection: $total) {
        ForEach([50.0, 100.0, 200.0], id: \.self) { SwiftUI.Text("최대 \(Int($0))").tag($0) }
      }.pickerStyle(.segmented).onChange(of: total) { _, value in amount = min(amount, value) }
      Toggle("목표선 표시", isOn: $marks)
      Toggle("백분율 표시", isOn: $showPercent)
    }
    Toggle("제목 숨기기", isOn: $hidden)
  }

  private func rowTapped() {
    index = index == 1 ? 0 : 1
    taps += 1
  }
}

// Minimal standalone examples, independent of any data entered in the playground.
extension Sample {
  var snippet: String {
    let call = switch self {
    case .choices: #"CheckboxList(label: "알림", items: [.init(label: "이메일", value: "mail")], value: channels) { channels = $0 }"#
    case .choiceRow: #"CheckboxListItem(label: "전체 선택", isChecked: .init(all)) { all = $0 }"#
    case .empty: #"EmptyState(title: "검색 결과 없음", icon: "search") { Astryx.Button(label: "전체 보기") { query = "" } }"#
    case .skeleton: #"Skeleton(width: 44, height: 44, radius: .rounded, index: 0)"#
    case .iconButton: #"IconButton(label: "검색", icon: "search", variant: .primary) { search() }"#
    case .checkbox: #"CheckboxInput(label: "전체 선택", value: .init(all)) { all = $0 }"#
    case .alert: #"AlertDialog(isOpen: open, onOpenChange: { open = $0 }, title: "삭제할까요?", description: "복원할 수 없습니다.", actionLabel: "삭제") { open = false }"#
    case .sheet: #"BottomSheet(isOpen: open, onOpenChange: { open = $0 }, label: "필터") { Astryx.Text("즐겨찾기") }"#
    case .row: #"Astryx.HStack(gap: .v2, vAlign: .center) { Icon("clock"); Astryx.Text("회의") }"#
    case .column: #"Astryx.VStack(gap: .v3, hAlign: .start) { Heading("회의", level: .v3); Astryx.Text("오후 2시") }"#
    case .toggle: #"Switch(label: "알림", value: enabled, onChange: { enabled = $0 })"#
    case .selector: #"Astryx.Selector(label: "팀", options: [.init(value: "iOS")], value: team, onChange: { team = $0 })"#
    case .badge: #"Badge(variant: .success, label: "완료")"#
    case .divider: #"Astryx.Divider(label: "또는", variant: .strong)"#
    case .progress: #"ProgressBar(label: "파일 업로드", value: 64, max: 100, hasValueLabel: true)"#
    case .avatar: #"Avatar("Alex Kim", size: .lg)"#
    case .status: #"AvatarStatusDot(variant: .success, label: "온라인")"#
    case .banner: #"Banner(status: .success, title: "저장했어요")"#
    case .button: #"Astryx.Button(label: "저장하기", variant: .primary) { print("저장") }"#
    case .card: #"Card(padding: .v4) { Heading("디자인 리뷰", level: .v3) }"#
    case .heading: #"Heading("프로젝트 소식", level: .v2)"#
    case .icon: #"Icon("calendar", size: .lg, label: "달력")"#
    case .item: #"Item("프로젝트 소식", description: "디자인 팀")"#
    case .listItem: #"ListItem("알림", endContent: { Icon("chevronRight") })"#
    case .text: #"Astryx.Text("프로젝트 소식", weight: .bold)"#
    case .textInput: #"TextInput(label: "이름", value: "", placeholder: "이름")"#
    case .thumbnail: #"Thumbnail(label: "report.pdf", onRemove: { print("제거") })"#
    }
    return call
  }
}


private struct StackBlocks: View {
  let row: Bool
  var mini = false
  var count = 3
  var stretch = false

  var body: some View {
    ForEach(0..<count, id: \.self) { i in
      let scale: CGFloat = mini ? 0.5 : 1
      let length = scale * (row ? 54 : 40)
      let breadth = scale * CGFloat([84, 128, 64][i % 3])
      let extent: CGFloat? = stretch ? nil : breadth
      RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
        .fill([Color.indigo, Color.teal, Color.purple][i % 3].gradient)
        .frame(width: row ? length : extent, height: row ? extent : length)
        .overlay {
          if !mini {
            SwiftUI.Text("\(i + 1)").font(.system(size: 18, weight: .bold, design: .rounded))
              .foregroundStyle(.white).shadow(radius: 2)
          }
        }
    }
  }
}

private extension Playground {
  @ViewBuilder var stackExample: some View {
    let main = ["start", "center", "end", "between", "around", "evenly"][index < 6 ? index : 0]
    let wrap = index == 6 ? "wrap" : index == 7 ? "wrap-reverse" : "nowrap"
    let count = index == 8 ? 12 : index >= 6 ? 6 : 3
    if index == 9 {
      if let node = Self.stackNode {
        AstryxNodeView(node) { action in
          guard action.key == "save", action.event == "onClick" else { return }
          Task { @MainActor in taps += 1 }
        }
      }
    } else if sample == .row {
      Astryx.HStack(gap: .init(rawValue: Double(gap)), isScrollable: index == 8,
                    hAlign: .init(rawValue: main), vAlign: .init(rawValue: cross),
                    wrap: .init(rawValue: wrap)) {
        StackBlocks(row: true, count: count, stretch: cross == "stretch")
      }.frame(height: index == 6 || index == 7 ? nil : 144)
    } else {
      Astryx.VStack(gap: .init(rawValue: Double(gap)), isScrollable: index >= 6,
                    hAlign: .init(rawValue: cross), vAlign: .init(rawValue: main),
                    wrap: .init(rawValue: wrap)) {
        StackBlocks(row: false, count: count, stretch: cross == "stretch")
      }.frame(height: 200)
    }
  }

  static var stackNode: AstryxNode? {
    let json = #"""
    {"component":"VStack","key":"panel","props":{"gap":3,"children":[
      {"component":"Badge","key":"tag","props":{"label":"JSON","variant":"purple"}},
      {"component":"HStack","key":"actions","props":{"gap":3,"vAlign":"center","wrap":"wrap","children":[
        {"component":"Chart","key":"unknown","props":{}},
        {"component":"Button","key":"save","events":["onClick"],"props":{"label":"저장","variant":"primary"}}
      ]}}
    ]}}
    """#
    return try? JSONDecoder().decode(AstryxNode.self, from: Data(json.utf8))
  }
}

private extension Playground {
  var iconAction: some View {
    let variant: ButtonVariant = index == 1 ? .primary : index == 2 ? .ghost : index == 3 ? .destructive : .secondary
    let name = long ? title : index == 3 ? "닫기" : "검색"
    return IconButton(label: name, icon: index == 3 ? "close" : "search", variant: variant,
                      size: index == 4 ? .sm : index == 5 ? .lg : .md,
                      isLoading: index == 6, isDisabled: index == 7, tooltip: name) { taps += 1 }
  }

  var choice: some View {
    CheckboxInput(label: long ? title : "전체 선택", value: checkValue, isLabelHidden: index == 7,
                  description: "목록에 있는 모든 항목을 선택합니다.", isLoading: index == 5,
                  isDisabled: index == 4, disabledMessage: "먼저 목록을 추가하세요.",
                  isReadOnly: index == 3, isRequired: index == 6,
                  status: index == 6 && checkValue != .checked ? .init(type: .error, message: "선택이 필요합니다.") : nil,
                  base: .init(id: "check")) {
      checkValue = .init($0)
      taps += 1
    }
  }

  var alertAction: some View {
    Astryx.Button(label: "대화상자 열기", variant: index == 1 ? .primary : .destructive) {
      presented = true
    }.background {
      AlertDialog(isOpen: presented, onOpenChange: { presented = $0 },
                  title: index == 1 ? "변경 사항을 적용할까요?" : "초안을 삭제할까요?",
                  description: long ? title : index == 1 ? "목록에 바로 반영됩니다." : "삭제한 초안은 복원할 수 없습니다.",
                  actionLabel: index == 1 ? "적용" : "삭제", cancelLabel: "취소",
                  actionVariant: index == 1 ? .primary : .destructive, isActionLoading: index == 2) {
        presented = false
        taps += 1
      }
    }
  }

  var sheetAction: some View {
    SwiftUI.VStack(spacing: 12) {
      Badge(variant: favorites ? .purple : .neutral, label: favorites ? "즐겨찾기만" : "모든 항목")
      Astryx.Button(label: "필터 열기", variant: .primary) {
        draft = favorites
        presented = true
      }
    }.background {
      BottomSheet(isOpen: presented, onOpenChange: { presented = $0 }, label: "목록 필터",
                  purpose: index == 4 ? .required : index == 3 ? .form : .info,
                  height: index == 1 ? .hug : index == 2 ? .tall : .capped) {
        CheckboxInput(label: long ? title : "즐겨찾기만 보기", value: .init(draft),
                      base: .init(id: "favorite")) { draft = $0 }
        Astryx.Button(label: "필터 적용", variant: .primary, width: .fill) {
          favorites = draft
          presented = false
          taps += 1
        }
      }
    }
  }
}

private struct LoadingRow: View {
  let index: Int
  let reduced: Bool

  var body: some View {
    SwiftUI.HStack(spacing: 12) {
      Skeleton(width: 40, height: 40, radius: .rounded, index: index).reducedMotion(reduced)
      SwiftUI.VStack(alignment: .leading, spacing: 8) {
        Skeleton(height: 12, radius: .v2, index: index + 1).reducedMotion(reduced)
        Skeleton(height: 10, radius: .v2, index: index + 2).reducedMotion(reduced).padding(.trailing, 28)
      }
    }
  }
}

private extension Playground {
  var channelList: some View {
    let keys = ["mail", "sms", "push"]
    let all: CheckboxInput.Value = channels.isEmpty ? .unchecked : channels.count == keys.count ? .checked : .indeterminate
    return SwiftUI.VStack(alignment: .leading, spacing: 8) {
      CheckboxListItem(label: "전체 선택", isDisabled: index == 5 || index == 7, isChecked: all,
                       base: .init(id: "allChannels")) { selected in
        channels = selected ? keys : []
        taps += 1
      }.endContent {
        SwiftUI.Text("\(channels.count) / 3").font(.subheadline.monospacedDigit())
          .foregroundStyle(colors.textSecondary).accessibilityIdentifier("channelCount")
      }.disabled(index == 4)
      CheckboxList(label: "알림 수신 방법", items: [
        .init(label: long ? title : "이메일", value: "mail", base: .init(id: "mail")),
        .init(label: "문자", value: "sms", isDisabled: index == 7, base: .init(id: "sms")),
        .init(label: "앱 알림", value: "push", isLoading: index == 7, base: .init(id: "push"))
      ], value: channels, isRequired: index == 6,
         density: index == 2 ? .compact : index == 3 ? .spacious : .balanced,
         hasDividers: index == 1, isDisabled: index == 5, disabledMessage: "알림 권한이 필요합니다.",
         isReadOnly: index == 4,
         status: index == 6 && channels.isEmpty ? .init(type: .error, message: "한 가지 이상 선택하세요.") : nil) {
        channels = $0
        taps += 1
      }
    }.padding(12).background(colors.backgroundCard, in: RoundedRectangle(cornerRadius: 16))
  }

  var channelRow: some View {
    CheckboxListItem(label: long ? title : "주간 요약", description: "매주 월요일에 발송",
                     isDisabled: index == 3, isLoading: index == 4, isChecked: checkValue,
                     base: .init(id: "weekly")) {
      checkValue = .init($0)
      taps += 1
    }.endContent {
      if index == 5 {
        IconButton(label: "일정 확인", icon: "calendar", variant: .ghost) { taps += 1 }
      } else {
        Badge(variant: .purple, label: "추천")
      }
    }.padding(8).background(colors.backgroundCard, in: RoundedRectangle(cornerRadius: 16))
  }

  @ViewBuilder var emptyExample: some View {
    if index == 2 {
      EmptyState(title: long ? title : "저장한 항목이 없어요")
    } else {
      EmptyState(title: index == 3 ? "첫 일정을 등록하세요" : "검색 결과가 없어요",
                 description: long ? title : index == 3 ? "일정을 등록하면 여기에 표시됩니다." : "검색어나 필터를 바꿔 보세요.",
                 icon: index == 3 ? "calendar" : "search", isCompact: index == 1) {
        Astryx.Button(label: index == 3 ? "일정 추가" : "다시 검색", variant: .primary) { taps += 1 }
        if index != 3 { Astryx.Button(label: "전체 보기") { taps += 1 } }
      }
    }
  }

  var loadingExample: some View {
    SwiftUI.VStack(alignment: .leading, spacing: 18) {
      if index == 2 { Skeleton(height: 118, radius: .v3) }
      if index == 3 {
        SwiftUI.HStack {
          ForEach([Skeleton.Radius.none, .v1, .v3, .rounded].indices, id: \.self) { i in
            Skeleton(height: 48, radius: [Skeleton.Radius.none, .v1, .v3, .rounded][i], index: i)
          }
        }
      } else {
        ForEach(0..<(index == 1 ? 3 : 1), id: \.self) { i in
          LoadingRow(index: i * 3, reduced: index == 4)
        }
      }
    }.padding(18).background(colors.backgroundCard, in: RoundedRectangle(cornerRadius: 16))
      .accessibilityElement(children: .ignore).accessibilityLabel("불러오는 중")
  }
}

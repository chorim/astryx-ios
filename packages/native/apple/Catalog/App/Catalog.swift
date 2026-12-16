import SwiftUI
import Astryx

enum Sample: String, CaseIterable, Identifiable {
  case choices = "CheckboxList", choiceRow = "CheckboxListItem"
  case empty = "EmptyState", skeleton = "Skeleton"
  case iconButton = "IconButton", checkbox = "CheckboxInput"
  case alert = "AlertDialog", sheet = "BottomSheet"
  case row = "HStack", column = "VStack"
  case toggle = "Switch", selector = "Selector"
  case badge = "Badge", divider = "Divider", progress = "ProgressBar"
  case button = "Button", textInput = "TextInput", avatar = "Avatar", banner = "Banner"
  case heading = "Heading", text = "Text", card = "Card", icon = "Icon"
  case item = "Item", listItem = "ListItem", status = "AvatarStatusDot", thumbnail = "Thumbnail"

  var id: String { rawValue }
  var title: String {
    switch self {
    case .choices: "체크박스 목록"
    case .choiceRow: "체크박스 항목"
    case .empty: "빈 상태"
    case .skeleton: "로딩 윤곽"
    case .iconButton: "아이콘 버튼"
    case .checkbox: "체크박스"
    case .alert: "확인 대화상자"
    case .sheet: "하단 시트"
    case .row: "가로 스택"
    case .column: "세로 스택"
    case .toggle: "스위치"
    case .selector: "선택 메뉴"
    case .badge: "배지"
    case .divider: "구분선"
    case .progress: "진행 막대"
    case .button: "버튼"
    case .textInput: "입력 필드"
    case .avatar: "프로필"
    case .banner: "알림 배너"
    case .heading: "제목"
    case .text: "본문"
    case .card: "카드"
    case .icon: "아이콘"
    case .item: "항목"
    case .listItem: "목록 항목"
    case .status: "접속 상태"
    case .thumbnail: "첨부 파일"
    }
  }
  var group: String {
    switch self {
    case .choices, .choiceRow, .iconButton, .checkbox, .button, .textInput, .selector, .toggle: "입력"
    case .text, .heading: "글자"
    case .avatar, .icon, .thumbnail: "미디어"
    case .alert, .sheet, .row, .column, .item, .listItem, .card, .divider: "구성"
    case .empty, .skeleton, .banner, .status, .progress, .badge: "상태"
    }
  }
}

enum Palette: String, CaseIterable {
  case standard = "Default", butter = "Butter", chocolate = "Chocolate", gothic = "Gothic"
  case matcha = "Matcha", neutral = "Neutral", stone = "Stone", y2k = "Y2k"
  var theme: Theme {
    switch self {
    case .standard: .default
    case .butter: .butter
    case .chocolate: .chocolate
    case .gothic: .gothic
    case .matcha: .matcha
    case .neutral: .neutral
    case .stone: .stone
    case .y2k: .y2k
    }
  }
}

enum Scale: String, CaseIterable {
  case system = "기기 설정", small = "작게", base = "기본", large = "크게", maximum = "접근성 최대"
  func size(_ system: DynamicTypeSize) -> DynamicTypeSize {
    switch self {
    case .system: system
    case .small: .small
    case .base: .large
    case .large: .xxxLarge
    case .maximum: .accessibility5
    }
  }
}

@main struct CatalogApp: App {
  var body: some Scene {
    WindowGroup { CatalogRoot().defaultAppStorage(store) }
  }

  private let store: UserDefaults = {
    #if DEBUG
    if ProcessInfo.processInfo.arguments.contains("-catalogUITests") {
      let suite = "is.byeon.AstryxCatalog.tests"
      if let defaults = UserDefaults(suiteName: suite) {
        defaults.removePersistentDomain(forName: suite)
        return defaults
      }
    }
    #endif
    return .standard
  }()
}

struct CatalogRoot: View {
  @Environment(\.dynamicTypeSize) private var systemSize
  @AppStorage("palette") var palette = Palette.standard
  @AppStorage("mode") var mode = 0
  @AppStorage("scale") var scale = Scale.system
  @State private var settings = false
  @State private var path: [Sample] = []
  @State private var login = false
  @AppStorage("showExamples") private var showExamples = true

  var body: some View {
    NavigationStack(path: $path) {
      Library(showLogin: $login, palette: palette, showSettings: { settings = true })
        .navigationDestination(for: Sample.self) { sample in
          Playground(sample: sample).toolbar { controls }
        }
        .navigationDestination(isPresented: $login) { LoginDemo().toolbar { controls } }
        .toolbar(.hidden, for: .navigationBar)
    }
    .astryxTheme(palette.theme)
    .dynamicTypeSize(scale.size(systemSize))
    .sheet(isPresented: $settings) {
      CatalogSettings(palette: $palette, mode: $mode, scale: $scale, showExamples: $showExamples)
        .astryxTheme(palette.theme)
        .preferredColorScheme(mode == 0 ? nil : mode == 2 ? .dark : .light)
    }
    .preferredColorScheme(mode == 0 ? nil : mode == 2 ? .dark : .light)
  }

  @ToolbarContentBuilder private var controls: some ToolbarContent {
    ToolbarItem(placement: .topBarTrailing) {
      SwiftUI.Button { settings = true } label: {
        SwiftUI.HStack(spacing: 6) {
          Image(systemName: "slider.horizontal.3")
          SwiftUI.Text(palette.rawValue).font(.subheadline.weight(.medium))
        }.dynamicTypeSize(...DynamicTypeSize.xLarge)
      }.accessibilityLabel("미리보기 설정, " + palette.rawValue).accessibilityIdentifier("settings")
    }
  }
}

struct Mark: View {
  var body: some View {
    GeometryReader { geo in
      let d = min(geo.size.width, geo.size.height)
      ZStack {
        ForEach(0..<8) { i in
          Capsule().frame(width: d * 0.19, height: d * 0.47)
            .offset(y: -d * 0.255).rotationEffect(.degrees(Double(i) * 45))
        }
      }.frame(width: d, height: d)
    }.aspectRatio(1, contentMode: .fit).accessibilityHidden(true)
  }
}

struct Library: View {
  @Binding var showLogin: Bool
  let palette: Palette
  let showSettings: () -> Void
  @Environment(\.astryx) private var style
  @Environment(\.dynamicTypeSize) private var size
  @State private var query = ""
  @State private var category = "전체"
  private var colors: ColorTokens { style.tokens.color }
  private var matches: [Sample] {
    let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return Sample.allCases.filter {
      (category == "전체" || category == $0.group) &&
      (keyword.isEmpty || "\($0.title) \($0.rawValue) \($0.group)".localizedCaseInsensitiveContains(keyword))
    }
  }

  var body: some View {
    ScrollView {
      SwiftUI.VStack(alignment: .leading, spacing: 18) {
        SwiftUI.HStack(spacing: 9) {
          Mark().frame(width: 29, height: 29).foregroundStyle(colors.accent)
          SwiftUI.Text("Astryx").font(.system(.title, design: .rounded, weight: .bold))
          Spacer()
          SwiftUI.Button(action: showSettings) {
            SwiftUI.HStack(spacing: 7) {
              Image(systemName: "slider.horizontal.3")
              SwiftUI.Text(palette.rawValue).font(.subheadline.weight(.semibold))
            }.padding(.horizontal, 14).padding(.vertical, 10)
              .background(colors.backgroundCard, in: Capsule()).frame(minHeight: 44)
          }.buttonStyle(.plain).accessibilityIdentifier("settings")
            .accessibilityLabel("미리보기 설정, " + palette.rawValue)
        }.dynamicTypeSize(...DynamicTypeSize.xLarge)
        SwiftUI.HStack {
          Image(systemName: "magnifyingglass").foregroundStyle(colors.textSecondary)
          TextField("이름으로 검색", text: $query).autocorrectionDisabled()
            .textInputAutocapitalization(.never).accessibilityIdentifier("search")
          if !query.isEmpty {
            SwiftUI.Button { query = "" } label: { Image(systemName: "xmark.circle.fill") }
              .accessibilityLabel("검색 지우기")
          }
        }.padding(.horizontal, 14).padding(.vertical, 12)
          .background(colors.backgroundMuted, in: RoundedRectangle(cornerRadius: 15))
        if query.isEmpty && category == "전체" {
          SwiftUI.Button { showLogin = true } label: {
            SwiftUI.HStack(spacing: 14) {
              Image(systemName: "lock.open.fill").font(.title2)
              SwiftUI.VStack(alignment: .leading, spacing: 4) {
                SwiftUI.Text("로그인 화면").font(.headline)
                SwiftUI.Text("입력 · 오류 · 로딩").font(.subheadline).opacity(0.8)
              }
              Spacer()
              Image(systemName: "arrow.up.forward").font(.title3)
            }.foregroundStyle(colors.textAccent).padding(18)
              .background(colors.accentMuted, in: RoundedRectangle(cornerRadius: 20))
          }.buttonStyle(.plain).accessibilityIdentifier("login")
        }
        ScrollView(.horizontal, showsIndicators: false) {
          SwiftUI.HStack(spacing: 8) {
            ForEach(["전체","입력","글자","미디어","구성","상태"], id: \.self) { group in
              SwiftUI.Button { category = group } label: {
                SwiftUI.Text(group).font(.subheadline.weight(.semibold))
                  .padding(.horizontal, 11).padding(.vertical, 9)
                  .foregroundStyle(category == group ? colors.backgroundBody : colors.textSecondary)
                  .background(category == group ? colors.textPrimary : colors.backgroundMuted, in: Capsule())
                  .frame(minHeight: 44)
              }.buttonStyle(.plain).accessibilityAddTraits(category == group ? .isSelected : [])
            }
          }
        }
        SwiftUI.HStack(alignment: .firstTextBaseline) {
          SwiftUI.Text("컴포넌트").font(.title3.bold())
          SwiftUI.Text(matches.count.formatted()).font(.headline).foregroundStyle(colors.textSecondary)
        }
        if matches.isEmpty {
          ContentUnavailableView {
            Label("검색 결과 없음", systemImage: "magnifyingglass")
          } actions: {
            SwiftUI.Button("전체 보기") { category = "전체"; query = "" }
          }
        }
        LazyVGrid(columns: [GridItem(.adaptive(minimum: size >= .xxLarge ? 290 : 145), spacing: 14)], spacing: 18) {
          ForEach(matches) { sample in
            NavigationLink(value: sample) {
              SwiftUI.VStack(alignment: .leading, spacing: 9) {
                Miniature(sample: sample)
                  .dynamicTypeSize(.medium).allowsHitTesting(false).accessibilityHidden(true)
                  .frame(maxWidth: .infinity).frame(height: 112)
                  .background(colors.backgroundMuted, in: RoundedRectangle(cornerRadius: 18))
                  .clipShape(RoundedRectangle(cornerRadius: 18))
                SwiftUI.Text(sample.title).font(.headline)
                SwiftUI.Text(sample.rawValue).font(.caption.monospaced()).foregroundStyle(colors.textSecondary)
                  .fixedSize(horizontal: false, vertical: true)
              }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityIdentifier("sample." + sample.rawValue)
          }
        }
      }.padding(.horizontal, 18).padding(.bottom, 28)
        .frame(maxWidth: 860).frame(maxWidth: .infinity)
    }
    .scrollDismissesKeyboard(.interactively)
    .foregroundStyle(colors.textPrimary)
    .background(colors.backgroundBody.ignoresSafeArea())
    .navigationBarTitleDisplayMode(.inline)
  }
}


private struct CatalogSettings: View {
  @Binding var palette: Palette
  @Binding var mode: Int
  @Binding var scale: Scale
  @Binding var showExamples: Bool
  @Environment(\.dismiss) private var dismiss
  @Environment(\.astryx) private var style
  @Environment(\.colorScheme) private var appearance
  private var colors: ColorTokens { style.tokens.color }

  var body: some View {
    NavigationStack {
      ScrollView {
        SwiftUI.VStack(alignment: .leading, spacing: 16) {
          SwiftUI.HStack(spacing: 12) {
            Mark().frame(width: 40, height: 40).foregroundStyle(colors.accent)
            SwiftUI.VStack(alignment: .leading, spacing: 3) {
              SwiftUI.Text(palette.rawValue).font(.title2.bold())
              SwiftUI.Text("가나다 Aa 123").font(.body).dynamicTypeSize(scale.size(.large))
                .foregroundStyle(colors.textSecondary)
            }
            Spacer(minLength: 0)
          }.padding(.top, 8)
          SwiftUI.Text("테마").font(.headline)
          LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), spacing: 10)], spacing: 10) {
            ForEach(Palette.allCases, id: \.self) { choice in
              themeButton(choice)
            }
          }
          Card(padding: .v4) {
            SwiftUI.VStack(alignment: .leading, spacing: 14) {
              Astryx.Selector(label: "화면 모드", options: [
                .init(value: "0", label: "자동"), .init(value: "1", label: "라이트"), .init(value: "2", label: "다크")
              ], value: String(mode), onChange: { mode = Int($0 ?? "") ?? 0 }, base: .init(id: "mode"))
              Astryx.Selector(label: "글자 크기", options: Scale.allCases.map { .init(value: $0.rawValue) },
                              value: scale.rawValue, onChange: { scale = Scale(rawValue: $0 ?? "") ?? .system },
                              base: .init(id: "size"))
              Astryx.Divider(isFullBleed: true)
              Switch(label: "SwiftUI 사용 예", value: showExamples, onChange: { showExamples = $0 },
                     description: "상세 화면에 코드 예제를 표시합니다.", base: .init(id: "snippets"))
            }
          }
          Astryx.Button(label: "기본값으로 재설정", variant: .ghost, width: .fill) {
            mode = 0; palette = .standard; scale = .system; showExamples = true
          }
        }.padding(18).frame(maxWidth: 620).frame(maxWidth: .infinity)
      }
      .background(colors.backgroundBody.ignoresSafeArea())
      .foregroundStyle(colors.textPrimary)
      .navigationTitle("카탈로그 설정").navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          SwiftUI.Button("완료") { dismiss() }.accessibilityIdentifier("done")
        }
      }
    }
  }

  private func themeButton(_ choice: Palette) -> some View {
    let c = (appearance == .dark ? choice.theme.dark : choice.theme.light).color
    let selected = choice == palette
    return SwiftUI.Button { palette = choice } label: {
      SwiftUI.HStack(spacing: 8) {
        SwiftUI.HStack(spacing: -5) {
          ForEach([c.accent, c.backgroundMuted, c.textPrimary].indices, id: \.self) { i in
            Circle().fill([c.accent, c.backgroundMuted, c.textPrimary][i]).frame(width: 15, height: 15)
              .overlay(Circle().stroke(colors.border))
          }
        }
        SwiftUI.Text(choice.rawValue).font(.subheadline.weight(.medium))
        Spacer(minLength: 0)
        if selected { Image(systemName: "checkmark").font(.caption.bold()) }
      }.padding(.horizontal, 10).frame(minHeight: 46)
        .background(selected ? colors.accentMuted : colors.backgroundCard, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected ? colors.accent : colors.border))
    }.buttonStyle(.plain)
      .accessibilityIdentifier("palette." + choice.rawValue)
      .accessibilityAddTraits(selected ? .isSelected : [])
  }
}

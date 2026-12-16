/// The visual heading style is independent of the accessibility outline.
public struct EmptyState<Actions: View>: View {
  @Environment(\.astryx) private var style
  @Environment(\.dynamicTypeSize) private var textSize
  private let title: String
  private let description: String?
  private let icon: IconName?
  private let headingLevel: HeadingAccessibilityLevel
  private let compact: Bool
  private let base: AstryxBaseProps
  private let actions: Actions

  public init(title: String, description: String? = nil, icon: IconName? = nil,
              headingLevel: HeadingAccessibilityLevel = .v3, isCompact: Bool = false,
              base: AstryxBaseProps = .init(), @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    self.title = title
    self.description = description
    self.icon = icon
    self.headingLevel = headingLevel
    self.compact = isCompact
    self.base = base
    self.actions = actions()
  }

  public var body: some View {
    let space = style.tokens.space
    SwiftUI.VStack(spacing: compact ? space.s2 : space.s4) {
      if let icon {
        Icon(icon, color: .secondary, size: compact ? .md : .lg).accessibilityHidden(true)
      }
      SwiftUI.VStack(spacing: space.s1) {
        Heading(title, level: compact ? .v5 : .v3, accessibilityLevel: headingLevel)
        if let description, !description.isEmpty {
          Text(description, type: compact ? .supporting : .body, color: .secondary)
        }
      }.multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
      if Actions.self == EmptyView.self {
        EmptyView()
      } else if compact || textSize.isAccessibilitySize {
        SwiftUI.VStack(spacing: space.s2) { actions }
      } else {
        ViewThatFits(in: .horizontal) {
          SwiftUI.HStack(spacing: space.s2) { actions }.fixedSize(horizontal: true, vertical: false)
          SwiftUI.VStack(spacing: space.s2) { actions }
        }
      }
    }
    .padding(compact ? space.s2 : space.s4)
    .frame(maxWidth: .infinity)
    .astryxBase(base)
  }
}

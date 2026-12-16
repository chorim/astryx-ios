/// A status or category, constrained to one line with its full accessible name.
public struct Badge: View {
  public let props: BadgeProps
  @Environment(\.astryx) private var style

  public init(_ props: BadgeProps) { self.props = props }

  public init(variant: BadgeVariant? = nil, label: String, base: AstryxBaseProps = .init()) {
    self.init(BadgeProps(variant: variant, label: label, base: base))
  }

  func colors(_ c: ColorTokens) -> (ground: Color, ink: Color) {
    switch props.variant ?? .neutral {
    case .neutral: (c.neutral, c.textPrimary)
    case .info: (c.info, c.onInfo)
    case .success: (c.success, c.onSuccess)
    case .warning: (c.warning, c.onWarning)
    case .error: (c.error, c.onError)
    case .blue: (c.backgroundBlue, c.textBlue)
    case .cyan: (c.backgroundCyan, c.textCyan)
    case .green: (c.backgroundGreen, c.textGreen)
    case .orange: (c.backgroundOrange, c.textOrange)
    case .pink: (c.backgroundPink, c.textPink)
    case .purple: (c.backgroundPurple, c.textPurple)
    case .red: (c.backgroundRed, c.textRed)
    case .teal: (c.backgroundTeal, c.textTeal)
    case .yellow: (c.backgroundYellow, c.textYellow)
    }
  }

  public var body: some View {
    let tokens = style.tokens
    let pair = colors(tokens.color)
    Text(props.label, type: .supporting, color: .inherit, weight: .medium, maxLines: 1)
      .foregroundStyle(pair.ink)
      .padding(.horizontal, tokens.space.s2)
      .frame(minHeight: tokens.space.s5)
      .background(pair.ground, in: Capsule())
      .accessibilityLabel(props.label)
      .astryxTooltip(props.label.isEmpty ? nil : props.label)
      .astryxBase(props.base)
  }
}

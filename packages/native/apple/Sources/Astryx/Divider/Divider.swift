extension EnvironmentValues {
  /// Padding supplied by the nearest Astryx container. No inset outside one.
  @Entry var astryxDividerInset: CGFloat = 0
}

/// A separator. A vertical divider needs a bounded height from its container.
public struct Divider: View {
  public let props: DividerProps
  @Environment(\.astryx) private var style
  @Environment(\.astryxDividerInset) private var inset

  public init(_ props: DividerProps) { self.props = props }

  public init(orientation: DividerOrientation? = nil, label: String? = nil,
              variant: DividerVariant? = nil, isFullBleed: Bool? = nil, base: AstryxBaseProps = .init()) {
    self.init(DividerProps(orientation: orientation, label: label, variant: variant,
                           isFullBleed: isFullBleed, base: base))
  }

  var vertical: Bool { props.orientation == .vertical }
  var caption: String? { props.label.flatMap { $0.isEmpty ? nil : $0 } }

  private var rule: some View {
    let c = style.tokens.color
    return Rectangle()
      .fill(props.variant == .strong ? c.borderEmphasized : c.border)
      .frame(width: vertical ? style.tokens.size.borderWidth : nil, height: vertical ? nil : style.tokens.size.borderWidth)
  }

  public var body: some View {
    let layout = vertical ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
    layout {
      rule
      if let caption {
        Text(caption, type: .supporting, color: .secondary, justify: .center)
          .padding(vertical ? .vertical : .horizontal, style.tokens.space.s3)
          .layoutPriority(1)
        rule
      }
    }
    .padding(vertical ? .vertical : .horizontal, props.isFullBleed == true ? -inset : 0)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(caption ?? "")
    .accessibilityHidden(caption == nil)
    .astryxBase(props.base)
  }
}

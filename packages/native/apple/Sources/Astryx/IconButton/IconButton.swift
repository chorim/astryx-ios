/// A compact action using Button's interaction, link and accessibility rules.
public struct IconButton: View {
  public let icon: IconName
  public let props: ButtonProps

  public init(label: String, icon: IconName, variant: ButtonVariant = .secondary,
              size: ButtonSize = .md, elevation: ButtonElevation? = nil,
              isLoading: Bool = false, isInterruptible: Bool = false,
              isDisabled: Bool = false, tooltip: String? = nil, href: String? = nil,
              base: AstryxBaseProps = .init(), onClick: (() -> Void)? = nil) {
    self.icon = icon
    self.props = ButtonProps(label: label, variant: variant, size: size, elevation: elevation,
      isLoading: isLoading, isInterruptible: isInterruptible, isDisabled: isDisabled,
      tooltip: tooltip, onClick: onClick, href: href, base: base)
  }

  public var body: some View {
    Button(props, glyph: icon)
  }
}

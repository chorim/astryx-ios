/// A controlled switch. The owner commits each proposed change.
public struct Switch: View {
  public let props: SwitchProps
  @Environment(\.astryx) private var style
  @Environment(\.isEnabled) private var enabled

  public init(_ props: SwitchProps) { self.props = props }

  public init(label: String, value: Bool, onChange: ((Bool) -> Void)? = nil,
              isLoading: Bool? = nil, isLabelHidden: Bool? = nil, description: String? = nil,
              isDisabled: Bool? = nil, size: SwitchSize? = nil, disabledMessage: String? = nil,
              isOptional: Bool? = nil, isRequired: Bool? = nil, status: SwitchStatus? = nil,
              labelTooltip: String? = nil, base: AstryxBaseProps = .init()) {
    self.init(SwitchProps(label: label, value: value, onChange: onChange, isLoading: isLoading,
      isLabelHidden: isLabelHidden, description: description, isDisabled: isDisabled, size: size,
      disabledMessage: disabledMessage, isOptional: isOptional, isRequired: isRequired,
      status: status, labelTooltip: labelTooltip, base: base))
  }

  var locked: Bool { props.isDisabled == true || props.isLoading == true || props.onChange == nil }

  func change(_ value: Bool) {
    guard !locked, value != props.value else { return }
    props.onChange?(value)
  }

  var field: ControlField {
    ControlField(label: props.label, required: props.isRequired, optional: props.isOptional,
      description: props.description, tooltip: props.labelTooltip,
      status: props.status.flatMap { TextInputStatusType(rawValue: $0.type.rawValue) },
      message: props.status?.message, disabledReason: props.isDisabled == true ? props.disabledMessage : nil,
      busy: props.isLoading == true, readOnly: false)
  }

  public var body: some View {
    let colors = style.tokens.color
    let active = enabled && !locked
    SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s1) {
      Toggle(isOn: Binding(get: { props.value }, set: { if active { change($0) } })) {
        if props.isLabelHidden != true { field.heading }
      }
      .toggleStyle(.switch)
      .controlSize(props.size == .sm ? .small : .regular)
      .tint(colors.accent)
      .frame(minHeight: 44)
      .accessibilityLabel(field.name)
      .accessibilityHint(field.hint)
      .disabled(!active)
      .astryxIdentifier(props.base.id)
      if props.isLoading == true {
        ProgressView().controlSize(.small).accessibilityHidden(true)
      }
      field.feedback(colors)
    }
    .astryxBase(props.base)
  }
}

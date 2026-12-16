/// A controlled checkbox. An indeterminate value proposes true on the next tap.
public struct CheckboxInput: View {
  public enum Value: Equatable, Sendable, ExpressibleByBooleanLiteral {
    case checked, unchecked, indeterminate

    public init(booleanLiteral value: Bool) { self = value ? .checked : .unchecked }
    public init(_ value: Bool) { self.init(booleanLiteral: value) }
  }

  @Environment(\.astryx) private var style
  @Environment(\.locale) private var locale
  @Environment(\.isEnabled) private var enabled
  public let value: Value
  private let field: ControlField
  private let disabled: Bool
  private let hidden: Bool
  private let size: SwitchSize
  private let base: AstryxBaseProps
  private let onChange: ((Bool) -> Void)?

  public init(label: String, value: Value, isLabelHidden: Bool = false,
              description: String? = nil, isLoading: Bool = false, isDisabled: Bool = false,
              disabledMessage: String? = nil, isReadOnly: Bool = false,
              isOptional: Bool = false, isRequired: Bool = false, size: SwitchSize = .md,
              status: TextInputStatus? = nil, base: AstryxBaseProps = .init(),
              onChange: ((Bool) -> Void)? = nil) {
    self.value = value
    self.hidden = isLabelHidden
    self.size = size
    self.disabled = isDisabled
    self.base = base
    self.onChange = onChange
    self.field = ControlField(label: label, required: isRequired, optional: isOptional,
      description: description, tooltip: nil, status: status?.type, message: status?.message,
      disabledReason: isDisabled ? disabledMessage : nil, busy: isLoading, readOnly: isReadOnly)
  }

  private var fillsRow = false

  func listRow() -> Self {
    var copy = self
    copy.fillsRow = true
    return copy
  }

  var locked: Bool { disabled || field.readOnly || field.busy || onChange == nil }

  func activate() {
    guard !locked else { return }
    onChange?(value != .checked)
  }

  private var spokenValue: String {
    let ko = locale.language.languageCode == "ko"
    switch value {
    case .indeterminate: return ko ? "일부 선택" : "Partially checked"
    case .checked: return ko ? "선택됨" : "Checked"
    case .unchecked: return ko ? "선택 안 됨" : "Unchecked"
    }
  }

  public var body: some View {
    let colors = style.tokens.color
    let side: CGFloat = size == .sm ? 18 : 22
    let shape = RoundedRectangle(cornerRadius: style.tokens.space.s1)
    SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s1) {
      SwiftUI.Button {
        if enabled { activate() }
      } label: {
        SwiftUI.HStack(spacing: style.tokens.space.s2) {
          ZStack {
            if field.busy {
              ProgressView().controlSize(.small)
            } else if value == .unchecked {
              shape.strokeBorder(field.tint(colors), lineWidth: 2)
            } else {
              shape.fill(colors.accent)
              Image(systemName: value == .checked ? "checkmark" : "minus")
                .font(.system(size: side * 0.65, weight: .bold))
                .foregroundStyle(colors.onAccent)
            }
          }.frame(width: side, height: side)
          if !hidden {
            SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s1) { field.heading }
          }
        }
        .frame(minWidth: 44, minHeight: 44)
        .frame(maxWidth: fillsRow ? .infinity : nil, alignment: .leading)
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .disabled(locked)
      .opacity(disabled || !enabled ? 0.5 : 1)
      .accessibilityLabel(field.name)
      .accessibilityValue(spokenValue)
      .accessibilityHint(field.hint)
      .accessibilityAddTraits(.isToggle)
      .astryxIdentifier(base.id)
      field.feedback(colors)
    }.astryxBase(base)
  }
}

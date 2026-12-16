/// A small, ordered group. Omit value to let each item own its callback.
public struct CheckboxList: View {
  public enum Density: Sendable { case compact, balanced, spacious }
  @Environment(\.astryx) private var style
  private let items: [CheckboxListItem]
  private let field: ControlField
  private let hidden: Bool
  private let dividers: Bool
  private let base: AstryxBaseProps
  let density: Density
  let disabled: Bool
  let readOnly: Bool
  let value: [String]?
  private let onChange: (([String]) -> Void)?

  public init(label: String, items: [CheckboxListItem], value: [String]? = nil,
              isLabelHidden: Bool = false, description: String? = nil,
              isOptional: Bool = false, isRequired: Bool = false,
              density: Density = .balanced, hasDividers: Bool = false,
              isDisabled: Bool = false, disabledMessage: String? = nil,
              isReadOnly: Bool = false, status: TextInputStatus? = nil,
              base: AstryxBaseProps = .init(), onChange: (([String]) -> Void)? = nil) {
    self.items = items
    self.value = value
    self.hidden = isLabelHidden
    self.density = density
    self.dividers = hasDividers
    self.disabled = isDisabled
    self.readOnly = isReadOnly
    self.base = base
    self.onChange = onChange
    self.field = ControlField(label: label, required: isRequired, optional: isOptional,
      description: description, tooltip: nil, status: status?.type, message: status?.message,
      disabledReason: isDisabled ? disabledMessage : nil, busy: false, readOnly: isReadOnly)
  }

  func selection(_ item: CheckboxListItem) -> CheckboxInput.Value {
    guard let value else { return item.isChecked }
    return .init(item.value.map(value.contains) ?? false)
  }

  func locked(_ item: CheckboxListItem) -> Bool {
    disabled || readOnly || item.isDisabled || item.isLoading ||
      (value == nil ? item.onCheck == nil : item.value == nil || onChange == nil)
  }

  func change(_ item: CheckboxListItem, to checked: Bool) {
    guard !locked(item), selection(item) != .init(checked) else { return }
    guard let value else { item.onCheck?(checked); return }
    guard let key = item.value else { return }
    onChange?(checked ? value + [key] : value.filter { $0 != key })
  }

  private var spacing: CGFloat {
    switch density {
    case .compact: 0
    case .balanced: style.tokens.space.s1
    case .spacious: style.tokens.space.s3
    }
  }

  public var body: some View {
    SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s2) {
      if !hidden { field.heading }
      SwiftUI.VStack(spacing: spacing) {
        ForEach(items.indices, id: \.self) { i in
          if dividers && i > 0 { Divider() }
          items[i].row(in: self)
        }
      }
      field.feedback(style.tokens.color)
    }
    .accessibilityElement(children: .contain)
    .accessibilityLabel(field.name)
    .accessibilityHint(field.hint)
    .astryxBase(base)
  }
}

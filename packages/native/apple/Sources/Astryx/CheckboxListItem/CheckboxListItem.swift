/// One checkbox row, with an optional independent trailing accessory.
public struct CheckboxListItem: View {
  private let label: String
  private let description: String?
  public let value: String?
  public let isChecked: CheckboxInput.Value
  let isDisabled: Bool
  let isLoading: Bool
  let onCheck: ((Bool) -> Void)?
  private let base: AstryxBaseProps
  private var accessory: AnyView?
  @Environment(\.astryx) private var style

  public init(label: String, value: String? = nil, description: String? = nil,
              isDisabled: Bool = false, isLoading: Bool = false,
              isChecked: CheckboxInput.Value = false, base: AstryxBaseProps = .init(),
              onCheck: ((Bool) -> Void)? = nil) {
    self.label = label
    self.value = value
    self.description = description
    self.isDisabled = isDisabled
    self.isLoading = isLoading
    self.isChecked = isChecked
    self.base = base
    self.onCheck = onCheck
  }

  public func endContent<V: View>(@ViewBuilder _ content: () -> V) -> Self {
    var copy = self
    copy.accessory = AnyView(content())
    return copy
  }

  private var group: CheckboxList?

  func row(in list: CheckboxList) -> Self {
    var copy = self
    copy.group = list
    return copy
  }

  public var body: some View {
    let state = group?.selection(self) ?? isChecked
    let disabled = isDisabled || group?.disabled == true
    let locked = group?.locked(self) ?? (disabled || isLoading || onCheck == nil)
    let space = style.tokens.space
    SwiftUI.HStack(spacing: space.s2) {
      CheckboxInput(label: label, value: state, description: description,
                    isLoading: isLoading, isDisabled: disabled,
                    isReadOnly: group?.readOnly == true,
                    size: group?.density == .compact ? .sm : .md, base: base,
                    onChange: locked ? nil : { next in
                      if let group { group.change(self, to: next) }
                      else { onCheck?(next) }
                    }).listRow()
      accessory
    }
    .padding(.horizontal, space.s2)
    .padding(.vertical, group?.density == .spacious ? space.s2 : 0)
    .background(state == .checked && !locked ? style.tokens.color.accentMuted : Color.clear,
                in: RoundedRectangle(cornerRadius: style.tokens.radius.element))
  }
}

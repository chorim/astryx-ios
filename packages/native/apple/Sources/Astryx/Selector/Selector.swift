import Foundation

/// Single selection with an optional searchable sheet. The caller owns the value.
public struct Selector: View {
  public let props: SelectorProps
  private let onClear: (() -> Void)?
  @Environment(\.astryx) private var style
  @Environment(\.isEnabled) private var enabled
  @Environment(\.locale) private var locale
  @State private var presented = false
  @State private var query = ""

  /// The generated callback accepts only strings. Use onClear for a distinct nil event.
  public init(_ props: SelectorProps, onClear: (() -> Void)? = nil) {
    self.props = props
    self.onClear = onClear
  }

  public init(label: String, options: [SelectorOption], value: String? = nil,
              onChange: ((String?) -> Void)? = nil, hasClear: Bool? = nil, hasSearch: Bool? = nil,
              searchPlaceholder: String? = nil, placeholder: String? = nil, size: SelectorSize? = nil,
              variant: SelectorVariant? = nil, isDisabled: Bool? = nil, isReadOnly: Bool? = nil,
              disabledMessage: String? = nil, isLabelHidden: Bool? = nil, description: String? = nil,
              labelTooltip: String? = nil, isOptional: Bool? = nil, isRequired: Bool? = nil,
              status: SelectorStatus? = nil, statusVariant: SelectorStatusVariant? = nil,
              indicatorPosition: SelectorIndicatorPosition? = nil, isLoading: Bool? = nil,
              menuStyle: SelectorMenuStyle? = nil, base: AstryxBaseProps = .init()) {
    self.init(SelectorProps(label: label, options: options, value: value,
      onChange: onChange.map { notify in { value in notify(value) } },
      hasClear: hasClear, hasSearch: hasSearch, searchPlaceholder: searchPlaceholder,
      placeholder: placeholder, size: size, variant: variant, isDisabled: isDisabled,
      isReadOnly: isReadOnly, disabledMessage: disabledMessage, isLabelHidden: isLabelHidden,
      description: description, labelTooltip: labelTooltip, isOptional: isOptional,
      isRequired: isRequired, status: status, statusVariant: statusVariant,
      indicatorPosition: indicatorPosition, isLoading: isLoading, menuStyle: menuStyle, base: base),
      onClear: onChange.map { notify in { notify(nil) } })
  }

  init(node: SelectorNode, send: @escaping @Sendable (AstryxAction) -> Void) {
    self.init(node.viewProps(send: send), onClear: node.listens("onChange") ? {
      send(AstryxAction(key: node.key, component: "Selector", event: "onChange", args: [.null]))
    } : nil)
  }

  var locked: Bool {
    props.isDisabled == true || props.isReadOnly == true || props.isLoading == true || props.onChange == nil
  }

  var options: [SelectorOption] {
    var seen = Set<String>()
    return props.options.filter { seen.insert($0.value).inserted }
  }

  var selected: SelectorOption? { options.first { $0.value == props.value } }
  var canClear: Bool { props.hasClear == true && props.value != nil && onClear != nil && !locked }

  func choose(_ value: String?) {
    guard !locked, value != props.value else { return }
    if let value {
      guard let item = options.first(where: { $0.value == value }), item.disabled != true else { return }
      props.onChange?(value)
    } else if canClear {
      onClear?()
    }
  }

  func results(_ query: String) -> [SelectorOption] {
    let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return options.filter { term.isEmpty || ($0.label ?? $0.value).localizedCaseInsensitiveContains(term) }
  }

  var field: ControlField {
    ControlField(label: props.label, required: props.isRequired, optional: props.isOptional,
      description: props.description, tooltip: props.labelTooltip,
      status: props.status.flatMap { TextInputStatusType(rawValue: $0.type.rawValue) },
      message: props.status?.message, disabledReason: props.isDisabled == true ? props.disabledMessage : nil,
      busy: props.isLoading == true, readOnly: props.isReadOnly == true)
  }

  private var korean: Bool { locale.language.languageCode?.identifier == "ko" }
  private var valueLabel: String {
    selected.map { $0.label ?? $0.value } ?? props.placeholder ?? (korean ? "선택하세요" : "Select…")
  }
  private var trigger: some View {
    let c = style.tokens.color
    return SwiftUI.HStack(spacing: style.tokens.space.s2) {
      Text(valueLabel, size: props.size == .sm ? .sm : props.size == .lg ? .lg : .base,
           color: selected == nil ? .secondary : .primary)
      Spacer(minLength: 0)
      if props.isLoading == true {
        ProgressView().controlSize(.small)
      } else {
        Image(systemName: props.menuStyle == .pullDown ? "chevron.down" : "chevron.up.chevron.down")
          .font(.footnote.weight(.medium)).foregroundStyle(c.iconSecondary)
      }
    }
    .padding(.horizontal, style.tokens.space.s3).padding(.vertical, style.tokens.space.s2)
    .frame(minHeight: props.size == .lg ? 52 : 44)
    .background(props.variant == .ghost ? Color.clear : props.variant == .secondary ? c.backgroundMuted : c.backgroundCard,
                in: RoundedRectangle(cornerRadius: style.tokens.radius.element))
    .overlay {
      if props.variant == nil || props.variant == .input {
        RoundedRectangle(cornerRadius: style.tokens.radius.element)
          .strokeBorder(props.status == nil ? c.borderControl : field.tint(c), lineWidth: style.tokens.size.borderWidth)
      }
    }.contentShape(Rectangle())
  }

  private func pick(_ option: SelectorOption) {
    guard enabled && !locked && option.disabled != true else { return }
    presented = false
    choose(option.value)
  }

  @ViewBuilder private func rows(_ list: [SelectorOption]) -> some View {
    ForEach(list, id: \.value) { option in
      let current = option.value == props.value
      SwiftUI.Button { pick(option) } label: {
        SwiftUI.HStack {
          if current && props.indicatorPosition == .start { Image(systemName: "checkmark") }
          SwiftUI.Text(verbatim: option.label ?? option.value)
          Spacer()
          if current && props.indicatorPosition != .start { Image(systemName: "checkmark") }
        }.frame(minHeight: props.hasSearch == true ? 44 : nil).contentShape(Rectangle())
      }
      .disabled(option.disabled == true)
      .accessibilityLabel(option.label ?? option.value)
      .accessibilityAddTraits(current ? .isSelected : [])
    }
  }

  private var searchSheet: some View {
    let list = results(query)
    return NavigationStack {
      SwiftUI.VStack(spacing: 0) {
        TextField(props.searchPlaceholder ?? (korean ? "검색" : "Search"), text: $query)
          .textFieldStyle(.roundedBorder).padding()
          .onSubmit {
            if let first = list.first(where: { $0.disabled != true }) { pick(first) }
          }
        List { rows(list) }
          .overlay {
            if list.isEmpty {
              ContentUnavailableView(korean ? "결과 없음" : "No results", systemImage: "magnifyingglass")
            }
          }
      }
      .navigationTitle(props.label)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          SwiftUI.Button(role: .cancel) { presented = false } label: { Image(systemName: "xmark") }
            .accessibilityLabel(korean ? "닫기" : "Close").keyboardShortcut(.cancelAction)
        }
      }
    }
    .presentationDetents([.medium, .large])
  }

  @ViewBuilder private var control: some View {
    if props.hasSearch == true {
      SwiftUI.Button { query = ""; presented = true } label: { trigger }
        .sheet(isPresented: $presented) { searchSheet }
    } else {
      Menu { rows(options) } label: { trigger }
        .menuStyle(.button).menuIndicator(.hidden)
    }
  }

  public var body: some View {
    let colors = style.tokens.color
    let attached = props.statusVariant == .attached ||
      (props.statusVariant == nil && (props.variant == nil || props.variant == .input))
    SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s1) {
      if props.isLabelHidden != true {
        SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s1) { field.heading }
          .accessibilityHidden(true)
      }
      SwiftUI.HStack(spacing: style.tokens.space.s1) {
        control.buttonStyle(.plain)
          .accessibilityLabel(field.name).accessibilityValue(valueLabel).accessibilityHint(field.hint)
          .astryxIdentifier(props.base.id)
          .disabled(locked || options.isEmpty)
        if canClear {
          SwiftUI.Button { choose(nil) } label: {
            Image(systemName: "xmark.circle.fill").frame(width: 44, height: 44)
          }.buttonStyle(.plain).accessibilityLabel(AstryxStrings.clearLabel(props.label))
        }
      }
      field.feedback(colors, tooltip: props.statusVariant == .tooltip)
        .padding(.leading, attached ? style.tokens.space.s2 : 0)
    }
    .onChange(of: locked || !enabled) { _, blocked in if blocked { presented = false } }
    .astryxBase(AstryxBaseProps(isHidden: props.base.isHidden))
  }
}

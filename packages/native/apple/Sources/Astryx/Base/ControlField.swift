/// Shared field wording, including notes that should survive a hidden label.
@MainActor struct ControlField {
  let label: String
  let required: Bool?
  let optional: Bool?
  let description: String?
  let tooltip: String?
  let status: TextInputStatusType?
  let message: String?
  let disabledReason: String?
  let busy: Bool
  let readOnly: Bool

  var note: String? {
    if required == true { return AstryxStrings.fieldRequired }
    return optional == true ? AstryxStrings.fieldOptional : nil
  }

  var name: String { [label, note].compactMap { $0 }.joined(separator: ", ") }

  var hint: String {
    [busy ? AstryxStrings.spinnerLoading : nil, readOnly ? AstryxStrings.inputReadOnly : nil,
     disabledReason, description, tooltip, message ?? status.map(AstryxStrings.statusButton)]
      .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ". ")
  }

  func tint(_ colors: ColorTokens) -> Color {
    switch status {
    case .error: colors.textError
    case .warning: colors.textWarning
    case .success: colors.textSuccess
    case nil: colors.textSecondary
    }
  }

  @ViewBuilder var heading: some View {
    SwiftUI.HStack(alignment: .firstTextBaseline, spacing: 6) {
      Text(label, type: .label)
      if let note { Text(note, type: .supporting, color: .secondary) }
      if let tooltip {
        Image(systemName: "info.circle").astryxTooltip(tooltip, focus: .tabStop)
      }
    }
    if let description { Text(description, type: .supporting, color: .secondary) }
  }

  @ViewBuilder func feedback(_ colors: ColorTokens, tooltip: Bool = false) -> some View {
    if let disabledReason {
      Text(disabledReason, type: .supporting)
    } else if let status {
      let title = message ?? AstryxStrings.statusButton(status)
      SwiftUI.HStack(alignment: .firstTextBaseline, spacing: 6) {
        Image(systemName: status == .error ? "exclamationmark.circle" :
          status == .warning ? "exclamationmark.triangle" : "checkmark.circle")
        if !tooltip { Text(title, type: .supporting, color: .inherit) }
      }
      .foregroundStyle(tint(colors))
      .accessibilityLabel(title)
      .astryxTooltip(tooltip ? title : nil, focus: tooltip ? .tabStop : .none)
    }
  }
}

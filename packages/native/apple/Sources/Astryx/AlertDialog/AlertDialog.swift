/// Attach to a persistent view's background. The owner handles confirmation
/// and closes the dialog. Cancellation requests onOpenChange(false).
public struct AlertDialog: View {
  private let isOpen: Bool
  private let onOpenChange: (Bool) -> Void
  private let title: String
  private let description: String
  private let actionLabel: String
  private let cancelLabel: String?
  private let actionVariant: ButtonVariant
  private let isActionLoading: Bool
  private let onAction: () -> Void
  @Environment(\.locale) private var locale

  public init(isOpen: Bool, onOpenChange: @escaping (Bool) -> Void,
              title: String, description: String, actionLabel: String,
              cancelLabel: String? = nil, actionVariant: ButtonVariant = .destructive,
              isActionLoading: Bool = false, onAction: @escaping () -> Void) {
    self.isOpen = isOpen
    self.onOpenChange = onOpenChange
    self.title = title
    self.description = description
    self.actionLabel = actionLabel
    self.cancelLabel = cancelLabel
    self.actionVariant = actionVariant
    self.isActionLoading = isActionLoading
    self.onAction = onAction
  }

  func confirm() {
    if isOpen && !isActionLoading { onAction() }
  }

  func cancel() {
    if isOpen { onOpenChange(false) }
  }

  public var body: some View {
    Color.clear.frame(width: 0, height: 0)
      .alert(SwiftUI.Text(title), isPresented: .constant(isOpen)) {
        SwiftUI.Button(role: actionVariant == .destructive ? .destructive : nil, action: confirm) {
          SwiftUI.Text(isActionLoading ? AstryxStrings.buttonLoading : actionLabel)
        }.disabled(isActionLoading)
        SwiftUI.Button(role: .cancel, action: cancel) {
          SwiftUI.Text(cancelLabel ?? (locale.language.languageCode == "ko" ? "취소" : "Cancel"))
        }
      } message: {
        SwiftUI.Text(description)
      }
  }
}

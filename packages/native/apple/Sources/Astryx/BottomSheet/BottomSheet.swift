/// A controlled, scrollable sheet. Keep the presenter mounted while it is open.
public struct BottomSheet<Content: View>: View {
  public enum Purpose: Sendable { case info, form, required }
  public enum Height: Sendable { case hug, capped, tall }

  private let isOpen: Bool
  private let onOpenChange: (Bool) -> Void
  private let label: String
  private let purpose: Purpose
  private let height: Height
  private let padding: VStackPadding
  private let content: Content
  @Environment(\.astryx) private var style
  @Environment(\.locale) private var locale
  @State private var measured: CGFloat = 300

  public init(isOpen: Bool, onOpenChange: @escaping (Bool) -> Void,
              label: String, purpose: Purpose = .info, height: Height = .capped,
              padding: VStackPadding = .v4, @ViewBuilder content: () -> Content) {
    self.isOpen = isOpen
    self.onOpenChange = onOpenChange
    self.label = label
    self.purpose = purpose
    self.height = height
    self.padding = padding
    self.content = content()
  }

  var allowsDismiss: Bool { purpose == .info }

  func requestClose() {
    if isOpen && purpose != .required { onOpenChange(false) }
  }

  public var body: some View {
    Color.clear.frame(width: 0, height: 0)
      .sheet(isPresented: Binding(get: { isOpen }, set: { if !$0 && allowsDismiss { requestClose() } })) {
        ScrollView {
          SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s3) {
            SwiftUI.HStack {
              SwiftUI.Text(label).font(.headline).accessibilityAddTraits(.isHeader)
              Spacer()
              if purpose != .required {
                IconButton(label: locale.language.languageCode == "ko" ? "닫기" : "Close",
                           icon: "close", variant: .ghost, onClick: requestClose)
              }
            }
            content
          }
          .padding(style.tokens.space.stackStep(padding.rawValue))
          .frame(maxWidth: .infinity, alignment: .leading)
          .background {
            GeometryReader { proxy in
              Color.clear.onChange(of: proxy.size.height, initial: true) { _, value in
                if value > 0 { measured = value.rounded(.up) }
              }
            }
          }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(style.tokens.color.backgroundBody)
        .interactiveDismissDisabled(!allowsDismiss)
        #if os(iOS)
        .presentationDetents(detents)
        .presentationDragIndicator(allowsDismiss ? .visible : .hidden)
        #else
        .frame(minWidth: 320, minHeight: 280)
        #endif
      }
  }

  #if os(iOS)
  private var detents: Set<PresentationDetent> {
    switch height {
    case .hug: [.height(measured + 16)]
    case .capped: [.medium, .large]
    case .tall: [.large]
    }
  }
  #endif
}

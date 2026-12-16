/// A decorative loading shape. Supply a bounded parent for flexible dimensions.
public struct Skeleton: View {
  public enum Radius: Sendable { case none, v0, v1, v2, v3, v4, rounded }
  @Environment(\.astryx) private var style
  @Environment(\.accessibilityReduceMotion) private var systemReduce
  @Environment(\.colorSchemeContrast) private var contrast
  @State private var start = Date()
  private let width: CGFloat?
  private let height: CGFloat?
  private let radius: Radius
  private let index: Int
  private var reduce = false

  public init(width: CGFloat? = nil, height: CGFloat? = nil, radius: Radius = .v3, index: Int = 0) {
    self.width = width.map { $0.isFinite ? max(0, $0) : 0 }
    self.height = height.map { $0.isFinite ? max(0, $0) : 0 }
    self.radius = radius
    self.index = max(0, index)
  }

  public func reducedMotion(_ enabled: Bool = true) -> Self {
    var copy = self
    copy.reduce = enabled
    return copy
  }

  func corner(_ tokens: RadiusTokens) -> CGFloat {
    switch radius {
    case .none: 0
    case .v0: tokens.none
    case .v1: tokens.inner
    case .v2: tokens.element
    case .v3, .v4: tokens.container
    case .rounded: tokens.full
    }
  }

  // Core's pre-tempo duration-medium-max is 550 ms per direction.
  func opacity(at elapsed: TimeInterval) -> Double {
    let time = max(0, elapsed - 1 - Double(index) * 0.1)
    let phase = (time / 0.55).truncatingRemainder(dividingBy: 2)
    let step = floor(min(phase, 2 - phase) * 10 + 0.000001)
    return 0.25 + 0.675 * step / 10
  }

  private var block: some View {
    let colors = style.tokens.color
    let shape = RoundedRectangle(cornerRadius: corner(style.tokens.radius))
    return shape.fill(colors.skeleton)
      .overlay { if contrast == .increased { shape.fill(colors.textPrimary.opacity(0.3)) } }
  }

  public var body: some View {
    Group {
      if systemReduce || reduce {
        block.opacity(0.25)
      } else {
        TimelineView(.animation(minimumInterval: 0.055)) { tick in
          block.opacity(opacity(at: tick.date.timeIntervalSince(start)))
        }.onAppear { start = Date() }
      }
    }
    .frame(width: width, height: height)
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }
}

import Foundation

/// A determinate or ongoing task. Missing values default to 0 of 100.
/// Invalid totals have no measurable progress. Nonfinite marks are omitted.
public struct ProgressBar: View {
  public let props: ProgressBarProps
  @Environment(\.astryx) private var style
  @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
  @Environment(\.locale) private var locale

  private var previewReducedMotion = false
  var reduceMotion: Bool { systemReduceMotion || previewReducedMotion }

  /// Opt in to less motion without overriding a user's system preference.
  public func reducedMotion(_ enabled: Bool = true) -> Self {
    var copy = self
    copy.previewReducedMotion = enabled
    return copy
  }

  public init(_ props: ProgressBarProps) { self.props = props }

  public init(label: String, value: Double? = nil, max: Double? = nil,
              isLabelHidden: Bool? = nil, hasValueLabel: Bool? = nil,
              variant: ProgressBarVariant? = nil, isIndeterminate: Bool? = nil,
              marks: [ProgressBarMarks]? = nil, isDisabled: Bool? = nil,
              base: AstryxBaseProps = .init()) {
    self.init(ProgressBarProps(label: label, value: value, max: max,
      isLabelHidden: isLabelHidden, hasValueLabel: hasValueLabel, variant: variant,
      isIndeterminate: isIndeterminate, marks: marks, isDisabled: isDisabled, base: base))
  }

  func fraction(_ value: Double) -> Double {
    let total = props.max ?? 100
    guard value.isFinite, total.isFinite, total > 0 else { return 0 }
    return min(Swift.max(value, 0), total) / total
  }

  var progress: Double? { props.isIndeterminate == true ? nil : fraction(props.value ?? 0) }
  var targets: [ProgressBarMarks] {
    progress == nil ? [] : (props.marks ?? []).filter { $0.value.isFinite }
  }

  private var percentage: String? {
    guard let progress else { return nil }
    return ((progress * 100).rounded() / 100).formatted(.percent.precision(.fractionLength(0)).locale(locale))
  }

  private var fill: Color {
    let c = style.tokens.color
    switch props.variant ?? .accent {
    case .accent: return c.accent
    case .success: return c.textSuccess
    case .warning: return c.textWarning
    case .error: return c.textError
    case .neutral: return c.textSecondary
    }
  }

  private func x(_ ratio: Double, width: CGFloat) -> CGFloat {
    width * ratio // SwiftUI mirrors position in right-to-left layouts.
  }

  @ViewBuilder private var labels: some View {
    if props.isLabelHidden != true { Text(props.label, type: .label) }
    if props.hasValueLabel == true, let percentage {
      Text(percentage, type: .supporting, hasTabularNumbers: true)
    }
  }

  private var track: some View {
    GeometryReader { area in
      let width = area.size.width
      let height = area.size.height
      let c = style.tokens.color
      ZStack {
        c.backgroundMuted
        if let progress {
          fill.frame(width: progress * width)
            .position(x: x(progress / 2, width: width), y: height / 2)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: progress)
        } else {
          TimelineView(.animation(minimumInterval: 1.0 / 30)) { time in
            let phase = time.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.5) / 1.5
            if reduceMotion {
              fill.opacity(0.8 + 0.2 * cos(phase * 2 * .pi))
            } else {
              fill.frame(width: width * 0.4)
                .position(x: x(0.5 - 0.7 * cos(phase * .pi), width: width), y: height / 2)
            }
          }
        }
      }
      .clipShape(Capsule())
      .overlay(Capsule().strokeBorder(c.border, lineWidth: 1))
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(props.label)
      .accessibilityValue(percentage ?? AstryxStrings.spinnerLoading)

      ForEach(Array(targets.enumerated()), id: \.offset) { _, mark in
        let point = fraction(mark.value)
        let reached = (progress ?? 0) > 0 && point <= (progress ?? 0)
        let ink = props.variant == nil || props.variant == .accent ? c.onAccent : c.backgroundSurface
        let edge = min(height / 2, width / 2)
        Rectangle().fill(reached ? ink : c.textSecondary)
          .frame(width: 2, height: height)
          .frame(width: 24, height: 24)
          .contentShape(Rectangle())
          .accessibilityElement(children: .ignore)
          .accessibilityLabel(mark.label)
          .astryxTooltip(mark.label, focus: .tabStop, isDisabled: props.isDisabled == true)
          .position(x: min(width - edge, Swift.max(edge, x(point, width: width))), y: height / 2)
      }
    }.frame(height: 8)
  }

  public var body: some View {
    SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s2) {
      if props.isLabelHidden != true || (props.hasValueLabel == true && progress != nil) {
        ViewThatFits(in: .horizontal) {
          SwiftUI.HStack {
            if props.isLabelHidden != true { Text(props.label, type: .label) }
            Spacer(minLength: style.tokens.space.s2)
            if props.hasValueLabel == true, let percentage {
              Text(percentage, type: .supporting, hasTabularNumbers: true)
            }
          }
          SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s1) { labels }
        }.accessibilityHidden(true)
      }
      track
    }
    .opacity(props.isDisabled == true ? 0.5 : 1)
    .astryxBase(props.base)
  }
}

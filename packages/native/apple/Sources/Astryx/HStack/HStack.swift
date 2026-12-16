import SwiftUI

public struct HStack<Content: View>: View {
  public let props: HStackProps
  private let content: Content
  @Environment(\.astryx) private var style

  public init(_ props: HStackProps, @ViewBuilder content: () -> Content) {
    self.props = props
    self.content = content()
  }

  public init(
    gap: HStackGap? = nil,
    padding: HStackPadding? = nil,
    paddingInline: HStackPaddingInline? = nil,
    paddingInlineStart: HStackPaddingInlineStart? = nil,
    paddingInlineEnd: HStackPaddingInlineEnd? = nil,
    paddingBlock: HStackPaddingBlock? = nil,
    paddingBlockStart: HStackPaddingBlockStart? = nil,
    paddingBlockEnd: HStackPaddingBlockEnd? = nil,
    isScrollable: Bool? = nil,
    hAlign: HStackHAlign? = nil,
    vAlign: HStackVAlign? = nil,
    justify: HStackJustify? = nil,
    align: HStackAlign? = nil,
    wrap: HStackWrap? = nil,
    base: AstryxBaseProps = .init(),
    @ViewBuilder content: () -> Content
  ) {
    self.init(HStackProps(
      gap: gap, padding: padding, paddingInline: paddingInline,
      paddingInlineStart: paddingInlineStart, paddingInlineEnd: paddingInlineEnd,
      paddingBlock: paddingBlock, paddingBlockStart: paddingBlockStart, paddingBlockEnd: paddingBlockEnd,
      isScrollable: isScrollable, hAlign: hAlign, vAlign: vAlign, justify: justify, align: align,
      wrap: wrap, base: base
    ), content: content)
  }

  func metrics(_ space: SpaceTokens) -> StackMetrics {
    StackMetrics(
      space: space, gap: props.gap?.rawValue, all: props.padding?.rawValue,
      inline: props.paddingInline?.rawValue, start: props.paddingInlineStart?.rawValue,
      end: props.paddingInlineEnd?.rawValue, block: props.paddingBlock?.rawValue,
      top: props.paddingBlockStart?.rawValue, bottom: props.paddingBlockEnd?.rawValue,
      main: props.hAlign?.rawValue ?? props.justify?.rawValue,
      cross: props.vAlign?.rawValue ?? props.align?.rawValue,
      wrap: props.wrap?.rawValue, scroll: props.isScrollable
    )
  }

  public var body: some View {
    StackContainer(horizontal: true, metrics: metrics(style.tokens.space), content: content)
      .astryxBase(props.base)
  }
}

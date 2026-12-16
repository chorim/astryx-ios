import SwiftUI

public struct VStack<Content: View>: View {
  public let props: VStackProps
  private let content: Content
  @Environment(\.astryx) private var style

  public init(_ props: VStackProps, @ViewBuilder content: () -> Content) {
    self.props = props
    self.content = content()
  }

  public init(
    gap: VStackGap? = nil,
    padding: VStackPadding? = nil,
    paddingInline: VStackPaddingInline? = nil,
    paddingInlineStart: VStackPaddingInlineStart? = nil,
    paddingInlineEnd: VStackPaddingInlineEnd? = nil,
    paddingBlock: VStackPaddingBlock? = nil,
    paddingBlockStart: VStackPaddingBlockStart? = nil,
    paddingBlockEnd: VStackPaddingBlockEnd? = nil,
    isScrollable: Bool? = nil,
    hAlign: VStackHAlign? = nil,
    vAlign: VStackVAlign? = nil,
    justify: VStackJustify? = nil,
    align: VStackAlign? = nil,
    wrap: VStackWrap? = nil,
    base: AstryxBaseProps = .init(),
    @ViewBuilder content: () -> Content
  ) {
    self.init(VStackProps(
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
      main: props.vAlign?.rawValue ?? props.justify?.rawValue,
      cross: props.hAlign?.rawValue ?? props.align?.rawValue,
      wrap: props.wrap?.rawValue, scroll: props.isScrollable
    )
  }

  public var body: some View {
    StackContainer(horizontal: false, metrics: metrics(style.tokens.space), content: content)
      .astryxBase(props.base)
  }
}

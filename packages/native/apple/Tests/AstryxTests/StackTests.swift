import SwiftUI
import Testing
@testable import Astryx

@MainActor
struct StackTests {
  let space = Theme.default.light.space

  @Test func overridesAndDefaults() {
    let defaults = Astryx.HStack { EmptyView() }.metrics(space)
    #expect(defaults.main == .start && defaults.cross == .stretch)
    #expect(defaults.gap == 0 && defaults.wrap == .nowrap && !defaults.scroll)
    let row = Astryx.HStack(gap: .v0_5, padding: .v1, paddingInline: .v2, paddingInlineEnd: .v4,
                            paddingBlockStart: .v3, isScrollable: true, hAlign: .end, vAlign: .center,
                            justify: .start, align: .stretch) { EmptyView() }.metrics(space)
    #expect(row.main == .end && row.cross == .center && row.scroll)
    #expect(row.gap == space.s0_5)
    #expect(row.padding == EdgeInsets(top: space.s3, leading: space.s2, bottom: space.s1, trailing: space.s4))
    let column = Astryx.VStack(justify: .evenly, align: .end) { EmptyView() }.metrics(space)
    #expect(column.main == .evenly && column.cross == .end)
  }

  @Test func distribution() {
    for (align, offset, extra) in [(HStackHAlign.start,0,0),(.center,30,0),(.end,60,0),
                                    (.between,0,30),(.around,10,20),(.evenly,15,15)] {
      let metrics = Astryx.HStack(hAlign: align) { EmptyView() }.metrics(space)
      let placement = metrics.distribution(free: 60, count: 3)
      #expect(placement.offset == CGFloat(offset))
      #expect(placement.extra == CGFloat(extra))
      #expect(metrics.distribution(free: 10, count: 1).extra.isFinite)
    }
  }

  @Test func gapAndDirection() {
    let row = Astryx.HStack(gap: .v2) {
      Color.red.frame(width: 10, height: 10)
      Color.blue.frame(width: 10, height: 10)
    }
    let ltr = Pixels(row)
    let rtl = Pixels(row.environment(\.layoutDirection, .rightToLeft))
    #expect(ltr.width == 20 + Int(space.s2))
    #expect(ltr.at(11,5)[3] == 0)
    #expect(ltr.at(4,5) == rtl.at(rtl.width - 5,5))
    #expect(ltr.at(4,5) != rtl.at(4,5))
  }

  @Test func stretchAndEnd() {
    let column = Pixels(Astryx.VStack(vAlign: .end) {
      Color.blue.frame(height: 10)
    }.frame(width: 80, height: 40))
    #expect(column.at(2,2)[3] == 0)
    #expect(column.at(78,38)[3] == 255)
  }

  @Test func wrapBothAxes() {
    let first = Color.red.frame(width: 20, height: 20)
    let second = Color.blue.frame(width: 20, height: 20)
    let normal = Pixels(Astryx.HStack(wrap: .wrap) { first; second }.frame(width: 30))
    let reverse = Pixels(Astryx.HStack(wrap: .wrapReverse) { first; second }.frame(width: 30))
    let column = Pixels(Astryx.VStack(wrap: .wrap) { first; second }.frame(height: 30))
    #expect(normal.height == 40 && column.width == 40)
    #expect(normal.at(5,5) == reverse.at(5,25))
    #expect(normal.at(5,5) != reverse.at(5,5))
    #expect(column.at(25,5) == normal.at(5,25))
  }

  @Test func largeTextGrows() {
    let row = Astryx.HStack(gap: .v2) {
      Color.red.frame(width: 24, height: 24)
      Astryx.Text("회의에서 함께 검토할 새로운 기능을 확인해 주세요.")
    }.frame(width: 220)
    #expect(Pixels(row, typeSize: .accessibility5).height > Pixels(row).height)
  }
}

import Foundation
import SwiftUI
import Testing
@testable import Astryx

@MainActor
struct DisplayTests {
  @Test func badgeAdaptsAndTruncates() {
    let badge = Badge(label: "New")
    #expect(badge.colors(Theme.default.light.color).ground == Theme.default.light.color.neutral)
    #expect(Pixels(badge, typeSize: .accessibility5).height > Pixels(badge).height)
    let wide = Badge(label: String(repeating: "긴 이름 ", count: 20))
    #expect(Pixels(wide.frame(width: 90)).height == Pixels(badge.frame(width: 90)).height)
    for variant in BadgeVariant.allCases {
      let pixels = Pixels(Badge(variant: variant, label: "OK"), theme: .matcha, scheme: .dark)
      #expect(pixels.contains { $0[3] > 0 })
    }
  }

  @Test func separatorLayout() {
    #expect(Astryx.Divider(label: "").caption == nil)
    #expect(Astryx.Divider(label: "0").caption == "0")
    let v = Pixels(Astryx.Divider(orientation: .vertical).frame(height: 80))
    let h = Pixels(Astryx.Divider().frame(width: 80))
    #expect(v.height == 80 && v.width == h.height && h.width == 80)
    let rule = Astryx.Divider(variant: .strong, isFullBleed: true)
    let inset = Pixels(rule.frame(width: 80).padding(.horizontal, 10))
    let bleed = Pixels(rule.environment(\.astryxDividerInset, 10).frame(width: 80).padding(.horizontal, 10))
    #expect(inset.at(3, 0)[3] == 0 && bleed.at(3, 0)[3] > 0)
  }

  @Test func invalidAndExtremeValues() {
    let bar = ProgressBar(label: "Import")
    #expect(bar.progress == 0)
    #expect(bar.fraction(-2) == 0)
    #expect(bar.fraction(150) == 1)
    #expect(bar.fraction(.nan) == 0)
    #expect(bar.fraction(.infinity) == 0)
    for total in [0, -1, .infinity, Double.nan] {
      #expect(ProgressBar(label: "Import", value: 23, max: total).progress == 0)
    }
    let marks = [ProgressBarMarks(value: -4, label: "A"), .init(value: .nan, label: "B"), .init(value: 60, label: "C")]
    let half = ProgressBar(label: "Task", value: 10, max: 20, marks: marks)
    #expect(half.progress == 0.5)
    #expect(half.targets.map { half.fraction($0.value) } == [0, 1])
    let waiting = ProgressBar(label: "Task", value: 99, isIndeterminate: true, marks: marks)
    #expect(waiting.progress == nil && waiting.targets.isEmpty)
    #expect(waiting.reducedMotion().reduceMotion)
  }

  @Test func progressMirrorsAndHidesOnlyTheLabel() {
    let bar = ProgressBar(label: "Sync", value: 25, isLabelHidden: true).frame(width: 200)
    let left = Pixels(bar.environment(\.layoutDirection, .leftToRight))
    let right = Pixels(bar.environment(\.layoutDirection, .rightToLeft))
    #expect(left.height == 8)
    #expect(left.at(20, 4) != left.at(180, 4))
    #expect(left.at(20, 4) == right.at(180, 4))
    #expect(left.at(180, 4) == right.at(20, 4))
  }

  @Test func nodeMatchesDirectView() throws {
    func compare<V: View>(_ json: String, _ view: V) throws {
      let node = try JSONDecoder().decode(AstryxNode.self, from: Data(json.utf8))
      let wire = AstryxNodeView(node, send: { _ in })
      for scheme in [ColorScheme.light, .dark] {
        let direct = Pixels(view.frame(width: 220, height: 70), scheme: scheme)
        let decoded = Pixels(wire.frame(width: 220, height: 70), scheme: scheme)
        #expect(direct.contains { $0[3] > 0 })
        let same = (0..<70).allSatisfy { y in
          (0..<220).allSatisfy { x in direct.at(x, y) == decoded.at(x, y) }
        }
        #expect(same, "Rendering mismatch for \(json)")
      }
    }
    try compare(#"{"component":"Badge","key":"a","props":{"label":"OK","variant":"success"}}"#,
                Badge(variant: .success, label: "OK"))
    try compare(#"{"component":"Divider","key":"b","props":{"label":"0","variant":"strong"}}"#,
                Astryx.Divider(label: "0", variant: .strong))
    try compare(#"{"component":"ProgressBar","key":"c","props":{"label":"Sync","value":20,"max":40,"hasValueLabel":true,"marks":[{"value":30,"label":"Goal"}]}}"#,
                ProgressBar(label: "Sync", value: 20, max: 40, hasValueLabel: true, marks: [.init(value: 30, label: "Goal")]))
  }
}

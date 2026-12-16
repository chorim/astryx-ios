import SwiftUI
import Testing
@testable import Astryx

@MainActor
struct CollectionTests {
  @Test func membershipAndOrder() {
    let a = CheckboxListItem(label: "A", value: "a", isChecked: true)
    let b = CheckboxListItem(label: "B", value: "b")
    var results: [[String]] = []
    let list = CheckboxList(label: "Group", items: [a,b], value: ["other","b"]) { results.append($0) }
    #expect(list.selection(a) == .unchecked)
    #expect(list.selection(b) == .checked)
    list.change(a, to: true)
    list.change(b, to: true)
    list.change(b, to: false)
    #expect(results == [["other","b","a"],["other"]])
  }

  @Test func guardedRows() {
    var calls = 0
    let rows = [CheckboxListItem(label: "No key"), .init(label: "Busy", value: "b", isLoading: true),
                .init(label: "Off", value: "d", isDisabled: true)]
    let list = CheckboxList(label: "Group", items: rows, value: []) { _ in calls += 1 }
    for row in rows { list.change(row, to: true) }
    let a = CheckboxListItem(label: "A", value: "a")
    for i in 0...1 {
      CheckboxList(label: "Group", items: [a], value: [], isDisabled: i == 0,
                   isReadOnly: i == 1) { _ in calls += 1 }.change(a, to: true)
    }
    #expect(calls == 0)
  }

  @Test func independentMixedItem() {
    var sent: [Bool] = []
    let item = CheckboxListItem(label: "All", isChecked: .indeterminate) { sent.append($0) }
    let list = CheckboxList(label: "Group", items: [item])
    #expect(list.selection(item) == .indeterminate)
    list.change(item, to: true)
    #expect(sent == [true])
  }

  @Test func emptySlotsAndType() {
    let title = EmptyState(title: "새 항목").frame(width: 260)
    let blank = EmptyState(title: "새 항목", description: "").frame(width: 260)
    #expect(Pixels(title).height == Pixels(blank).height)
    let detail = EmptyState(title: "새 항목", description: "내용을 추가해 주세요.", icon: "search") {
      Astryx.Button(label: "추가") {}
    }.frame(width: 260)
    #expect(Pixels(detail).height > Pixels(title).height)
    #expect(Pixels(detail, typeSize: .accessibility5).height > Pixels(detail).height)
  }

  @Test func staggeredSteps() {
    let block = Skeleton(index: 2)
    #expect(block.opacity(at: 1.19) == 0.25)
    #expect(block.opacity(at: 1.24) == 0.25)
    #expect(abs(block.opacity(at: 1.75) - 0.925) < 0.0001)
    #expect(abs(block.opacity(at: 2.3) - 0.25) < 0.0001)
  }

  @Test func shapeTokensAndBounds() {
    let radius = Theme.default.light.radius
    #expect(Skeleton(radius: .rounded).corner(radius) == radius.full)
    #expect(Skeleton(radius: .v4).corner(radius) == radius.container)
    let pixels = Pixels(Skeleton(width: 80, height: 24, radius: .rounded).reducedMotion())
    #expect(pixels.width == 80 && pixels.height == 24)
    #expect(pixels.at(0,0)[3] == 0 && pixels.at(40,12)[3] > 0)
  }
}

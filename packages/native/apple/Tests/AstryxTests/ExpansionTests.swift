import Testing
import SwiftUI
@testable import Astryx

@MainActor
struct ExpansionTests {
  @Test func iconHitAreaAndName() {
    let icon = IconButton(label: "검색", icon: "search", size: .sm) {}
    let rendered = Pixels(icon.fixedSize())
    #expect(rendered.width >= 44 && rendered.height >= 44)
    #expect(rendered.width == rendered.height)
    #expect(icon.props.label == "검색")
  }

  @Test func buttonGuards() {
    var calls = 0
    for (busy, interruptible, disabled) in [(true, false, false), (true, true, true), (true, true, false)] {
      let icon = IconButton(label: "중지", icon: "close", isLoading: busy,
                            isInterruptible: interruptible, isDisabled: disabled) { calls += 1 }
      Astryx.Button(icon.props, glyph: icon.icon).activate()
    }
    #expect(calls == 1)
  }

  @Test func checkboxProposals() {
    var changes: [Bool] = []
    for value in [CheckboxInput.Value.indeterminate, .checked, .unchecked] {
      CheckboxInput(label: "전체", value: value) { changes.append($0) }.activate()
    }
    #expect(changes == [true, false, true])
  }

  @Test func lockedCheckbox() {
    var calls = 0
    for i in 0...2 {
      CheckboxInput(label: "선택", value: false, isLoading: i == 0, isDisabled: i == 1,
                    isReadOnly: i == 2) { _ in calls += 1 }.activate()
    }
    #expect(calls == 0)
    #expect(CheckboxInput(label: "선택", value: false).locked)
  }

  @Test func alertCallbacks() {
    var calls = 0
    var changes: [Bool] = []
    for i in 0...2 {
      let dialog = AlertDialog(isOpen: i != 0, onOpenChange: { changes.append($0) },
                               title: "제거", description: "목록에서 제거", actionLabel: "제거",
                               isActionLoading: i == 1) { calls += 1 }
      if i == 1 { dialog.cancel() }
      dialog.confirm()
    }
    #expect(calls == 1 && changes == [false])
  }

  @Test func sheetPolicy() {
    var changes: [Bool] = []
    for purpose in [BottomSheet<EmptyView>.Purpose.info, .form, .required] {
      let sheet = BottomSheet(isOpen: true, onOpenChange: { changes.append($0) },
                              label: "필터", purpose: purpose) { EmptyView() }
      #expect(sheet.allowsDismiss == (purpose == .info))
      sheet.requestClose()
    }
    #expect(changes == [false, false])
  }
}

import Foundation
import Testing
@testable import Astryx

private final class ActionLog: @unchecked Sendable {
  private let lock = NSLock()
  private var entries: [AstryxAction] = []
  func append(_ action: AstryxAction) { lock.withLock { entries.append(action) } }
  var actions: [AstryxAction] { lock.withLock { entries } }
}

@MainActor
struct SettingsControlsTests {
  let choices = [SelectorOption(value: "", label: "Empty"), .init(value: "a", label: "Alpha"),
                 .init(value: "b", label: "Beta", disabled: true), .init(value: "b", label: "Duplicate")]

  @Test func switchDoesNotWriteUntilOwnerAccepts() {
    var changes: [Bool] = []
    let toggle = Switch(label: "Sync", value: false, onChange: { changes.append($0) }, isRequired: true)
    toggle.change(false)
    toggle.change(true)
    #expect(changes == [true])
    #expect(!toggle.props.value)
    #expect(toggle.field.name == "Sync, " + AstryxStrings.fieldRequired)
    Switch(label: "Sync", value: true, onChange: { changes.append($0) }, isLoading: true).change(false)
    Switch(label: "Sync", value: true, onChange: { changes.append($0) }, isDisabled: true).change(false)
    #expect(changes == [true])
  }

  @Test func selectorOnlySendsValidChanges() {
    var changes: [String?] = []
    let view = Astryx.Selector(label: "Team", options: choices, value: "a",
                               onChange: { changes.append($0) }, hasClear: true)
    #expect(view.results(" ALp ").map(\.value) == ["a"])
    #expect(view.results("").count == 3)
    #expect(view.results("없음").isEmpty)
    view.choose("a")
    view.choose("b")
    view.choose("unknown")
    view.choose("")
    view.choose(nil)
    #expect(changes == ["", nil])
    #expect(view.selected?.label == "Alpha")
    for state in 0...2 {
      let frozen = Astryx.Selector(label: "Team", options: choices, value: "a",
        onChange: { changes.append($0) }, hasClear: true, isDisabled: state == 0,
        isReadOnly: state == 1, isLoading: state == 2)
      frozen.choose("")
      frozen.choose(nil)
      #expect(!frozen.canClear)
    }
    #expect(changes == ["", nil])
  }

  @Test func fieldHintsAndUnobservedValues() {
    let view = Astryx.Selector(label: "Language", options: choices, value: "missing",
      isReadOnly: true, isLabelHidden: true, isOptional: true,
      status: .init(type: .error, message: "Invalid"))
    #expect(view.selected == nil)
    #expect(view.field.name == "Language, " + AstryxStrings.fieldOptional)
    #expect(view.field.hint.contains(AstryxStrings.inputReadOnly))
    #expect(view.field.hint.contains("Invalid"))
    #expect(view.locked)
    #expect(Switch(label: "Sync", value: true).locked)
  }

  @Test func wireActionsPreserveKeyTypeAndNull() throws {
    let log = ActionLog()
    let a = #"{"component":"Switch","key":"s","props":{"label":"Sync","value":false},"events":["onChange"]}"#
    let b = #"{"component":"Selector","key":"p","props":{"label":"Team","options":[{"value":"a"},{"value":"b"}],"value":"a","hasClear":true},"events":["onChange"]}"#
    guard case let .switch(toggle) = try JSONDecoder().decode(AstryxNode.self, from: Data(a.utf8)),
          case let .selector(picker) = try JSONDecoder().decode(AstryxNode.self, from: Data(b.utf8)) else {
      Issue.record("Control decode failed")
      return
    }
    Switch(toggle.viewProps(send: { log.append($0) })).change(true)
    let view = Astryx.Selector(node: picker, send: { log.append($0) })
    view.choose("a")
    view.choose("b")
    view.choose(nil)
    #expect(log.actions == [
      AstryxAction(key: "s", component: "Switch", event: "onChange", args: [.bool(true)]),
      AstryxAction(key: "p", component: "Selector", event: "onChange", args: [.string("b")]),
      AstryxAction(key: "p", component: "Selector", event: "onChange", args: [.null])
    ])
  }
}

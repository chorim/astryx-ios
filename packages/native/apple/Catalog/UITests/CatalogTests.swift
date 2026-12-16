import XCTest

@MainActor
final class CatalogTests: XCTestCase {
  private func start() -> XCUIApplication {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launchArguments = ["-catalogUITests"]
    app.launch()
    return app
  }

  private func capture(_ name: String) {
    let image = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    image.name = name
    image.lifetime = .keepAlways
    add(image)
  }

  private func tap(_ element: XCUIElement) {
    if !element.exists { XCTAssertTrue(element.waitForExistence(timeout: 5), element.description) }
    element.tap()
  }

  private func openSample(_ name: String, in app: XCUIApplication) {
    let cell = app.buttons["sample." + name]
    for _ in 0..<5 {
      if cell.exists { break }
      app.swipeUp()
    }
    tap(cell)
  }

  func testStackControls() throws {
    let app = start()
    openSample("HStack", in: app)
    tap(app.buttons["state.6"])
    XCTAssertTrue(app.buttons["state.6"].isSelected)
    capture("StackWrap")
    tap(app.switches["rtl"].switches.firstMatch)
    tap(app.buttons["state.7"])
    capture("StackRTL")
    tap(app.buttons["state.9"])
    XCTAssertTrue(app.staticTexts["Chart"].exists)
    tap(app.buttons["저장"])
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    capture("StackWire")
    tap(app.buttons["reset"])
    XCTAssertTrue(app.buttons["state.0"].isSelected)
    tap(app.navigationBars.buttons.firstMatch)
    openSample("VStack", in: app)
    tap(app.buttons["state.8"])
    try app.performAccessibilityAudit(for: [.sufficientElementDescription, .trait])
  }

  func testNewInputs() {
    let app = start()
    openSample("IconButton", in: app)
    tap(app.buttons["검색"])
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    tap(app.buttons["state.6"])
    tap(app.buttons["검색"])
    XCTAssertFalse(app.staticTexts["feedback"].exists)
    tap(app.navigationBars.buttons.firstMatch)
    openSample("CheckboxInput", in: app)
    tap(app.buttons["state.2"])
    let checkbox = app.descendants(matching: .any)["check"].firstMatch
    XCTAssertTrue(checkbox.label.contains("전체 선택"))
    capture("Mixed")
    tap(checkbox)
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    tap(app.buttons["state.3"])
    XCTAssertFalse(checkbox.isEnabled)
    tap(app.buttons["state.7"])
    XCTAssertTrue(checkbox.label.contains("전체 선택"))
  }

  func testModalActions() {
    let app = start()
    openSample("AlertDialog", in: app)
    let show = app.buttons["대화상자 열기"]
    tap(show)
    let alert = app.alerts.firstMatch
    XCTAssertTrue(alert.waitForExistence(timeout: 4))
    capture("Confirm")
    tap(alert.buttons["취소"])
    XCTAssertFalse(app.staticTexts["feedback"].exists)
    tap(show)
    tap(alert.buttons["삭제"])
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    tap(app.buttons["state.2"])
    tap(show)
    tap(alert.buttons["취소"])
    XCTAssertFalse(app.staticTexts["feedback"].exists)
    tap(app.navigationBars.buttons.firstMatch)
    openSample("BottomSheet", in: app)
    tap(app.buttons["필터 열기"])
    let favorite = app.descendants(matching: .any)["favorite"].firstMatch
    tap(favorite)
    capture("Filters")
    tap(app.buttons["필터 적용"])
    XCTAssertTrue(app.staticTexts["즐겨찾기만"].waitForExistence(timeout: 3))
    tap(app.buttons["state.1"])
    tap(app.buttons["필터 열기"])
    tap(favorite)
    tap(app.buttons["닫기"])
    XCTAssertTrue(app.staticTexts["즐겨찾기만"].waitForExistence(timeout: 3))
    tap(app.buttons["state.4"])
    tap(app.buttons["필터 열기"])
    XCTAssertTrue(favorite.waitForExistence(timeout: 3))
    XCTAssertFalse(app.buttons["닫기"].exists)
    tap(app.buttons["필터 적용"])
  }

  func testCollections() {
    let app = start()
    openSample("CheckboxList", in: app)
    let count = app.staticTexts["channelCount"]
    let sms = app.descendants(matching: .any)["sms"].firstMatch
    let all = app.descendants(matching: .any)["allChannels"].firstMatch
    XCTAssertEqual(count.label, "1 / 3")
    tap(sms)
    XCTAssertEqual(count.label, "2 / 3")
    tap(all)
    XCTAssertEqual(count.label, "3 / 3")
    tap(all)
    XCTAssertEqual(count.label, "0 / 3")
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 3회")
    tap(app.buttons["state.4"])
    XCTAssertFalse(sms.isEnabled)
    tap(app.buttons["state.6"])
    XCTAssertTrue(app.staticTexts["한 가지 이상 선택하세요."].exists)
    tap(sms)
    XCTAssertFalse(app.staticTexts["한 가지 이상 선택하세요."].exists)
    tap(app.buttons["state.7"])
    XCTAssertFalse(sms.isEnabled)
    tap(app.navigationBars.buttons.firstMatch)
    openSample("CheckboxListItem", in: app)
    tap(app.buttons["state.2"])
    let row = app.descendants(matching: .any)["weekly"].firstMatch
    tap(row)
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    tap(app.buttons["state.5"])
    let prior = row.value as? String
    tap(app.buttons["일정 확인"])
    XCTAssertEqual(row.value as? String, prior)
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
  }

  func testPlaceholders() {
    let app = start()
    openSample("EmptyState", in: app)
    tap(app.buttons["다시 검색"])
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    tap(app.buttons["state.1"])
    tap(app.buttons["전체 보기"])
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    tap(app.buttons["state.2"])
    XCTAssertFalse(app.buttons["다시 검색"].exists)
    tap(app.navigationBars.buttons.firstMatch)
    openSample("Skeleton", in: app)
    tap(app.buttons["state.4"])
    XCTAssertTrue(app.buttons["state.4"].isSelected)
    tap(app.buttons["state.2"])
    capture("LoadingCard")
  }

  func testAllExamples() {
    let app = start()
    capture("Library")
    for name in ["CheckboxList","CheckboxListItem","EmptyState","Skeleton","IconButton","CheckboxInput","AlertDialog","BottomSheet","HStack","VStack","Switch","Selector","Badge","Divider","ProgressBar","Button","TextInput","Avatar","Banner","Heading","Text","Card","Icon","Item","ListItem","AvatarStatusDot","Thumbnail"] {
      let cell = app.buttons["sample." + name]
      for _ in 0..<4 {
        if cell.exists && cell.isHittable { break }
        app.swipeUp()
      }
      tap(cell)
      XCTAssertTrue(app.staticTexts["detail." + name].waitForExistence(timeout: 4))
      tap(app.buttons["state.1"])
      XCTAssertTrue(app.buttons["state.1"].isSelected)
      capture("Detail-" + name)
      if name == "Button" {
        tap(app.buttons["저장하기"])
        XCTAssertTrue(app.staticTexts["feedback"].exists)
      }
      tap(app.buttons["reset"])
      XCTAssertTrue(app.buttons["state.0"].isSelected)
      tap(app.navigationBars.buttons.firstMatch)
    }
  }

  func testSearchAndTheme() {
    let app = start()
    tap(app.buttons["settings"])
    tap(app.buttons["mode"])
    tap(app.buttons["다크"])
    tap(app.buttons["palette.Matcha"])
    tap(app.buttons["done"])
    let search = app.textFields["search"]
    tap(search)
    search.typeText("Heading")
    openSample("Heading", in: app)
    tap(app.switches["long"].switches.firstMatch)
    let title = app.staticTexts["detail.Heading"]
    let height = title.frame.height
    XCTAssertTrue(app.buttons["settings"].label.contains("Matcha"))
    capture("Heading")
    tap(app.buttons["settings"])
    tap(app.buttons["size"])
    tap(app.buttons["접근성 최대"])
    tap(app.buttons["done"])
    XCTAssertTrue(app.staticTexts["detail.Heading"].waitForExistence(timeout: 3))
    capture("Large")
    XCTAssertGreaterThan(title.frame.height, height * 1.2)
  }

  func testThemeListAndCategory() {
    let app = start()
    tap(app.buttons["입력"])
    XCTAssertTrue(app.buttons["sample.TextInput"].exists)
    XCTAssertFalse(app.buttons["sample.Avatar"].exists)
    tap(app.buttons["전체"])
    tap(app.buttons["settings"])
    for name in ["Default", "Butter", "Chocolate", "Gothic", "Matcha", "Neutral", "Stone", "Y2k"] {
      let choice = app.buttons["palette." + name]
      tap(choice)
      XCTAssertTrue(choice.isSelected)
    }
    tap(app.buttons["done"])
    XCTAssertTrue(app.buttons["settings"].label.contains("Y2k"))
  }

  func testDisplayControls() {
    let app = start()
    openSample("Badge", in: app)
    tap(app.buttons["state.13"])
    XCTAssertTrue(app.staticTexts[".yellow"].exists)
    tap(app.navigationBars.buttons.firstMatch)
    openSample("Divider", in: app)
    tap(app.buttons["state.3"])
    tap(app.switches["strong"].switches.firstMatch)
    capture("Vertical")
    tap(app.buttons["state.4"])
    capture("Bleed")
    tap(app.navigationBars.buttons.firstMatch)
    openSample("ProgressBar", in: app)
    tap(app.buttons["최대 50"])
    XCTAssertTrue(app.staticTexts["진행량 50 / 50"].exists)
    app.sliders["amount"].adjust(toNormalizedSliderPosition: 0.4)
    capture("Adjusted")
    tap(app.buttons["state.5"])
    XCTAssertFalse(app.sliders["amount"].exists)
    let reduce = app.switches["reduce"].switches.firstMatch
    if reduce.isEnabled { tap(reduce) }
    XCTAssertEqual(reduce.value as? String, "1")
    capture("Reduced")
    tap(app.buttons["reset"])
    XCTAssertTrue(app.staticTexts["진행량 64 / 100"].exists)
  }

  func testControlAccessibility() throws {
    let app = start()
    for sample in ["Switch", "Selector"] {
      openSample(sample, in: app)
      XCTAssertTrue(app.staticTexts["detail." + sample].waitForExistence(timeout: 4))
      try app.performAccessibilityAudit(for: [.sufficientElementDescription, .trait])
      tap(app.navigationBars.buttons.firstMatch)
    }
    tap(app.buttons["settings"])
    XCTAssertTrue(app.buttons["size"].waitForExistence(timeout: 4))
    try app.performAccessibilityAudit(for: [.sufficientElementDescription, .trait])
  }

  func testToggleAndSettings() {
    let app = start()
    openSample("Switch", in: app)
    let toggle = app.switches["notify"].firstMatch
    XCTAssertTrue(toggle.label.contains("업데이트 알림"))
    tap(toggle)
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    capture("SwitchOn")
    tap(app.buttons["state.2"])
    XCTAssertFalse(toggle.isEnabled)
    tap(app.buttons["state.3"])
    XCTAssertFalse(toggle.isEnabled)
    tap(app.buttons["state.5"])
    XCTAssertTrue(toggle.label.contains("업데이트 알림"))
    tap(app.navigationBars.buttons.firstMatch)
    tap(app.buttons["settings"])
    capture("Settings")
    tap(app.switches["snippets"].firstMatch)
    tap(app.buttons["done"])
    openSample("Switch", in: app)
    XCTAssertFalse(app.staticTexts["SwiftUI 사용 예"].exists)
    tap(app.buttons["settings"])
    tap(app.buttons["기본값으로 재설정"])
    tap(app.buttons["done"])
    XCTAssertTrue(app.staticTexts["SwiftUI 사용 예"].waitForExistence(timeout: 3))
  }

  func testSelectorAndKeyboard() {
    let app = start()
    openSample("Selector", in: app)
    let team = app.buttons["team"]
    XCTAssertTrue(team.label.contains("담당 팀"))
    tap(team)
    XCTAssertFalse(app.buttons["운영팀"].isEnabled)
    tap(app.buttons["Design"])
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    capture("Selected")
    tap(app.buttons["담당 팀 지우기"])
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 2회")
    tap(app.buttons["state.1"])
    tap(team)
    let search = app.textFields["팀 이름 검색"]
    tap(search)
    search.typeText("ios")
    XCTAssertTrue(app.buttons["iOS"].exists)
    XCTAssertFalse(app.buttons["Design"].exists)
    capture("Filtered")
    search.typeText("\n")
    XCTAssertTrue(app.staticTexts["feedback"].waitForExistence(timeout: 4))
    XCTAssertEqual(app.staticTexts["feedback"].label, "동작 실행 1회")
    XCTAssertEqual(team.value as? String, "iOS")
    for i in [2,3,4] {
      tap(app.buttons["state.\(i)"])
      XCTAssertFalse(team.isEnabled)
    }
  }

  func testLogin() {
    let app = start()
    tap(app.buttons["login"])
    tap(app.buttons["submit"])
    XCTAssertTrue(app.descendants(matching: .any)["invalid"].waitForExistence(timeout: 3))
    capture("LoginError")
    let email = app.textFields.firstMatch
    tap(email)
    email.typeText("demo@example.com")
    XCTAssertEqual(email.value as? String, "demo@example.com")
    tap(app.buttons["fill"])
    tap(app.buttons["submit"])
    XCTAssertTrue(app.buttons["submit"].label.contains("로그인 중"))
    capture("LoginLoading")
    XCTAssertTrue(app.descendants(matching: .any)["success"].waitForExistence(timeout: 6))
  }
}

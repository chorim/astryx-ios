// Copyright (c) Meta Platforms, Inc. and affiliates.

import Foundation
import Testing
@testable import Astryx

// The loading message comes from core's locale catalogs, so VoiceOver speaks
// it in the person's language.

@Test func theLoadingMessageIsLocalizedFromCoresCatalog() throws {
  func message(in locale: String) throws -> String {
    // SwiftPM may change a localization folder's case, so match it loosely.
    let resources = AstryxStrings.resourceBundle
    let name = try #require(resources.localizations.first { $0.lowercased() == locale.lowercased() })
    let path = try #require(resources.path(forResource: name, ofType: "lproj"))
    let bundle = try #require(Bundle(path: path))
    return bundle.localizedString(forKey: "@astryx.button.loading", value: nil, table: nil)
  }
  #expect(try message(in: "en") == "Loading")
  #expect(try message(in: "de") == "Wird geladen")
  #expect(try message(in: "pt-BR") == "Carregando")
  #expect(try message(in: "ja") != "Loading")
}

// Use the resource directly so view tests check the selected key and interpolation
// in every locale. Pin the translations separately, even on a single-language CI host.
enum ExpectedSpeech: String, CaseIterable {
  case loading = "button.loading"
  case required = "field.required"
  case optional = "field.optional"
  case clear = "textInput.clearLabel"
  case error = "input.statusButton.error"
  case thumbnail = "thumbnail.fallbackName"
  case open = "thumbnail.open"
  case remove = "thumbnail.remove"

  func text(in bundle: Bundle = AstryxStrings.resourceBundle) -> String {
    bundle.localizedString(forKey: "@astryx." + rawValue, value: nil, table: nil)
      .replacingOccurrences(of: "{label}", with: "Email")
      .replacingOccurrences(of: "{accessibleName}", with: "beach.jpg")
  }
}

@Test(arguments: ["en", "ko"])
func speechUsesLocalizedWordsAndArgumentOrder(language: String) throws {
  let url = try #require(AstryxStrings.resourceBundle.url(forResource: language, withExtension: "lproj"))
  let bundle = try #require(Bundle(url: url))
  let expected: [String] = language == "ko"
    ? ["로드 중", "필수", "선택 사항", "Email 지우기", "오류 세부 정보", "썸네일", "beach.jpg 열기", "beach.jpg 제거"]
    : ["Loading", "Required", "Optional", "Clear Email", "Error details", "Thumbnail", "Open beach.jpg", "Remove beach.jpg"]
  #expect(ExpectedSpeech.allCases.map { $0.text(in: bundle) } == expected)
}

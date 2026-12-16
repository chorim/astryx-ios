// Adapted from ../Templates/Login/LoginTemplate.swift
// Copyright (c) Meta Platforms, Inc. and affiliates.
import Astryx

struct LoginDemo: View {
  @Environment(\.astryx) private var style
  @State private var email = ""
  @State private var password = ""
  @State private var phase = Phase.ready
  enum Phase { case ready, invalid, loading, done }

  var body: some View {
    ScrollView {
      SwiftUI.VStack(spacing: 24) {
        Mark().foregroundStyle(style.tokens.color.accent).frame(width: 56, height: 56)
        Heading("Astryx", level: .v1)
        Card(padding: .v5) {
          SwiftUI.VStack(alignment: .leading, spacing: style.tokens.space.s4) {
            Heading("로그인", level: .v2)
            Text("예시 계정으로 로그인 흐름을 테스트하세요. 입력한 정보는 저장하거나 전송하지 않습니다.", color: .secondary)
            if phase == .invalid {
              Banner(status: .error, title: "이메일과 비밀번호를 입력하세요.")
                .accessibilityIdentifier("invalid")
            }
            if phase == .done {
              Banner(status: .success, title: "로그인 예제가 완료됐어요.")
                .accessibilityIdentifier("success")
            }
            TextInput(label: "이메일", value: email, type: .email, onChange: { email = $0; phase = .ready },
                      size: .lg, isDisabled: phase == .loading, placeholder: "demo@example.com")
            TextInput(label: "비밀번호", value: password, type: .password, onChange: { password = $0; phase = .ready },
                      size: .lg, onEnter: submit, isDisabled: phase == .loading, placeholder: "예시 비밀번호")
            Button(label: phase == .loading ? "로그인 중" : "로그인", variant: .primary, size: .lg,
                   isLoading: phase == .loading, width: .fill, onClick: submit)
              .accessibilityIdentifier("submit")
            Button(label: "예시 계정 채우기", variant: .ghost, isDisabled: phase == .loading, width: .fill) {
              email = "demo@example.com"
              password = "demo-only"
              phase = .ready
            }.accessibilityIdentifier("fill")
          }
        }
      }.padding(20).frame(maxWidth: 510).frame(maxWidth: .infinity)
    }
    .background(style.tokens.color.backgroundBody.ignoresSafeArea())
    .scrollDismissesKeyboard(.interactively)
    .navigationTitle("로그인 예제").navigationBarTitleDisplayMode(.inline)
    .task(id: phase) {
      guard phase == .loading else { return }
      do { try await Task.sleep(for: .seconds(2)) } catch { return }
      password = ""
      phase = .done
    }
  }

  private func submit() {
    guard phase != .loading else { return }
    phase = email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || password.isEmpty ? .invalid : .loading
  }
}

# Astryx for Apple platforms

> **Experimental. Canary only.** Part of `@astryxdesign/native`. APIs change
> without notice.

One Swift package with two products:

- **`Astryx`**: SwiftUI views painted with the theme's tokens, the theme
  environment, and core's localized messages. It is arm A of the AST-082
  experiment (pure native: platform views painted with Astryx's tokens).
- **`AstryxNative`**: contract types generated from core's component
  documentation, the wire a TypeScript logic core sends, and the logic host
  that runs one (arm C).

Page templates built from the views are a separate package with no products,
because templates are clone-only and never published.

## Swift Package Manager

Use the repository [root manifest](../../../Package.swift) for remote builds.
In Xcode, choose **File → Add Package Dependencies**, enter
`https://github.com/chorim/astryx-ios.git`, select **Branch** with `main`,
and add **Astryx** to your app target. Swift 6.0, iOS 17 or macOS 14 are
the minimum requirements. The first fetch includes the monorepo history.

For a Swift package, add the dependency and reference the product in your
target. This example assumes a source directory at `Sources/Example`.

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Example",
  platforms: [.iOS(.v17), .macOS(.v14)],
  dependencies: [
    .package(url: "https://github.com/chorim/astryx-ios.git", branch: "main")
  ],
  targets: [
    .target(name: "Example", dependencies: [
      .product(name: "Astryx", package: "astryx-ios")
    ])
  ]
)
```

Use `import Astryx` for SwiftUI. It includes the localized resource bundle
and re-exports the contracts. Clients that only need the contract types
and logic host can select `AstryxNative` instead. To pin a build, use a
specific revision or keep the app's Package.resolved in version control.

The catalog and templates use the local manifest in this directory. Use
one package location per app. Both manifests target the same sources.
When changing products, platforms, resources or test targets, keep both
manifests aligned and run `swift test` from the repository root and here.

## Layout

```text
apple/
├── Package.swift          # products Astryx and AstryxNative
├── Sources/
│   ├── Astryx/            # SwiftUI views (module Astryx)
│   │   ├── Theme/         # tokens, the theme environment, Dynamic Type
│   │   │   └── Generated/ # typed tokens and every published theme, generated; do not edit
│   │   ├── Resources/     # core's messages per locale, generated; do not edit
│   │   ├── Localization/
│   │   ├── Icon/          # Icon
│   │   ├── Avatar/        # Avatar
│   │   ├── Item/          # Item
│   │   ├── List/          # ListItem
│   │   ├── Text/          # Text
│   │   ├── Heading/       # Heading
│   │   ├── Button/        # Button
│   │   ├── AlertDialog/   # Native confirmation
│   │   ├── BottomSheet/   # Controlled sheet
│   │   ├── CheckboxInput/ # Tri-state selection
│   │   ├── CheckboxList/  # Controlled or independent checkboxes
│   │   ├── CheckboxListItem/ # Checkbox row with trailing content
│   │   ├── EmptyState/    # Empty results and next actions
│   │   ├── Skeleton/      # Decorative loading shapes
│   │   ├── IconButton/    # Icon-only action
│   │   ├── HStack/        # Horizontal layout
│   │   ├── VStack/        # Vertical layout
│   │   ├── Switch/        # Controlled Toggle
│   │   ├── Selector/      # Single selection
│   │   ├── TextInput/     # TextInput
│   │   ├── Thumbnail/     # Thumbnail
│   │   ├── Card/          # Card
│   │   └── Banner/        # Banner
│   └── AstryxNative/      # contracts, wire, logic host (module AstryxNative)
│       └── Generated/     # generated; do not edit
├── Tests/
│   ├── AstryxTests/
│   ├── AstryxScreenshotTests/ # draws nineteen components' key states on the iOS Simulator
│   └── AstryxNativeTests/
└── Templates/             # page templates to copy; its own package, never published
    ├── Package.swift      # no products; compiles and tests the templates
    ├── Login/             # LoginTemplate, from `astryx template login`
    └── Tests/
```

Each component's Swift spec sits beside its core spec, at
`docs/specs/components/<ComponentRoot>/<Name>.swift.spec.md`.

- **`Sources/Astryx/<Name>/`** holds one folder per component, named as in
  `packages/core/src/<Name>/`. Each view has core's component name in the
  `Astryx` module (`Button`, `Text`), which re-exports SwiftUI and the
  generated contracts, so an app file writes `import Astryx` alone. In a file
  that also imports SwiftUI, write `Astryx.Button` and `SwiftUI.Button`. A
  component's parameters use core's prop names
  and values (`variant: .primary`, `size: .lg`, `isLoading`), so code reads
  the same across web and native. Every view with a core contract takes its
  generated `<Name>Props` (AST-093 FR5) and has a labeled initializer that
  builds the same props; `Banner` has no native contract yet (the generated
  contracts do not include it), so its parameters are hand-written.
- **`Templates/`** holds one folder per page template, named after the
  `astryx template` id. Templates are clone-only, as on the web: you copy a
  template's folder into your app and own it from then on. They are a
  separate package with no products, so nothing imports them, and
  `@astryxdesign/native` leaves them out of its npm package. A template is
  built only from `Astryx` views and SwiftUI layout, and matches the web
  template's content and states. Rules a template needs, such as validation,
  live in a plain value type beside the view so tests can check them without a
  screen.

## Use it

Depend on the `Astryx` product. To start from a template, copy its folder,
such as `Templates/Login/`, into your app's sources; it then belongs to your
app.

```swift
import Astryx

@main
struct DemoApp: App {
  var body: some Scene {
    WindowGroup {
      LoginTemplate().astryxTheme() // copied from Templates/Login/
    }
  }
}
```

`astryxTheme(_:)` paints a subtree with a theme; without it, components use
core's default theme. Either way they follow Dark Mode and the person's text
size.

On iOS and iPadOS 26 and later, a `Button` in a navigation bar or toolbar draws
no fill of its own, so the bar's Liquid Glass shows, and `astryxFloating()` on
a container of controls over scrolling content gives its Buttons the system's
glass. A `variant` keeps its meaning in glass, and Reduce Transparency or
Increase Contrast draws a solid token fill instead. Elsewhere, and on macOS,
Buttons keep their token look.

## Theme tokens

Components read every color, size, and font from the `astryx` environment
value, never from a constant of their own. `astryx.tokens` holds the theme's
tokens in the current mode as typed members (`tokens.color.textPrimary`,
`tokens.space.s4`, `tokens.font.body.size`), so a misspelled token fails to
compile. Font tokens come grouped: each type style (`tokens.font.body`,
`tokens.font.heading1`) holds its `size`, `weight`, and `leading`, and
`tokens.font.family`, `.size`, and `.weight` hold the scales. Text sizes grow
with Dynamic Type. An app reads the same members for its own SwiftUI layout,
such as stack spacing (`astryx.tokens.space.s4`).

`Icon(.search)` draws a shared icon name as the platform's SF Symbol, at
core's icon size and color, hidden from VoiceOver unless it has a `label`.
`IconName` holds every built-in name as a static member; a theme maps a name
to another symbol or to an image the app ships, or registers a
`<library>:<name>` name, with
`Theme(…, icons: ["acme:rocket": "airplane", "close": .assetName("brand.close")])`.
An asset the app does not ship stops a development build with a message that
names it, and draws nothing in a release build.

Font families come from the theme's `font-family-*` stacks: the first family
the device has wins, and a system family such as `-apple-system` or
`sans-serif` is the system font. Icons use core's shared icon names
(`success`, `warning`, …), drawn as an SF Symbol by default; a theme replaces
one with `Theme(…, icons: ["success": "checkmark.seal.fill"])`.

`Sources/Astryx/Theme/Generated/` is written by the Swift theme generator
(`../specs/swift/library/theme-generator.md`) from core's own resolver, light
and dark:

- `Tokens.swift`: the typed token surface, from core's token names.
- One `<Name>Theme.swift` per theme, declaring `Theme.<name>`: core's
  defaults (`.default`) and every published theme package (`.butter`,
  `.chocolate`, `.gothic`, `.matcha`, `.neutral`, `.stone`, `.y2k`).

```swift
LoginTemplate().astryxTheme(.neutral)
```

Regenerate after a theme or core token change:

```sh
pnpm -F @astryxdesign/native generate:swift-ios
```

A product generates its own theme the same way, from its theme's module and
export:

```sh
node packages/native/scripts/swift-ios-theme.mjs --theme ./src/acmeTheme.ts#acmeTheme --out ./Sources/Theme
```

The generator reads the CSS forms its spec lists
(`specs/swift/library/theme-generator.md`, G7): hex and named colors, `rgb()`,
`hsl()`, `hwb()`, Lab, LCH, OKLab, OKLCH, `color()` in the listed spaces,
`color-mix()`, and relative colors (wide-gamut colors kept as Display P3),
lengths with `calc()`, and `[light, dark]` tuples. A value it can only
approximate, such as a color outside Display P3 (clipped, as browsers draw it),
prints a warning after the run; a value with no static form, such as
`currentColor` or `50%`, takes core's default for that token with a warning, or
stops the run when core has none. A form the generator does not read yet stops
the run, saying so. Add `--strict` to fail on any warning.

A theme's local tokens are not generated yet; the generator names each one it
leaves out.

**Fonts.** A theme's font families are carried as data. Astryx never bundles
a font: a component walks the theme's family list in order and uses the first
family the app has registered; a system family in the list (such as
`-apple-system` or `sans-serif`) is the system font, and a list with no
registered family falls back to the system font. To draw a theme's brand face, bundle and register it
in the app. Faces the published themes name (body, heading, code):

| Theme        | Faces to bundle                            |
| ------------ | ------------------------------------------ |
| `.default`   | none (system fonts)                        |
| `.butter`    | Outfit, JetBrains Mono                     |
| `.chocolate` | Albert Sans, Fraunces, JetBrains Mono      |
| `.gothic`    | Fustat, JetBrains Mono                     |
| `.matcha`    | DM Sans, Playwrite US Trad, JetBrains Mono |
| `.neutral`   | Figtree                                    |
| `.stone`     | Figtree, Montserrat, JetBrains Mono        |
| `.y2k`       | Poppins, JetBrains Mono                    |

The same command writes
`Sources/Astryx/Resources/<locale>.lproj/Localizable.strings` from core's
locale catalogs, so words the components speak to assistive technology, such
as a loading button's "Loading", follow the person's language. Tests in
`@astryxdesign/native` fail when either committed output drifts from core.

## Working on it

On a Mac with Xcode or the Swift command-line tools:

```sh
cd packages/native/apple
swift test                 # both products
cd Templates && swift test # templates, against the Astryx product
```

Both packages also declare macOS 14 so they build and test on a Mac without a
simulator; iOS 17 is the target. Open `Templates/Package.swift` in Xcode to
run `LoginTemplate` in an iOS simulator through its preview.

To add a component, create `Sources/Astryx/<Name>/<Name>.swift` declaring
`<Name>` with core's prop names, writing `SwiftUI.<Name>` wherever it means the
system type, read its tokens from `astryx`, and add tests under
`Tests/AstryxTests/`. To add a template, create
`Templates/<Name>/<Name>Template.swift` from the output of
`astryx template <id>`, with tests under `Templates/Tests/`. Add a new
component's key states to `Tests/AstryxScreenshotTests/ScreenshotTests.swift`.

## Screenshots

`Tests/AstryxScreenshotTests/` draws CheckboxList, CheckboxListItem, EmptyState, Skeleton, IconButton, CheckboxInput, HStack, VStack, Switch, Selector, Badge, Divider, ProgressBar, Button, TextInput, Text, Heading, Card and
Banner in their key states, in
light and dark, on the iOS Simulator, and Card also with Increase Contrast on
and at the largest text size; each state must draw something over the body
background.
CI uploads them as the `native-screenshots-<head sha>` artifact of the
`test-native-swift` job, also when a test fails, one PNG per state drawn at
`apple/<Component>/<state>-<light|dark>.png`. To write them locally, run the
tests on an iOS Simulator with `TEST_RUNNER_ASTRYX_SCREENSHOT_DIR` set to a
directory.

## Status and layout examples

Open [AstryxCatalog](Catalog/AstryxCatalog.xcodeproj) to explore the controls.
The views below also accept generated props and render through AstryxNodeView.

    Badge(variant: .success, label: "Synced")
    Astryx.Divider(label: "or", variant: .strong, isFullBleed: true)
    ProgressBar(label: "Sync", value: 72, max: 100, hasValueLabel: true,
                marks: [.init(value: 50, label: "Halfway")])

- Badge uses a single line and retains the full name when truncated.
- Use SwiftUI.Divider for the system separator. Astryx.Divider hides an empty
  caption and keeps "0". Full bleed offsets the nearest Astryx Card padding
  along the rule axis. Supply a bounded height for vertical separators.
- ProgressBar defaults to 0 of 100. Nonfinite input and nonpositive totals
  resolve to zero progress. Finite values and targets clamp to the track.
  Nonfinite targets are omitted. An indeterminate task hides values and marks.
  Reduce Motion replaces travel with a pulse. The reducedMotion() modifier
  previews this without turning off a device preference.
- Scope follows the generated Apple contracts. Web-only rich badge content
  and custom value formatter callbacks are outside those contracts.

## Selection lists and placeholders

These views are available in SwiftUI. There are no generated wire contracts
for them. This example shows all four in one preview.

```swift
import Astryx

struct ChannelSettings: View {
  @State private var selected = ["mail"]

  var body: some View {
    SwiftUI.VStack(spacing: 16) {
      CheckboxList(label: "알림 수신 방법", items: [
        CheckboxListItem(label: "이메일", value: "mail"),
        CheckboxListItem(label: "문자", value: "sms")
      ], value: selected, hasDividers: true) { selected = $0 }
      EmptyState(title: "등록된 일정이 없어요", description: "새 일정을 추가해 보세요.", icon: "calendar")
      Skeleton(width: 160, height: 20, radius: .rounded)
    }.padding()
  }
}
```

- With a selection array, use a distinct string value for each row. A row
  without a key is disabled. New selections append to the array, removals
  preserve the order of other keys, and the owner commits the result.
  For asynchronous saves, the owner tracks pending keys and passes isLoading
  to each affected item. The Swift API uses synchronous change callbacks.
- Without a selection array, set isChecked and onCheck on each item. A tap
  on an indeterminate item proposes true. Use endContent for a badge or an
  independent action. The catalog computes its select-all state from the
  three selected channel keys.
- EmptyState presents the title as a heading. Supply an optional description,
  decorative icon and trailing actions builder. Compact mode and accessibility
  text sizes stack the actions. For a dynamic search, the host owns any
  announcements to assistive technology.
- Skeleton uses points for fixed dimensions and the proposed size otherwise.
  Give flexible shapes finite bounds. Set index for a staggered pulse.
  The Swift theme has no duration token, so each direction uses the core
  default of 550 ms. The system Reduce Motion setting always wins.
  Shapes ignore hits and stay hidden from VoiceOver. Label the loading
  region once on its parent.

## Compact actions, checkboxes and modal presentations

These four SwiftUI views have no generated wire contracts. Use them from
Swift code. Unknown wire nodes keep the standard placeholder. The catalog
UI tests exercise the modal windows separately from package screenshots.

    import Astryx

    struct SelectionActions: View {
      @State private var selection: CheckboxInput.Value = .indeterminate
      @State private var showingFilters = false
      @State private var confirming = false

      var body: some View {
        Astryx.HStack(gap: .v3, vAlign: .center) {
          IconButton(label: "Filter", icon: "search") { showingFilters = true }
          CheckboxInput(label: "Select all", value: selection) {
            selection = .init($0)
          }
          Astryx.Button(label: "Clear") { confirming = true }
        }
        .background {
          AlertDialog(isOpen: confirming, onOpenChange: { confirming = $0 },
                      title: "Clear selection?", description: "All items will be deselected.",
                      actionLabel: "Clear") {
            selection = false
            confirming = false
          }
          BottomSheet(isOpen: showingFilters, onOpenChange: { showingFilters = $0 },
                      label: "Filters", height: .hug) {
            Astryx.Button(label: "Done") { showingFilters = false }
          }
        }
      }
    }

Keep both presenters mounted. The system controls alert layout and dismisses
on activation. Set the owner's flag to false in onAction. Cancellation calls
onOpenChange(false). While busy the confirmation label changes to the loading
message and cancellation remains available. The native alert uses system
button roles and does not implement inline HTML or fixed-width rendering.

A sheet with purpose .info allows interactive dismissal. A .form requires
an explicit close or submit. For .required, provide an explicit completion
action in the content. On iOS, .hug measures content, .capped offers medium
and large detents, and .tall uses large. The OS manages the scrim and drag
behavior. Keep draft form values separate until the user applies them.

IconButton requires a meaningful accessible label. It reuses Button's tap
target and loading guard. CheckboxInput accepts .checked, .unchecked and
.indeterminate. Wrap an existing Bool in .init(value). The first tap on a
mixed selection proposes true. The parent commits each change.

### Local integration and migration

In Xcode, add the local package at packages/native/apple to an iOS 17+
app, link the Astryx product and import Astryx. SwiftPM includes its resource
bundle. When migrating, qualify system stacks as SwiftUI.HStack and
SwiftUI.VStack. Existing Button initializers stay unchanged. For remote use, follow the
branch-based installation instructions above.
The native package manifest in packages/native/package.json currently says
0.1.0 and canary only. That number does not identify a stable Swift release.
Preserve the repository [MIT notice](../../../LICENSE) and source attribution
when redistributing the package.

## Stacks

Qualify Astryx.HStack and Astryx.VStack when importing both modules.
Use SwiftUI.HStack and SwiftUI.VStack for the system stacks.

    Astryx.VStack(gap: .v3, padding: .v4, hAlign: .start) {
      Heading("Design review", level: .v3)
      Astryx.HStack(gap: .v2, vAlign: .center, wrap: .wrap) {
        Badge(variant: .purple, label: "Design")
        Astryx.Text("Thursday at 2 PM")
      }
    }

- Gap and padding use theme space steps and default to zero. Edge values
  override axis values, which override padding. Inline edges follow RTL.
- Stacks use the available finite space for alignment. A row uses hAlign
  for the main axis and a column uses vAlign. Explicit axis names override
  justify and align. Defaults are start on the main axis and stretch across it.
- The default is a single line. Wrap and wrapReverse need a finite width
  for rows or height for columns. isScrollable scrolls on the main axis
  for one line and across lines for wrapped content.
- Supply SwiftUI children in the builder. AstryxNodeView renders wire
  children in source order with their original keys, including unsupported placeholders.

## Settings controls

The catalog settings sheet uses Switch for example visibility and Selector
for appearance and type size. The parent owns each value. Run this example
inside an Astryx-themed view.

    import Astryx

    struct SettingsExample: View {
      @State private var enabled = true
      @State private var team: String?

      var body: some View {
        SwiftUI.VStack {
          Switch(label: "Notifications", value: enabled, onChange: { enabled = $0 })
          Astryx.Selector(label: "Team",
            options: [.init(value: "design", label: "Design"), .init(value: "ios", label: "iOS")],
            value: team, onChange: { team = $0 }, hasClear: true, hasSearch: true)
        }
      }
    }

- Use Astryx.Selector to avoid ambiguity with the Objective-C selector type.
  Option values are stable identities. The first duplicate wins. Selecting
  the current value or a disabled option emits no change.
- The labeled initializer reports a cleared selection as nil. The generated
  SelectorProps callback takes a String, so pass a separate onClear closure
  when using that initializer. The wire event carries JSON null. An empty
  string remains a valid option value.
- A disabled, busy or unobserved control rejects edits. Selector also supports
  read-only display. A visually hidden label remains available to VoiceOver.
- Search uses a sheet. Return selects the first enabled match and Escape
  dismisses the sheet. Plain selection uses the system menu. SwiftUI manages
  menu placement, switch geometry and keyboard focus. The loading indicator
  is adjacent to the switch. Provide localized placeholder and searchPlaceholder
  strings when supporting additional languages beyond Korean and English.

## Not here yet

- Pixel and behavior parity with the web components has not been measured.
- Theme-local tokens and platform theme entries
  (`defineNativeTheme`, reserved as `Theme.native`) are not wired in.

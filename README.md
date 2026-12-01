# RevragEmbed for iOS

Adds the Revrag AI voice agent to your iOS app: a floating widget your users tap to talk to the agent.

Full integration guide: [docs.revrag.ai/embed/integration/ios](https://docs.revrag.ai/embed/integration/ios)

## Requirements

- iOS 16 or later
- Xcode 26 or later
- Swift or Objective-C

## Installation

The SDK is distributed with Swift Package Manager.

### Xcode

1. File → Add Package Dependencies…
2. Enter `https://github.com/RevRag-ai/embed-ios`
3. Choose **Up to Next Major Version** from `1.0.0`, then add the `RevragEmbed` library to your app
   target.

### Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/RevRag-ai/embed-ios.git", from: "1.0.0")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: [.product(name: "RevragEmbed", package: "embed-ios")]
    )
]
```

Coming from a beta: a version rule that starts at `1.0.0-beta.1` already includes 1.0.0, so the next
package update (File → Packages → Update to Latest Package Versions) moves your app to it.

### Apps that use CocoaPods

Keep your Podfile and add the package with Swift Package Manager as above; the two work side by
side. If your Podfile already includes LiveKit, move LiveKit to Swift Package Manager too, or your
app will contain two copies of it.


## Microphone permission

Add `NSMicrophoneUsageDescription` to your app's `Info.plist`. iOS shows it when it asks for the
microphone:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Lets you talk to the voice assistant during a call.</string>
```

## Quick start

```swift
import RevragEmbed

// 1. At app launch. Returns false when the SDK can't reach Revrag (for example offline):
//    then call it again later, for example when the app returns to the foreground.
await EmbedSDK.shared.initialize(apiKey: "YOUR_API_KEY")

// 2a. SwiftUI: once on the root view, then each screen names itself
ContentView().embedProvider()
HomeView().embedScreen("Home")

// 2b. UIKit: once per window scene. Screens are named after their view controller, and a
//     call ends when the screen changes unless both screens are in one continuous group
//     (see "Screen names"). Call setCurrentScreen only to choose the names yourself.
let handle = EmbedSDK.shared.attach(to: windowScene)

// 3. Identify the user, after every login
EmbedSDK.shared.event(.userData, data: ["app_user_id": "u_123"])

// 4. On logout or account change
await EmbedSDK.shared.clearUserSession()
```

A user id sent before `initialize` has succeeded is kept, and the SDK sends it once `initialize`
succeeds. A call needs both a successful `initialize` and a user id.

Objective-C:

```objc
@import RevragEmbed;

[REEmbedSDK.shared initializeWithApiKey:@"YOUR_API_KEY" completionHandler:^(BOOL started) {}];
REOverlayHandle *handle = [REEmbedSDK.shared attachTo:windowScene];
[REEmbedSDK.shared event:REEventKey.userData data:@{@"app_user_id": @"u_123"}];

// On logout or account change
[REEmbedSDK.shared clearUserSessionWithCompletionHandler:^(BOOL hadUser) {}];
```

## Screen names

The widget's screen rules, the agent's view of the app and its call follow the name of the screen
the user is on. The SDK picks that name from the first source that applies:

1. `.embedScreen("Name")` on a SwiftUI view that is on screen.
2. The struct name the SwiftUI build step writes (see below).
3. The view controller in front: a navigation controller passed to `attach` names its screens by
   their title; any other screen is named after its class without "ViewController"
   (`CheckoutViewController` → `Checkout`), or after the SwiftUI view a `UIHostingController`
   shows. Tab bars, navigation and split views are looked through to the screen they show;
   alerts and small popovers are part of the screen under them.

Call `handle.setCurrentScreen("Name")` to choose the names yourself. The first call turns the
automatic names off for the rest of the session, so an app that names screens names all of them.
Make the first call right after `attach`: if it comes later, for example from `viewDidAppear`, the
screen showing at launch is first reported under its automatic name.
Name a place inside a screen that has no view controller of its own (a segment, a tab drawn by
the screen itself, a web page) with `setSubScreen`.

Moving to another screen ends a call, unless both screens are in one `.continuous` group of
`EmbedButtonVisibilityConfig`. Put the screens a call should continue across, such as the tabs
of a tab bar, in one continuous group:

```swift
let rules = EmbedButtonVisibilityConfig(groups: [
    EmbedButtonGroupConfig(id: "tabs", screens: ["Home", "Search", "Profile"], continuity: .continuous)
])
let handle = EmbedSDK.shared.attach(to: windowScene, visibilityConfig: rules, accentColor: nil,
                                    navigationController: nil)
```

A group also decides where the widget shows: once you configure a group, the widget hides on a
screen that is in no group, and a call ends there. List every screen the widget should show on,
using the names the console prints.

To see the names the SDK picks, run the app from Xcode: each screen change prints a line such
as `[RevragEmbed] screen Home#1 → Search#2 (auto) …`.

## SwiftUI screen reading (build step)

For SwiftUI screens, the agent reads your views through a build step that the SDK package
carries (`tools/` in the package). UIKit apps don't need it. Add it once:

1. Build your app once, so Xcode downloads the package.
2. From the folder that holds your `.xcodeproj`, run:

   ```bash
   SETUP=$(ls -t ~/Library/Developer/Xcode/DerivedData/*/SourcePackages/artifacts/*/RevragEmbed/tools/setup.py 2>/dev/null | head -1)
   if [ -z "$SETUP" ]; then echo "RevragEmbed not found: build your app in Xcode once, then run this again."
   else echo "Using $SETUP"; python3 "$SETUP" --project YourApp.xcodeproj --target YourApp --sources YourApp; fi
   ```

   `--sources` is your app's Swift folder, relative to the project folder. The command uses the
   package you built most recently and prints its path. It edits only `project.pbxproj`; your Swift
   files are never changed (the build compiles rewritten copies). With several app targets, run it
   once per target.

The step rewrites the Swift files of your app target. SwiftUI views in your own local Swift
packages can opt into the [package build plugin](Tools/SwiftUILiveTree/package-targets.md).

If your packages live somewhere else (for example `-clonedSourcePackagesDirPath` on CI), set the
build setting `REVRAG_LIVE_TREE_INSTRUMENTER` to the full path of
`tools/revrag-live-tree-instrument`. If the build can't find the tool, it stops with
`error: RevragEmbed SwiftUI build tool not found.` and says where it looked. After updating the
SDK, clean the build folder once (Product → Clean Build Folder), so every file is rewritten by
the new version of the tool. To remove the step,
run the same command with `--uninstall` instead of `--sources YourApp`, for each target.

### SwiftUI overlays

The agent doesn't read what an `.overlay` covers, because the user can't see it either. When the
SDK can measure the area an overlay draws, only that area counts as covered. Otherwise the
overlay's whole frame counts, so a mostly transparent overlay, such as a toast container that
fills the screen, can hide the whole screen from the agent. While a debugger is attached, the SDK
names such an overlay in the console, once per launch:

```text
[RevragEmbed] Screen content was filtered out under the unmeasured .overlay at ToastHost.swift:12:9. See SwiftUI overlays in the SDK README.
```

Open that line and find your case:

1. **The overlay hides the content from the user too**, such as a loading screen or an opaque
   cover. No change is needed.
2. **The content under the overlay stays visible, and taps should reach it**, such as a watermark
   or a gradient. End the overlay's content with `.allowsHitTesting(false)`, as the only statement
   in the closure:

   ```swift
   .overlay { Watermark().allowsHitTesting(false) }
   ```

   This also changes what the user can tap: the overlay stops receiving taps.
3. **The overlay sometimes shows something the user can tap**, such as a toast or a banner. The
   SDK measures it when all three hold:
   - The closure holds one view and nothing else: `.overlay { ToastHost() }`.
   - That view's `body` is a `ZStack` followed only by `.frame`, `.animation` or
     `.allowsHitTesting`, with at least one `.frame`.
   - The build step rewrites the view's file. It rewrites the Swift files in the folder you passed
     as `--sources`. For a file in your own Swift package, opt the package into the
     [package build plugin](Tools/SwiftUILiveTree/package-targets.md).

   ```swift
   struct ToastHost: View {
       let toast: Toast?

       var body: some View {
           ZStack {
               if let toast { ToastView(toast: toast) }
           }
           .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
       }
   }
   ```
4. **The overlay's view comes from another package.** If that package ships source, its maintainer
   can opt it into the package build plugin. If it ships compiled, the SDK can't measure it. When
   the overlay is decorative and your app makes the `.overlay` call, case 2 still applies.

## Documentation and support

- Integration guide: https://docs.revrag.ai/embed/integration/ios
- What changed in each version: [CHANGELOG](CHANGELOG.md)
- Questions: contact@revrag.ai

## License

See [LICENSE](LICENSE). Third-party software in the SDK: [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES.md).

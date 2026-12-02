# Changelog

## 1.1.1-beta.1

A pre-release for testing. Its frameworks report version `1.1.1-beta.1`, which App Store upload
may reject; ship your app with 1.1.1.

### Fixed

- Apps whose minimum iOS is above 16.0 now pass TestFlight and App Store upload. In 1.0.0 and
  1.1.0, upload rejected `RevragEmbed.framework`: Xcode put a placeholder binary built for the
  app's minimum iOS into the app's copy of the framework, while its `Info.plist` said 16.0. If you
  added a build step that rewrites that `Info.plist`, remove it after updating.

## 1.1.0

### Changes since 1.0.0

- UIKit and mixed UIKit/SwiftUI apps get screen names without code. A screen is named after its
  view controller (`CheckoutViewController` → `Checkout`), or after the SwiftUI view a
  `UIHostingController` shows; tab bars, navigation and split views are looked through. Before,
  a UIKit app that did not call `setCurrentScreen` had one screen, "root", for the whole session.
- Once your app calls `setCurrentScreen`, the SDK names no screen itself for the rest of the
  session. Names from the SwiftUI build step now stop too.
- Live captions show their first line in full again. In 1.0.0 the top of the first line was cut off.

### Moving from 1.0.0

A call ends when the user moves to another screen, unless both screens are in one `.continuous`
group, as on Android. A UIKit app that did not name its screens had one screen, so its calls never
ended on navigation; with screen names, they do. To keep calls across screens, put those screens
in one continuous group (README, "Screen names").

## 1.0.0

First stable release of RevragEmbed for iOS. Requires iOS 16 or later and Xcode 26 or later;
distributed with Swift Package Manager only.

Integration guide: https://docs.revrag.ai/embed/integration/ios

### Changes since 1.0.0-beta.3

- The SwiftUI build step keeps apps building when they call their own `Text` methods after a
  `Text`, or use iOS 18 tab views, and still names those screens.
- SwiftUI views in your own Swift packages can opt into the build step with the
  [package build plugin](Tools/SwiftUILiveTree/package-targets.md).
- Screens under a mostly empty overlay of your app are read. While a debugger is attached, the
  console names an overlay that hides screen content from the agent (README, "SwiftUI overlays").
- The agent reads dates the way iOS 16 and 17 show them.
- After a launch without network, the SDK keeps fetching its configuration, so calls start once
  the network is back.
- A user id sent before `initialize` has succeeded is kept and sent once it succeeds. It used to
  be dropped, and calls were then refused for lack of a user.
- The widget keeps clear of a keyboard that was already open when it appeared.
- On small phones in landscape, a long caption no longer pushes the card's buttons off the screen:
  the caption gives up height and scrolls.

### Moving from a beta

A version rule that starts at a beta (`from: "1.0.0-beta.1"`) includes 1.0.0; update your packages
to move to it. No code changes are needed.

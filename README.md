# RevragEmbed for iOS

Adds the Revrag AI voice agent to your iOS app: a floating widget your users tap to talk to the agent.

## Requirements

- iOS 16 or later
- Xcode 26 or later
- Swift or Objective-C

## Installation

The SDK is distributed with Swift Package Manager.

### Xcode

1. File → Add Package Dependencies…
2. Enter `https://github.com/RevRag-ai/embed-ios`
3. Choose **Up to Next Major Version**, type `1.0.0-beta.1` as the version, then add the `RevragEmbed`
   library to your app target.

### Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/RevRag-ai/embed-ios.git", from: "1.0.0-beta.1")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: [.product(name: "RevragEmbed", package: "embed-ios")]
    )
]
```

The SDK is in beta. A version rule that starts at `1.0.0-beta.1` gets each later beta and moves to
1.0.0 when it ships. A rule that starts at `1.0.0` finds nothing until then.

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

// 1. At app launch
await EmbedSDK.shared.initialize(apiKey: "YOUR_API_KEY")

// 2a. SwiftUI: once on the root view, then each screen names itself
ContentView().embedProvider()
HomeView().embedScreen("Home")

// 2b. UIKit: once per window scene
let handle = EmbedSDK.shared.attach(to: windowScene)
handle.setCurrentScreen("Home")

// 3. Identify the user
EmbedSDK.shared.event(.userData, data: ["app_user_id": "u_123"])
```

Objective-C:

```objc
@import RevragEmbed;

[REEmbedSDK.shared initializeWithApiKey:@"YOUR_API_KEY" completionHandler:^(BOOL started) {}];
REOverlayHandle *handle = [REEmbedSDK.shared attachTo:windowScene];
[REEmbedSDK.shared event:REEventKey.userData data:@{@"app_user_id": @"u_123"}];
```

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

If your packages live somewhere else (for example `-clonedSourcePackagesDirPath` on CI), set the
build setting `REVRAG_LIVE_TREE_INSTRUMENTER` to the full path of
`tools/revrag-live-tree-instrument`. If the build can't find the tool, it stops with
`error: RevragEmbed SwiftUI build tool not found.` and says where it looked. After updating the
SDK, clean the build folder once (Product → Clean Build Folder), so every file is rewritten by
the new version of the tool. To remove the step,
run the same command with `--uninstall` instead of `--sources YourApp`, for each target.

## License

See [LICENSE](LICENSE).

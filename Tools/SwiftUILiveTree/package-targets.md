# Capturing Swift views in a local Swift package

The app build rule processes app-target sources. For package-owned views, opt the package target
into the SDK's `RevragSwiftUI` build plugin. The plugin compiles generated copies of selected
files. The customer's Swift views stay in their original locations. The release plugin uses the
same signed instrumenter as the app build rule. Xcode tracks each
original source, the selection file and the tool as build inputs. The source SDK builds the
instrumenter from its existing pinned tool package.

For Ice Cubes, both the tab toast and the ordinary post text renderer live in `DesignSystem`.
Add the **same SDK package dependency and version used by the app** to the DesignSystem manifest.
In its existing target declaration, append these entries to the corresponding arrays (the package
identity below assumes the distribution dependency is named `embed-ios`).

```swift
dependencies: [
    // existing products
    .product(name: "RevragEmbed", package: "embed-ios", condition: .when(platforms: [.iOS]))
],
exclude: ["Views/ToastOverlayView.swift", "Views/EmojiText.swift"],
// existing resources and Swift settings
plugins: [.plugin(name: "RevragSwiftUI", package: "embed-ios")]
```

Beside that package's `Package.swift`, create `RevragSources-DesignSystem.txt`. List one
target-relative Swift source per line. Use the target name in the filename for other modules.

```text
Views/ToastOverlayView.swift
Views/EmojiText.swift
```

SwiftPM's `exclude` removes these inputs from its ordinary compilation. The plugin emits one
replacement named `<original>.revrag.swift` per file. It reports a duplicate if an original is still a
compiler input. Resources, the module name and target membership stay with the package. The
generated file uses the original implementation on non-iOS destinations and Mac Catalyst.
To run an iOS baseline build, define `REVRAG_DISABLE_PACKAGE_CAPTURE` in the package target's
Swift compilation conditions for that configuration.
To remove the integration, remove the plugin, exclusions and selection file together.

For a custom overlay whose entire body is a `ZStack` followed by a layout frame, the rewriter
marks the stack bounds before the outer frame. The SDK uses that measurement when the marked
view is the overlay itself. An empty stack contributes no covered area. A displayed banner
contributes its measured bounds. Additional outer painting modifiers, such as a background,
retain the existing whole-overlay coverage behavior.

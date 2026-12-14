# Ted

Ted tells Greek myths aloud while a tapestry weaves itself on screen in step with the words. It is a native iOS app for winding down: something calm to look at while you listen.

## Open it in Xcode

The Xcode project is generated from `project.yml`.

```sh
brew install xcodegen
xcodegen generate
open Ted.xcodeproj
```

Then pick your team under Signing & Capabilities for the Ted target, and run on a device or simulator. iOS 18 or later.

## Tests

The weaving logic is a Swift package with no UI dependencies, so its tests run anywhere Swift does, including Linux:

```sh
swift test --package-path LoomKit
```

The app's own tests run in Xcode (Product > Test) or in CI, which builds the app and runs every test on each push.

## Where things are

- `docs/superpowers/specs/2026-12-14-mythic-loom-design.md`: the design.
- `docs/superpowers/plans/2026-12-14-mythic-loom.md`: the build plan.
- `docs/superpowers/mockups/`: the generator for the mockups and the first motif drawings.
- `CLAUDE.md`: what an agent needs to know before changing code.

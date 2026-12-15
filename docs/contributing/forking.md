# Making your own Spindle

You may take Spindle and make it your own. The licences are all you owe. The rules in [CONTRIBUTING.md](../../CONTRIBUTING.md) are what it takes to be merged here, not what a fork must be.

## Set up

1. Fork the repository on GitHub and clone your fork.
2. Add this repository as a second remote, so that you can take in later changes:

   ```sh
   git remote add upstream https://github.com/srandels/Spindle.git
   ```

3. Make your signing file:

   ```sh
   cp Config/Local.xcconfig.example Config/Local.xcconfig
   ```

   In it, set `BUNDLE_ID_PREFIX` to a reverse-domain prefix of your own, and `DEVELOPMENT_TEAM` to your Apple team id. Git ignores the file. The app's bundle id becomes `<your prefix>.spindle`.
4. To give the app another name on the Home Screen, change `CFBundleDisplayName` in `project.yml`.
5. Generate the project with `xcodegen generate`, and again whenever `project.yml` or the signing file changes.

## Add your own tradition

Follow [tradition.md](tradition.md), without the issue and the pull request. It touches only your folder, `Packs/Package.swift` and `Packs/Registry/Packs.swift`.

To make yours the default, put it first in the list in `Packs/Registry/Packs.swift`. The first tradition comes first on Home, and supplies the endless loom.

## Keep in step

```sh
git fetch upstream && git merge upstream/main
```

A tradition in a folder of its own does not collide with later changes here. Only the lines you added to the two shared files might. After merging, run `scripts/check content`.

## Offer it back

A tradition made this way can be offered here as it is: the same folder, and the same lines in the two shared files, as a pull request. Open an issue first. Leave out your changes to names and to the default.

## What you may use

- Code: the MIT licence, in [LICENSE](../../LICENSE).
- Stories, charts, pictures and contributed recordings: CC BY 4.0, in [LICENSE-CONTENT](../../LICENSE-CONTENT). Say who made them.
- The owner's recordings, whose credits files say `reserved`: keep them in your fork and use them yourself as you like. Ask first, by opening an issue, before you release them in an app or anywhere else, or use them commercially. The `NOTICE.md` in each `Narration/` folder has the terms ([the Greek one](../../Packs/Greek/Narration/NOTICE.md), for example). A story without its recording is read by the device's own voice. If you take them out, the tests that expect them will say so; change those tests in your fork.

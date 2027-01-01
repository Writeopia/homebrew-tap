# Writeopia Homebrew

```bash
brew install --cask writeopia/tap/writeopia
```

`writeopia` installs the native Mac app (macOS 26 or later), downloaded from
`https://writeopia.io/apps-download/mac/`. The app updates itself with Sparkle, so a plain
`brew upgrade` leaves it alone (`auto_updates true`). Use `brew upgrade --cask --greedy writeopia`
to upgrade it through Homebrew. That's also how people who have the older Compose desktop app,
which this cask installed before, move to the native app.

## How the cask is updated

Nobody edits `Casks/writeopia.rb` by hand. WriteopiaIos' release workflow publishes each DMG and
the Sparkle appcast (`https://writeopia.io/apps-download/mac/appcast.xml`). Every hour,
`.github/workflows/update-cask.yml` runs `scripts/update-writeopia-cask.sh`:

1. It reads the appcast and takes the release with the highest build.
2. If that version is newer than the cask's, it downloads the DMG and computes its sha256.
3. It rewrites the cask, checks it with `brew style`, and commits it to `main`.

Run the workflow by hand from the Actions tab to pick up a release at once, or run the script
locally and commit the result.

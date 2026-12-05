# Releasing

```
Scripts/release.sh 2026.1
```

The script bumps the version, archives, exports a Developer ID build, notarizes it, staples the ticket, re-zips the stapled app, and adds the release to `docs/appcast.xml`. It does not publish: it prints the `gh release create` and `git` commands to run, in the order that keeps the download live before the feed points at it.

`CFBundleVersion` is set to the same value as the marketing version, so there is only one number to track. Sparkle compares `CFBundleVersion`, which means a version that has shipped can never be rebuilt under the same name — ship a new version instead. The script refuses a version you have already tagged.

Release notes are required. If `docs/LocusTop-<version>.md` is missing, the script checks everything else first, then creates the empty file and stops so you can write them. A blank or whitespace-only file fails the next run. Sparkle renders Markdown, so headings, lists, code blocks and tables work. Notes live in `docs/` because that is where Sparkle fetches them from, alongside the appcast. The script links the file from the appcast and passes it to `gh release create` as the GitHub release description. It does not need committing first; it goes in with the release commit.

The script refuses to run unless the branch is clean, has an upstream, and is exactly in sync with it. The release tag has to land on the commit the build came from, which is impossible if there is unpushed work in the way.

If a release fails partway, undo the version bump and the appcast entry with `git checkout -- "Locus Top.xcodeproj/project.pbxproj" docs`.

## Testing a notarized build

```
Scripts/install-test-build.sh
```

Builds, notarizes, and staples the working tree as it is, without bumping the version or touching the appcast. It then quits the copy running from `/Applications`, moves that copy to the Trash, installs the new build in its place, and opens it. A Debug copy running from Xcode is left alone, because the running copy is matched by path rather than by bundle ID.

Use it for the things that only work in a real installed, signed build: the Sparkle update flow and Gatekeeper.

It needs `trash`, which is not part of macOS: `brew install trash`.

The build keeps whatever version the project currently has, so Sparkle may offer to replace it with a newer release.

## Versions and the beta channel

Versions are `YYYY.N` for a release and `YYYY.N.B` for a beta. Betas leading to `2026.4` are numbered `2026.3.1`, `2026.3.2` and so on: each sits above the `2026.3` release and below the `2026.4` it becomes. A year starts its betas at `YYYY.0.1` and its first release at `YYYY.1`.

```
2026.0.1    beta
2026.0.2    beta
2026.1      release
2026.1.1    beta
2026.2      release
```

The script reads the channel off the shape of the version, so the two cannot disagree. A three-part version is a beta: `generate_appcast` gets `--channel beta`, and the printed `gh release create` gets `--prerelease`.

Beta and release share one appcast. A beta item carries `<sparkle:channel>beta</sparkle:channel>`, which Sparkle only offers to updaters that ask for that channel by name, so everyone else sees releases only.

Opt a Mac into betas with "Get beta updates" in Settings, which writes the `ReceiveBetaUpdates` default.

A Mac already running a beta receives the next beta whether or not that default is set. Turning betas off from a beta build would strand it on that build until the next full release, with none of the fixes the betas in between carry. The first launch of a full release on a Mac that was running a beta asks whether to keep getting betas.

A beta cannot be promoted in place, because `CFBundleVersion` is the version: `2026.1.2` ships again as `2026.2`, rebuilt and re-notarized.

## One-time setup

### Developer ID Application certificate

Xcode → Settings → Accounts → your Apple ID → Manage Certificates → **+** → Developer ID Application. Only the account holder can create one. The certificate is per team, not per app, so the one the other Locus apps use covers this one too.

The app has no entitlements that need a provisioning profile, so there is no profile to create.

### Notarization credentials

Notarizing uses the team's App Store Connect API key, the same one the other apps' release scripts use. A Mac that has it saved in the Keychain uses that; any other Mac reads it from 1Password at the start of each run, where Touch ID asks once. A key read from 1Password is kept in a private temporary folder and deleted when the run ends, however it ends.

If the key isn't set up yet:

1. App Store Connect → Users and Access → Integrations → Team Keys → **+**, with the **Admin** role, and download the `.p8`. Apple only lets you download it once.
2. In 1Password, create an item named **Apple Developer Account Admin Key** in the **Private** vault, with the fields **Key ID** and **Issuer ID** (shown above the keys list), and attach `AuthKey_<Key ID>.p8`.
3. In 1Password → Settings → Developer, turn on **Integrate with 1Password CLI**, and install the CLI with `brew install 1password-cli`.

To keep the item somewhere else, set `LOCUS_ASC_OP_ITEM` to its reference, such as `op://Work/Some Other Item`.

#### Saving the key in the Keychain

A Mac that runs the scripts unattended, where nobody is there to answer the 1Password prompt, can keep the key in its Keychain instead. Save it once:

```
xcrun notarytool store-credentials BuzzingPixelNotary --key AuthKey_<Key ID>.p8 --key-id <Key ID> --issuer <Issuer ID>
```

From then on the scripts use the saved key and skip 1Password. To save it under another name, set `LOCUS_NOTARY_PROFILE` to that name.

### Sparkle signing key

This app shares the other Locus apps' key, which is what Sparkle recommends: the key identifies the publisher, not the app. Its public half is `SUPublicEDKey` in `LocusTop/SupportingFiles/Info.plist`, and the private half is in the login Keychain. To check that they match:

```
Scripts/sparkle-tools.sh generate_keys -p
```

The private key is the single point of failure for every app that shares it: losing it means no installed copy can ever be updated again. Its backup is already made.

`sparkle-tools.sh` downloads Sparkle's command line tools into `build/tools/` if they aren't there yet, then runs the one you name. With no arguments it prints the directory holding them, which is how `release.sh` uses it. The version it downloads is pinned to the Sparkle version the app links, and the tarball is checked against a pinned SHA-256.

### GitHub Pages

Repo Settings → Pages → deploy from branch `main`, folder `/docs`. That serves the appcast at `https://tjdraper.github.io/locus-top/appcast.xml`, which is the `SUFeedURL` baked into every build. Until it is live, "Check for Updates…" reports an error.

If the feed ever moves to a custom domain, add it to the same Pages site rather than changing `SUFeedURL`. GitHub redirects the old URL, so installs already in the wild keep updating.

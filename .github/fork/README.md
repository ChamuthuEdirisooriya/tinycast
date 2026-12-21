# Tinycast Plus

This branch is upstream Tinycast plus a **Move pasted items to the top** setting (Settings →
Clipboard). It builds as **Tinycast Plus** (`com.tinycast.app.plus`), which installs beside upstream
Tinycast, keeps its own settings and history, and updates only from this fork's releases.

## How it stays current

[`fork.yml`](../workflows/fork.yml) runs daily. When upstream publishes a new stable release
`vX.Y.Z`, it merges that release into this branch, runs lint, the Model purity check and the test
suite (failing only on a test that passes on upstream), builds a signed Release app and publishes it
here as release `X.Y.Z`. The installed app finds it on its daily update check, which accepts only an
archive named exactly `Tinycast-X.Y.Z.zip`.

A merge conflict or a new test failure stops the run before anything is pushed or published, and
GitHub emails the failure. Resolve it on this branch, push, then use **Run workflow**.

The fork's own tests live in their own files (`Fork*Tests.swift`, `ClipboardEditPromotionTests.swift`)
so upstream's edits never conflict with them. The committed `Tinycast.xcodeproj` stays upstream's
and doesn't list them; the test step runs `xcodegen generate` first.

GitHub can switch a fork's scheduled runs off without a failure email. If no release arrives after
upstream ships one, check the Actions tab for a banner, re-enable, then push any change to
`fork.yml` so the daily schedule registers again.

## One-time setup

- This branch is the repository's default branch, so the daily and manual runs exist.
- Secrets `FORK_SIGNING_P12_BASE64` and `FORK_SIGNING_P12_PASSWORD` hold the `Tinycast Fork
  Signing` certificate. Every release must carry the same one: a fork release has no `.sig`, so the
  updater installs it only when it satisfies the running copy's designated requirement, which pins
  this certificate.
- Optional `FORK_PUSH_TOKEN`: a fine-grained token with Contents and Workflows write on this fork.
  Without it, a merge that changes upstream's own `.github/workflows` files cannot be pushed.

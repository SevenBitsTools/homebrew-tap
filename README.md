# SevenBits Homebrew tap

[XCTower](https://github.com/AbdulelahHajjar/xctower-mcp) keeps coding agents connected to Xcode across project switches and restarts.

## Install XCTower

This preview requires macOS 26 or later and the full Xcode 26.3 or later.
While the repositories are private, Git must have HTTPS read access to both
`SevenBitsTools/homebrew-tap` and `AbdulelahHajjar/xctower-mcp`.

```sh
brew install sevenbitstools/tap/xctower
xctower setup
```

Review the formula if Homebrew requests trust. Only `xctower` is placed on PATH.
Installation leaves Keychain, Accessibility and background services alone.
The optional setup wizard can add or switch a Claude Code or Codex connection in
user settings, enable automatic approval or have sessions take turns. Review
changes before applying them. You can keep manual approval and parallel sessions.

Run `xctower doctor` to inspect settings and `xctower -h` to see all commands.
For a single client, use `xctower connect claude` or `xctower connect codex`.

### Optional automatic approval

```sh
xctower attach-approver
```

This signs a copy of the bundled helper locally and registers it for your
account. Follow the Keychain prompt if one appears. Grant Accessibility to
`xctower-approver` in System Settings → Privacy & Security. The helper
trusts the selected installation, its future updates and **every client
using that executable**. See [what it approves](https://github.com/AbdulelahHajjar/xctower-mcp#automatic-approval).

### Connect

Enable external agents in Xcode → Settings → Intelligence. Focus a project
and run `xctower check`. A live workspace reply confirms that Xcode answered.
Use `xctower approver-status` to check an attached helper independently.
To let one session use Xcode at a time, run `xctower setup --lease`.

For [Claude Code or Codex](https://github.com/AbdulelahHajjar/xctower-mcp#connect-a-client),
use the stable executable path Homebrew printed and pass `serve` as the argument.
If `command -v xctower` selects a different installation, find the Homebrew
path with `echo "$(brew --prefix sevenbitstools/tap/xctower)/bin/xctower"`.

## Update or remove

```sh
brew upgrade sevenbitstools/tap/xctower
```

New connections use the upgraded CLI. Existing connections keep their current
process. Ordinary CLI upgrades leave the signed helper running. When an update
requires a new helper, review the release and run `xctower attach-approver`.

If you attached the helper, run `xctower detach-approver` before
`brew uninstall sevenbitstools/tap/xctower`. A plain uninstall can leave the user
service registered. Reinstall and detach to remove it. Revoke Accessibility
separately. Your settings, signing key and any source install are preserved.

## Maintaining the preview

The formula pins a Git commit until a public release is available. When
updating it, bump the preview version and pin the new full commit ID.
Run these checks from a checkout of the tap that Homebrew is using.

```sh
brew style --formula sevenbitstools/tap/xctower
brew audit --strict --formula sevenbitstools/tap/xctower
brew test sevenbitstools/tap/xctower
```

The test verifies both signatures, help, noninteractive setup and an isolated lease. It does
not open Xcode or change the current user's approval service.

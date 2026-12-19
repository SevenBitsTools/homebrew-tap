# 🍺 SevenBits Homebrew tap

Install and update SevenBits command-line tools with [Homebrew](https://brew.sh).

[Browse formulas](Formula) · [Contribute](CONTRIBUTING.md) · [Report a security issue](SECURITY.md)

## 📦 Available tools

- **[XCTower](https://github.com/AbdulelahHajjar/xctower-mcp-proxy)** keeps coding agents connected
  to Xcode across restarts and project switches. Requires macOS 26+ and Xcode 26.3+.
  [Review the formula](Formula/xctower.rb).

## Install a tool

Homebrew adds the tap when you use the full package name. Review the formula first.
These commands build XCTower from source and show its help.

```sh
brew install sevenbitstools/tap/xctower
xctower -h
```

Look for `setup` and `doctor` in the command list. Installation leaves your agent settings
and macOS permissions alone.

<details>
<summary>Set up XCTower for Claude Code or Codex</summary>

1. In **Xcode → Settings → Intelligence → Model Context Protocol**, set
   **Allow External Agents to Use Xcode Tools** to **While Xcode is Open** or **Always**.
2. Run `xctower setup` to [connect your agents](https://github.com/AbdulelahHajjar/xctower-mcp-proxy/blob/main/docs/clients.md).
   Reconnect the clients you changed.
3. Run `xctower doctor` to check prerequisites and local settings. Xcode can be closed.
4. Open a project in Xcode and ask your agent to call `XcodeListWindows`.
   Verify any request before clicking **Allow**. Confirm the project path in the reply.

Manual approval and parallel sessions are the defaults.
[Auto Approve](https://github.com/AbdulelahHajjar/xctower-mcp-proxy/blob/main/docs/xcode-trust.md)
requires Accessibility and starts a helper at login. Run `xctower approver-status`
to check the helper and its Accessibility access.

</details>

## 🔄 Manage your tools

Replace `TOOL` with a formula name such as `xctower`.

- **Browse** · `brew tap-info sevenbitstools/tap`
- **Inspect** · `brew info sevenbitstools/tap/TOOL`
- **Upgrade** · `brew upgrade sevenbitstools/tap/TOOL`
- **Uninstall** · `brew uninstall sevenbitstools/tap/TOOL`

**Using XCTower?** Run `xctower doctor` after upgrading. If you use Auto Approve,
run `xctower approver-status` too. If the helper needs an update,
[review the helper](https://github.com/AbdulelahHajjar/xctower-mcp-proxy/blob/main/docs/xcode-trust.md#update-or-remove-the-helper)
and run `xctower attach-approver`. Reconnect your clients.

Before uninstalling XCTower with Auto Approve enabled, run `xctower detach-approver`
and revoke Accessibility separately.

Once you’ve removed all tools from this tap, run `brew untap sevenbitstools/tap` to remove it.

## License

[MIT](LICENSE) covers the tap. Each tool has its own license.

# 🛠️ Contribute to the SevenBits tap

For a packaging bug, [open an issue](https://github.com/SevenBitsTools/homebrew-tap/issues/new)
with the formula, Homebrew version, OS and a short, redacted error. For a security concern,
[report it privately](SECURITY.md).

## Add or update a formula

1. Put the recipe in [Formula](Formula). Use the upstream license and minimum requirements.
2. Pin a release with its checksum or a full Git revision. Make sure the package version
   matches the release. Bump the formula revision for packaging changes to the same release.
3. Add a test that verifies the installed command without changing a real account, requesting
   permissions or starting background services.
4. Update the [tool list](README.md#-available-tools) and open a pull request with the upstream
   release link and your test results.

## Check your change

Use a disposable Homebrew installation with your branch checked out as the tap. Review the
formula first. Replace `TOOL` with its name.

```sh
formula=sevenbitstools/tap/TOOL
brew install "$formula"
brew style --formula "$formula"
brew audit --strict --formula "$formula"
brew test "$formula"
```

For upgrades, also try upgrading from the previous version. Confirm settings survive and
any new permissions require an explicit choice.

[Back to the tap](README.md)

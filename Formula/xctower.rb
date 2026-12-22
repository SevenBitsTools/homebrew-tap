class Xctower < Formula
  desc "Keep coding agents connected to Xcode across project switches and restarts"
  homepage "https://github.com/AbdulelahHajjar/xctower-mcp-proxy"
  url "https://github.com/AbdulelahHajjar/xctower-mcp-proxy.git",
      revision: "1ef11ce21402a57c2eb8894418947a93cbbed7fc"
  version "0.1.8"
  license "MIT"

  # Swift Build can invoke Clang without the Ruby environment Homebrew's compiler shim needs.
  env :std

  depends_on macos: :tahoe
  depends_on xcode: "26.3"

  def install
    system "swift", "build", *std_swift_args
    system "/usr/bin/codesign", "--force", "--sign", "-", ".build/release/xctower"
    system "/usr/bin/codesign", "--force", "--sign", "-", ".build/release/xctower-approver"
    bin.install ".build/release/xctower"
    libexec.install ".build/release/xctower-approver"
  end

  def caveats
    <<~EOS
      Enable external agents in Xcode > Settings > Intelligence.
      Run xctower setup to connect Claude Code or Codex and review optional features.
      Run xctower doctor to check prerequisites and local settings.
      For a live check, open a project and ask your agent to call XcodeListWindows.
      For other MCP clients, run #{opt_bin}/xctower serve.
      To enable Auto Approve or update its helper, review the changes and run xctower attach-approver.
      Run xctower approver-status to check the helper and Accessibility.
      To disable it before removal: xctower detach-approver
    EOS
  end

  test do
    ENV["HOME"] = ENV["CFFIXED_USER_HOME"] = testpath.to_s
    system "/usr/bin/codesign", "--verify", "--strict", '-R=identifier "io.github.sevenbitstools.xctower"',
           bin/"xctower"
    system "/usr/bin/codesign", "--verify", "--strict", '-R=identifier "io.github.sevenbitstools.xctower.approver"',
           libexec/"xctower-approver"
    assert_equal "7", shell_output("#{libexec}/xctower-approver revision").strip
    assert_match "doctor", shell_output("#{bin}/xctower -h")
    assert_match "Configure agents", shell_output("#{bin}/xctower help")
    assert_match "interactive terminal", shell_output("#{bin}/xctower setup </dev/null 2>&1", 1)
    help = shell_output("#{bin}/xctower --help")
    assert_match "attach-approver", help
    assert_match "detach-approver", help
    assert_match "approver-status", help
    refute_match "prompt-cleared", help
    refute_path_exists testpath/"Library/LaunchAgents/io.github.sevenbitstools.xctower.approver.plist"
    refute_path_exists testpath/".xctower/signing-identity"
    system bin/"xctower", "setup", "--lease"
    assert_path_exists testpath/".xctower/lease-required"
    system bin/"xctower", "setup", "--no-lease"
    refute_path_exists testpath/".xctower/lease-required"
    assert_equal "Xcode is free.", shell_output("#{bin}/xctower status").strip
    system bin/"xctower", "hold", "--pid", Process.pid.to_s
    assert_match Process.pid.to_s, shell_output("#{bin}/xctower status")
    system bin/"xctower", "release", "--pid", Process.pid.to_s
    assert_equal "Xcode is free.", shell_output("#{bin}/xctower status").strip
  end
end

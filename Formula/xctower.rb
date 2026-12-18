class Xctower < Formula
  desc "Keep coding agents connected to Xcode across project switches and restarts"
  homepage "https://github.com/SevenBitsTools/xctower-mcp"
  url "https://github.com/SevenBitsTools/xctower-mcp.git",
      revision: "301d06e81ab36aef03685a034ffe04cbc033a9f2"
  version "0.0.0-preview.7"
  license "MIT"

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
      Run xctower doctor to inspect settings, then xctower check with a project open.
      For other MCP clients, run #{opt_bin}/xctower serve.
      Optional automatic approval: xctower attach-approver
      To disable it before removal: xctower detach-approver
    EOS
  end

  test do
    ENV["HOME"] = ENV["CFFIXED_USER_HOME"] = testpath.to_s
    system "/usr/bin/codesign", "--verify", "--strict", '-R=identifier "io.github.sevenbitstools.xctower"',
           bin/"xctower"
    system "/usr/bin/codesign", "--verify", "--strict", '-R=identifier "io.github.sevenbitstools.xctower.approver"',
           libexec/"xctower-approver"
    assert_match "doctor", shell_output("#{bin}/xctower -h")
    assert_match "connect claude", shell_output("#{bin}/xctower help")
    assert_match "interactive terminal", shell_output("#{bin}/xctower setup </dev/null 2>&1", 1)
    assert_match "attach-approver", shell_output("#{bin}/xctower --help")
    assert_match "detach-approver", shell_output("#{bin}/xctower --help")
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

class Xcling < Formula
  desc "Keep coding agents connected to Xcode across project switches and restarts"
  homepage "https://github.com/AbdulelahHajjar/xcling"
  url "https://github.com/AbdulelahHajjar/xcling.git",
      revision: "b4d48a68156cb352937c0df69cb2152927a762e0"
  version "0.0.0-preview.6"
  license "MIT"

  depends_on macos: :tahoe
  depends_on xcode: "26.3"

  def install
    system "swift", "build", *std_swift_args
    system "/usr/bin/codesign", "--force", "--sign", "-", ".build/release/xcling"
    system "/usr/bin/codesign", "--force", "--sign", "-", ".build/release/xcling-approver"
    bin.install ".build/release/xcling"
    libexec.install ".build/release/xcling-approver"
  end

  def caveats
    <<~EOS
      Enable external agents in Xcode > Settings > Intelligence.
      Run xcling setup to connect Claude Code or Codex and review optional features.
      Run xcling doctor to inspect settings, then xcling check with a project open.
      For other MCP clients, run #{opt_bin}/xcling serve.
      Optional automatic approval: xcling attach-approver
      To disable it before removal: xcling detach-approver
    EOS
  end

  test do
    ENV["HOME"] = ENV["CFFIXED_USER_HOME"] = testpath.to_s
    system "/usr/bin/codesign", "--verify", "--strict", '-R=identifier "com.hajjar.xcling"', bin/"xcling"
    system "/usr/bin/codesign", "--verify", "--strict", '-R=identifier "com.hajjar.xcling.approver"',
           libexec/"xcling-approver"
    assert_match "doctor", shell_output("#{bin}/xcling -h")
    assert_match "connect claude", shell_output("#{bin}/xcling help")
    assert_match "interactive terminal", shell_output("#{bin}/xcling setup </dev/null 2>&1", 1)
    assert_match "attach-approver", shell_output("#{bin}/xcling --help")
    assert_match "detach-approver", shell_output("#{bin}/xcling --help")
    refute_path_exists testpath/"Library/LaunchAgents/com.hajjar.xcling.approver.plist"
    refute_path_exists testpath/".xcling/signing-identity"
    system bin/"xcling", "setup", "--lease"
    assert_path_exists testpath/".xcling/lease-required"
    system bin/"xcling", "setup", "--no-lease"
    refute_path_exists testpath/".xcling/lease-required"
    assert_equal "Xcode is free.", shell_output("#{bin}/xcling status").strip
    system bin/"xcling", "hold", "--pid", Process.pid.to_s
    assert_match Process.pid.to_s, shell_output("#{bin}/xcling status")
    system bin/"xcling", "release", "--pid", Process.pid.to_s
    assert_equal "Xcode is free.", shell_output("#{bin}/xcling status").strip
  end
end

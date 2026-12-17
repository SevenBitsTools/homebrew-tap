class Xcling < Formula
  desc "Keep coding agents connected to Xcode across project switches and restarts"
  homepage "https://github.com/AbdulelahHajjar/xcling"
  url "https://github.com/AbdulelahHajjar/xcling.git",
      revision: "22733da854e4217ba55d7a0d38b6713454da578f"
  version "0.0.0-preview.4"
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
      Open a project and run #{opt_bin}/xcling check.
      Configure your MCP client to run #{opt_bin}/xcling serve.
      Optional automatic approval: xcling attach-approver
      To disable it before removal: xcling detach-approver
    EOS
  end

  test do
    ENV["HOME"] = ENV["CFFIXED_USER_HOME"] = testpath.to_s
    system "/usr/bin/codesign", "--verify", "--strict", '-R=identifier "com.hajjar.xcling"', bin/"xcling"
    system "/usr/bin/codesign", "--verify", "--strict", '-R=identifier "com.hajjar.xcling.approver"',
           libexec/"xcling-approver"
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

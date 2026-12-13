class Readout < Formula
  desc "Unofficial menu bar app showing the state of a Cloudflare account"
  homepage "https://github.com/franpandol/readout"
  url "https://github.com/franpandol/readout/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "6b0ceca7fff8b3b42a4044304df4990b15c88172c19fe3c7fec55583d4349c29"
  license "MIT"

  depends_on xcode: ["16.0", :build]
  depends_on macos: :sonoma

  # Upstream's prebuilt binary: Homebrew has no Intel bottle and building it from source fails there.
  resource "xcodegen" do
    url "https://github.com/yonaskolb/XcodeGen/releases/download/2.49.1/xcodegen.zip"
    sha256 "85a9fc411a8d0c1679093b9cd56f6cc4d6b360758eb8a0819cc730e10730f63b"
  end

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release"
    bin.install ".build/release/cfsync"

    resource("xcodegen").stage(buildpath/"xcodegen-bin")
    system buildpath/"xcodegen-bin/bin/xcodegen", "generate"
    xcodebuild "-project", "Readout.xcodeproj", "-scheme", "Readout",
               "-configuration", "Release", "-derivedDataPath", "build",
               "-IDEPackageSupportDisableManifestSandbox=1",
               "-IDEPackageSupportDisablePluginExecutionSandbox=1",
               "OTHER_SWIFT_FLAGS=$(inherited) -disable-sandbox"
    prefix.install "build/Build/Products/Release/Readout.app"
  end

  def caveats
    <<~EOS
      Put a read-only Cloudflare API token in ~/.config/cfsync/.env (see the README), then:
        cfsync verify
        cfsync agent install

      Copy the app to Applications (again after each upgrade):
        rm -rf /Applications/Readout.app
        cp -R #{opt_prefix}/Readout.app /Applications/

      Before uninstalling, run: cfsync agent uninstall
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cfsync version")
  end
end

cask "onceover" do
  version "0.1.4"
  sha256 "db5657a5e2c89397203ef0c669ac39898d484d5d8194de4602c081dc0a8f3bee"

  url "https://github.com/quocnguyenx43/onceover/releases/download/v#{version}/Onceover-#{version}.dmg"
  name "Onceover"
  desc "Underlines English mistakes in any app and helps you retype them"
  homepage "https://github.com/quocnguyenx43/onceover"

  depends_on macos: ">= :tahoe"
  depends_on arch: :arm64

  app "Onceover.app"

  uninstall quit: "io.github.quocnguyenx43.onceover"
  zap trash: "~/Library/Application Support/Onceover"

  caveats <<~EOS
    Onceover is not notarized by Apple. The first time, macOS blocks it:
    open System Settings > Privacy & Security, and click "Open Anyway".
  EOS
end

cask "onceover" do
  version "0.1.0"
  sha256 "4117c37487f04c78417a8d7a7fd6295a907ecee88d4d2d347578386a1dbb58fd"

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

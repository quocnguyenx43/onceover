cask "onceover" do
  version "0.1.1"
  sha256 "47a9f9b96e0ddde2ea0cebc43d60329599d1d0db3108f3753e98fd96bcca1a72"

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

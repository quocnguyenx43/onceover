cask "onceover" do
  version "0.1.2"
  sha256 "b0e9dbad922c2cd3e4070793e5c6ecb2121cebae4fddd6242e34f2ca232edbf9"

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

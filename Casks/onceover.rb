cask "onceover" do
  version "0.1.3"
  sha256 "9ae44eb872d66f5f4348807abd292b807e4fb0c001171155eed4d46e1924d58f"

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

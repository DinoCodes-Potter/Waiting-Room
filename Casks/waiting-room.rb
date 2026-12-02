cask "waiting-room" do
  version "0.2.3"
  sha256 "e4be806c92d669b32e1a590c45a4843b4a0610004f1a27c2e85b4f0ee363b04f"

  url "https://github.com/DinoCodes-Potter/Waiting-Room/releases/download/v#{version}/WaitingRoom-#{version}.dmg"
  name "Waiting Room"
  desc "Menu bar app that watches part of your screen and tells you when it stops changing"
  homepage "https://dinocodes-potter.github.io/Waiting-Room/"

  depends_on macos: ">= :sonoma"
  depends_on arch: :arm64

  app "Waiting Room.app"

  zap trash: [
    "~/Library/Preferences/com.example.waitingroom.plist",
  ]

  caveats <<~EOS
    Waiting Room is not notarized. If macOS refuses to open it, go to
    System Settings > Privacy & Security and choose Open Anyway.
    Then allow Screen Recording for it in System Settings.
  EOS
end

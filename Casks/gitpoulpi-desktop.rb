# TEMPLATE, NOT PUBLISHED. see the release-and-packaging design ("Homebrew") and gitpoulpi.rb.
#
# Cask for the same tap repository (Casks/gitpoulpi-desktop.rb of the `homebrew-gitpoulpi` repo, installed with
# `brew install --cask <owner>/gitpoulpi/gitpoulpi-desktop`). macOS only: it installs the release's
# "GitPoulpi Desktop.app" bundle. Replace 1.8.0 and the @SHA256_...@ values (first field of each desktop
# archive's .sha256), then `brew install --cask ./gitpoulpi-desktop.rb` and open the app.
#
# The app is not signed with a Developer ID: a cask download is quarantined, so postflight clears the
# quarantine flag (the same thing as right-click > Open the first time). It also rewrites the bundle's
# `.gitpoulpi-dist` marker with channel=homebrew and product=desktop: GitPoulpi Desktop then runs
# `brew upgrade --cask gitpoulpi-desktop` itself and never swaps files behind Homebrew. Only the window is
# linked into the bin folder; the bundle's own gitpoulpi stays inside it, so the terminal formula's is never
# shadowed.
cask "gitpoulpi-desktop" do
  arch arm: "aarch64", intel: "x86_64"

  version "1.8.0"
  sha256 arm:   "4b84b10621ab2b6decd71a1f2c096d5bfdd53d90882bb8db8343e2ba9f4cc2d0",
         intel: "cc5480316ff98a7f267d96e5f83144ecb07e0297c526bf492f581593be099a40"

  url "https://github.com/Poulpi-Lab/GitPoulpi/releases/download/releases/v#{version}/gitpoulpi-desktop-#{version}-#{arch}-apple-darwin.tar.gz"
  name "GitPoulpi Desktop"
  desc "GitPoulpi in a native desktop window, with the same daemon as the terminal UI"
  homepage "https://github.com/Poulpi-Lab/GitPoulpi"

  depends_on macos: ">= :catalina"

  app "gitpoulpi-desktop-#{version}-#{arch}-apple-darwin/GitPoulpi Desktop.app"
  binary "#{appdir}/GitPoulpi Desktop.app/Contents/MacOS/gitpoulpi-desktop"

  postflight do
    bundle = "#{appdir}/GitPoulpi Desktop.app"
    File.write("#{bundle}/Contents/MacOS/.gitpoulpi-dist",
               "version=#{version}\ntarget=#{arch}-apple-darwin\nchannel=homebrew\nproduct=desktop\n")
    system_command "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", bundle]
  end

  caveats <<~EOS
    GitPoulpi Desktop needs a system git on the PATH (the Xcode command line tools or `brew install git`).
  EOS
end

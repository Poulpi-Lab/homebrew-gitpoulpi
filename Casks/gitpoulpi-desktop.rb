# TEMPLATE, NOT PUBLISHED. see the release-and-packaging design ("Homebrew") and gitpoulpi.rb.
#
# Cask for the same tap repository (Casks/gitpoulpi-desktop.rb of the `homebrew-gitpoulpi` repo, installed with
# `brew install --cask <owner>/gitpoulpi/gitpoulpi-desktop`). macOS only: it installs the release's
# "GitPoulpi Desktop.app" bundle. Replace 1.8.1 and the @SHA256_...@ values (first field of each desktop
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

  version "1.8.1"
  sha256 arm:   "1f12506b77639c80aafacf635845ea90bb12dd860311dd8c5a5958c6186e7264",
         intel: "e77a8ba6321275b2004f83b4614d722095c6f08b8d6f2cfcabdc6e06220491da"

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

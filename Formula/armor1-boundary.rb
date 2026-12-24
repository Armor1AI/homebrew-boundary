# Rendered from armor1-runtime tools/brew/armor1-boundary.rb.in by tools/pkg/publish.sh; edit the template, not the tap.
class Armor1Boundary < Formula
  desc "Run coding agents in a sandbox governed by your organization's policy"
  homepage "https://armor1.ai"
  url "https://github.com/Armor1AI/homebrew-boundary/releases/download/v0.1.77/armor1-boundary-0.1.77.tar.gz"
  sha256 "5d56a26f1861f0fa9992a5c05090d9eb13718194dd4591c0bcfdd749436fd451"
  # Proprietary: SPDX has no identifier for it, and this is Homebrew's value for that (ARM-1477).
  license :cannot_represent

  depends_on arch: :arm64
  depends_on :macos
  depends_on "openssl@3"
  # ARM-1693: sessions run in a MicroVM by default, which needs these on the Mac.
  depends_on "crane"
  depends_on "e2fsprogs"
  depends_on "sequoia-sqv"

  def install
    # The same payload the .pkg installs. The marker tells setup it runs from Homebrew (ARM-1473).
    libexec.install Dir["*"]
    (libexec/"INSTALLER").write "brew\n"
    # opt_libexec, not libexec: the account's install records this path, and it survives upgrades.
    (bin/"armor1-boundary").write_env_script libexec/"brew/armor1-boundary", ARMOR1_BREW_APP: opt_libexec
    bin.install_symlink bin/"armor1-boundary" => "aby"
    # ARM-1584: this runs with Homebrew's empty build HOME, so the command prints the payload's scripts without
    # running setup. libexec's command, not bin's: bin's names opt_libexec, not yet this version during an upgrade.
    generate_completions_from_executable(libexec/"brew/armor1-boundary", "completion", shells: [:bash, :zsh])
  end

  def caveats
    <<~EOS
      Boundary needs Xcode Command Line Tools (xcode-select --install). Sessions run in a
      MicroVM by default. Standard Debian 12 sessions support Claude subscriptions,
      additional tools and pinned Node and Python without Docker. API-key Claude and
      custom OS or preset builds still need Docker Desktop or OrbStack. To run
      sessions in Docker instead, use armor1-boundary run --backend docker, or set
      "backend": "docker" in ~/.armor1/boundary/settings.json.

      Then sign in:
        armor1-boundary login

      The first armor1-boundary command sets Boundary up for your account, and again after
      each upgrade (a few minutes). Upgrade with the full name, which also keeps it trusted:
        brew upgrade armor1ai/boundary/armor1-boundary
      To remove it, run armor1-boundary uninstall first, then brew uninstall armor1-boundary.
      aby is a short name for armor1-boundary.
    EOS
  end

  test do
    # A fresh account answers from the formula's VERSION without running setup.
    assert_equal "armor1-boundary #{version}", shell_output("#{bin}/armor1-boundary --version").strip
    assert_equal "armor1-boundary #{version}", shell_output("#{bin}/aby --version").strip
    assert_match "#compdef armor1-boundary aby", shell_output("#{bin}/armor1-boundary completion zsh")
  end
end

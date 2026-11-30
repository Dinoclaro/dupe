class Dupe < Formula
  desc "Local-first academic research workspace, BibTeX manager, and MCP server"
  homepage "https://github.com/Dinoclaro/dupe"
  version "0.4.8"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/Dinoclaro/dupe/releases/download/v0.4.8/dupe-darwin-arm64.tar.gz"
      sha256 "256d8c2b088b3fe15c10a2b9d60f758a7b7b5123a157904c5d33616a97bf0b84"
    end
    on_intel do
      url "https://github.com/Dinoclaro/dupe/releases/download/v0.4.8/dupe-darwin-amd64.tar.gz"
      sha256 "9279b24feb4ca30f393e97fe194360718f562ecfc928d07c0cc3af207358ed46"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Dinoclaro/dupe/releases/download/v0.4.8/dupe-linux-arm64.tar.gz"
      sha256 "a8fb2cb809ea446a169f88c9ea9060d7be77d8f71fae087caad0e3a6a33a0bf2"
    end
    on_intel do
      url "https://github.com/Dinoclaro/dupe/releases/download/v0.4.8/dupe-linux-amd64.tar.gz"
      sha256 "9b76ba6a38c55b3adf4568ef229b23ae19f20ded08fe3af7128c3b66e9057354"
    end
  end

  def install
    libexec.install Dir["*"]
    chmod 0755, libexec/"backend/server"
    bin.install_symlink libexec/"backend/server" => "dupe"
  end

  def post_install
    (var/"dupe").mkpath
  end

  service do
    run [opt_bin/"dupe", "serve", "--mode", "local"]
    keep_alive true
    working_dir var/"dupe"
    log_path var/"log/dupe.log"
    error_log_path var/"log/dupe.log"
  end

  def caveats
    <<~EOS
      To run dupe automatically on login via Homebrew:
        brew services start dupe

      To initialize a project folder:
        cd ~/my-paper && dupe init

      To install/update the dupe-studio VS Code extension and herdr agents:
        dupe update --force --no-restart
    EOS
  end

  test do
    assert_match "dupe ", shell_output("#{bin}/dupe --version")
  end
end

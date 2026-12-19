class MoonbitNightly < Formula
  desc "MoonBit compiler, core library and development tools (nightly)"
  homepage "https://www.moonbitlang.com"
  version "1.0.0-rc3+cb8f75789-nightly"
  keg_only "it ships the same commands as moonbit"

  on_macos do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc3%2Bcb8f75789-nightly/moonbit-darwin-aarch64.tar.gz"
    sha256 "58497617c33dc3880ba894e0bda04b25bccfe6dc727b6340432f386387decd28"
    depends_on arch: :arm64
  end

  on_linux do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc3%2Bcb8f75789-nightly/moonbit-linux-x86_64.tar.gz"
    sha256 "e6ae969fdc7837ab67190a571f232db3b671251c6937b2d40061cdac39faced8"
    depends_on arch: :x86_64
  end

  resource "core" do
    url "https://cli.moonbitlang.com/cores/core-1.0.0-rc3%2Bcb8f75789-nightly.tar.gz"
    sha256 "44d9319d2ed080a8476f4c914aee16402aaf34200533dd92b2ebe0849d729b78"
  end

  def install
    libexec.install "bin", "lib", "include", "CREDITS.md"
    libexec.install "share" if File.directory?("share")
    (libexec/"lib/core").install resource("core")

    tools = (libexec/"bin").children.select { |file| file.file? && file.extname.empty? }
    chmod 0755, tools
    chmod 0755, libexec/"bin/internal/tcc" if (libexec/"bin/internal/tcc").exist?
    ENV.prepend_path "PATH", libexec/"bin"
    system libexec/"bin/moon", "-C", libexec/"lib/core", "bundle", "--warn-list", "-a", "--all"
    system libexec/"bin/moon", "-C", libexec/"lib/core", "bundle", "--warn-list", "-a", "--target", "llvm"
    system libexec/"bin/moon", "-C", libexec/"lib/core", "bundle", "--warn-list", "-a", "--target", "wasm-gc", "--quiet"
    bin.install_symlink tools
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/moonc -v")
    (testpath/"moon.mod").write 'name = "test/hello"'
    (testpath/"moon.pkg").write 'pkgtype(kind: "executable")'
    (testpath/"main.mbt").write 'fn main { println("Hello, MoonBit!") }'
    assert_equal "Hello, MoonBit!", shell_output("#{bin}/moon run .").strip
  end
end

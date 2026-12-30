class MoonbitNightly < Formula
  desc "MoonBit compiler, core library and development tools (nightly)"
  homepage "https://www.moonbitlang.com"
  version "1.0.0-rc3+a92817404-nightly"
  keg_only "it ships the same commands as moonbit"

  on_macos do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc3%2Ba92817404-nightly/moonbit-darwin-aarch64.tar.gz"
    sha256 "625565a3faca9594fbb7a6b48c5f92c1cbb7de6022649d976193d419a0bb6dc3"
    depends_on arch: :arm64
  end

  on_linux do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc3%2Ba92817404-nightly/moonbit-linux-x86_64.tar.gz"
    sha256 "eaabed7ceea3c0d8ab54bd5223a0838c12b4821126ac0eef4bc014d694c017d8"
    depends_on arch: :x86_64
  end

  resource "core" do
    url "https://cli.moonbitlang.com/cores/core-1.0.0-rc3%2Ba92817404-nightly.tar.gz"
    sha256 "6f293f6976770cb87b38b7a21b58b870a760ee4618f1d0621bad4519c0886b8f"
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

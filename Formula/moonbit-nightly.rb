class MoonbitNightly < Formula
  desc "MoonBit compiler, core library and development tools (nightly)"
  homepage "https://www.moonbitlang.com"
  version "1.0.0-rc2+eb1e4db0e-nightly"
  keg_only "it ships the same commands as moonbit"

  on_macos do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc2%2Beb1e4db0e-nightly/moonbit-darwin-aarch64.tar.gz"
    sha256 "b322538f205baf4b32578c37c34d713bd543e339bfaba1decd37363366b62e6a"
    depends_on arch: :arm64
  end

  on_linux do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc2%2Beb1e4db0e-nightly/moonbit-linux-x86_64.tar.gz"
    sha256 "e206c2f42f76cb7b9c311d506b1a4f6fab9bb9d4be8b9f2b6f43ac32812801ef"
    depends_on arch: :x86_64
  end

  resource "core" do
    url "https://cli.moonbitlang.com/cores/core-1.0.0-rc2%2Beb1e4db0e-nightly.tar.gz"
    sha256 "56e7066563d64eb095fda39fbd38060685eedaac82854dcaf2fda4dd06cd5dd9"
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

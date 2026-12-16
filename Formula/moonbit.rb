class Moonbit < Formula
  desc "MoonBit compiler, core library and development tools"
  homepage "https://www.moonbitlang.com"
  version "1.0.0-rc2+ca74ebe6d"

  on_macos do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc2%2Bca74ebe6d/moonbit-darwin-aarch64.tar.gz"
    sha256 "2f7c2a55efc04d699ac09421437615aced85bdd404561689cb7f465d597ce0b5"
    depends_on arch: :arm64
  end

  on_linux do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc2%2Bca74ebe6d/moonbit-linux-x86_64.tar.gz"
    sha256 "bfc70b6806cc3f4bee8a15ef5ead4b74f152982801168cee663de4cc77d2d4ca"
    depends_on arch: :x86_64
  end

  resource "core" do
    url "https://cli.moonbitlang.com/cores/core-1.0.0-rc2%2Bca74ebe6d.tar.gz"
    sha256 "34512ac4ba2847b4c372424dd068baf82a862a7c103bedac259f5b977cff8b64"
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

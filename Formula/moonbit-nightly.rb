class MoonbitNightly < Formula
  desc "MoonBit compiler, core library and development tools (nightly)"
  homepage "https://www.moonbitlang.com"
  version "1.0.0-rc4+d99315093-nightly"
  keg_only "it ships the same commands as moonbit"

  on_macos do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc4%2Bd99315093-nightly/moonbit-darwin-aarch64.tar.gz"
    sha256 "1e79763e0baeca2fce9c076a76d75d1873c9759271fec4d80a184ce2900ee686"
    depends_on arch: :arm64
  end

  on_linux do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc4%2Bd99315093-nightly/moonbit-linux-x86_64.tar.gz"
    sha256 "35aed6a4cb8b1a2bac4906909df0b2e51270c099baf8d01cc23dcefd994e90ff"
    depends_on arch: :x86_64
  end

  resource "core" do
    url "https://cli.moonbitlang.com/cores/core-1.0.0-rc4%2Bd99315093-nightly.tar.gz"
    sha256 "3703ace265f4e7879036063ce8e94f4d9b1bc20eccc1a274c5213942b99e1eb9"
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

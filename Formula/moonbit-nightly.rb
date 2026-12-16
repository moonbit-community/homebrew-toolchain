class MoonbitNightly < Formula
  desc "MoonBit compiler, core library and development tools (nightly)"
  homepage "https://www.moonbitlang.com"
  version "1.0.0-rc2+24ba6d0c9-nightly"
  keg_only "it ships the same commands as moonbit"

  on_macos do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc2%2B24ba6d0c9-nightly/moonbit-darwin-aarch64.tar.gz"
    sha256 "0602bdebea020cc755cda249a91b241f7456ce71710a4ad4f3f7625504481614"
    depends_on arch: :arm64
  end

  on_linux do
    url "https://cli.moonbitlang.com/binaries/1.0.0-rc2%2B24ba6d0c9-nightly/moonbit-linux-x86_64.tar.gz"
    sha256 "85f063e47f40a7e567676759787729818cb6f2a5a49bccb23e467f43d07ce9a8"
    depends_on arch: :x86_64
  end

  resource "core" do
    url "https://cli.moonbitlang.com/cores/core-1.0.0-rc2%2B24ba6d0c9-nightly.tar.gz"
    sha256 "190a28233da4ee8d3eb2e5d225cec31d44c9bb282ea346864eae48d4e51d3096"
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

class JarCartAT06 < Formula
  desc "Lightning-fast, no-build Java build orchestrator (0.6.x line)"
  keg_only "this is a pinned version; install jar-cart for the latest release"
  homepage "https://github.com/Sudhanshu-Ambastha/jar-cart"
  license "MIT"
  on_macos do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.1/jar-cart-x86_64-macos.tar.gz"
    sha256 "3d9ca0b6f73cd1b934f1b0f7fb346af447d4b49e5932cbf8ef8f2ed0c5e8b77b"
  end
  on_linux do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.1/jar-cart-x86_64-linux.tar.gz"
    sha256 "286d3b2e0600e059d0e82552c037ec183d2c33b1da5aa28acbd8639d566249d5"
  end
  def install
    bin.install "jar-cart"
    bin.install_symlink bin/"jar-cart" => "jc"
  end
  test do
    assert_match "jar-cart v0.6.1", shell_output("#{bin}/jar-cart --version")
  end
end

class JarCartAT06 < Formula
  desc "Lightning-fast, no-build Java build orchestrator (0.6.x line)"
  keg_only "this is a pinned version; install jar-cart for the latest release"
  homepage "https://github.com/Sudhanshu-Ambastha/jar-cart"
  license "MIT"
  on_macos do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.1/jar-cart-x86_64-macos.tar.gz"
    sha256 "205cb5439b26202e98a5964fe061cefc3091ea393953ff83a4ea7e7a709054fc"
  end
  on_linux do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.1/jar-cart-x86_64-linux.tar.gz"
    sha256 "40ba46599add93799c4bc17e4b443dbe4b5fa1f424751817405ab95347fe8213"
  end
  def install
    bin.install "jar-cart"
    bin.install_symlink bin/"jar-cart" => "jc"
  end
  test do
    assert_match "jar-cart v0.6.1", shell_output("#{bin}/jar-cart --version")
  end
end

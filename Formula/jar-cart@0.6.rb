class JarCartAT06 < Formula
  desc "Lightning-fast, no-build Java build orchestrator (0.6.x line)"
  keg_only "this is a pinned version; install jar-cart for the latest release"
  homepage "https://github.com/Sudhanshu-Ambastha/jar-cart"
  license "MIT"
  on_macos do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.3/jar-cart-x86_64-macos.tar.gz"
    sha256 "a6626ed08078f5e048d215bf8be6f1707057efbfdf4b7619277d070f77366cc5"
  end
  on_linux do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.3/jar-cart-x86_64-linux.tar.gz"
    sha256 "5372bac0379924bba53d1f97da03282aa911af2ed7b2cf7b7e071ed6b94d886e"
  end
  def install
    bin.install "jar-cart"
    bin.install_symlink bin/"jar-cart" => "jcr"
  end
  test do
    assert_match "jar-cart v0.6.3", shell_output("#{bin}/jar-cart --version")
    assert_match "jar-cart v0.6.3", shell_output("#{bin}/jcr --version")
  end
end

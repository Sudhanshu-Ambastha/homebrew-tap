class JarCartAT06 < Formula
  desc "Lightning-fast, no-build Java build orchestrator (0.6.x line)"
  keg_only "this is a pinned version; install jar-cart for the latest release"
  homepage "https://github.com/Sudhanshu-Ambastha/jar-cart"
  license "MIT"
  on_macos do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.2/jar-cart-x86_64-macos.tar.gz"
    sha256 "684749170d0486e0f28efe6ab987b0694a80685549229d220c6c1af832084a24"
  end
  on_linux do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.2/jar-cart-x86_64-linux.tar.gz"
    sha256 "4715233415e73e0d63ccf7e314aee6ee114531c386016fd02950738206403e9d"
  end
  def install
    bin.install "jar-cart"
    bin.install_symlink bin/"jar-cart" => "jcr"
  end
  test do
    assert_match "jar-cart v0.6.2", shell_output("#{bin}/jar-cart --version")
    assert_match "jar-cart v0.6.2", shell_output("#{bin}/jcr --version")
  end
end
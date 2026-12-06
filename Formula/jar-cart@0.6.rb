class JarCartAT06 < Formula
  desc "Lightning-fast, no-build Java build orchestrator (0.6.x line)"
  keg_only "this is a pinned version; install jar-cart for the latest release"
  homepage "https://github.com/Sudhanshu-Ambastha/jar-cart"
  license "MIT"
  on_macos do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.1/jar-cart-x86_64-macos.tar.gz"
    sha256 "5c6ef21be37561af150022837ab4e11272fe2eb611d51ef65e6b8705cce0b1b3"
  end
  on_linux do
    url "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v0.6.1/jar-cart-x86_64-linux.tar.gz"
    sha256 "4c2a6d484c0e790f6232390888790ab2944753fa06de6c8ee15062fad01df866"
  end
  def install
    bin.install "jar-cart"
    bin.install_symlink bin/"jar-cart" => "jc"
  end
  test do
    assert_match "jar-cart v0.6.1", shell_output("#{bin}/jar-cart --version")
  end
end

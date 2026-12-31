class Serp < Formula
  desc "SERP runtime libraries"
  homepage "https://github.com/OleksandrGeronime/serp"
  license "Proprietary"

  on_macos do
    on_arm do
      version "0.15.1"
      depends_on "grpc"
      url "https://github.com/OleksandrGeronime/serp/releases/download/v#{version}/serp-#{version}-arm64_sequoia.tar.gz"
      sha256 "254f687b84fbd6c0948be8c5596f2a92964d3d90b4e8c3df0783bef39a65359e"
    end
    on_intel do
      version "0.12.5"
      url "https://github.com/OleksandrGeronime/serp/releases/download/v#{version}/serp-#{version}-x86_64_sequoia.tar.gz"
      sha256 "d62f469864c14e6fa0253cb43f55910d3de94cb6086cf4f72707bd7d3ebe45ce"
    end
  end

  def install
    lib.install Dir["lib/libserp_*.dylib"]
  end

  test do
    assert_predicate lib/"libserp_core.0.dylib", :symlink?
    assert_predicate lib/"libserp_core.#{version}.dylib", :exist?
  end
end

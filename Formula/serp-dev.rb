class SerpDev < Formula
  desc "SERP development files, generator, acceptance-test instrument, and AI runner"
  homepage "https://github.com/OleksandrGeronime/serp"
  version "0.15.1"
  license "Proprietary"

  on_macos do
    on_arm do
      url "https://github.com/OleksandrGeronime/serp/releases/download/v#{version}/serp-dev-#{version}-arm64_sequoia.tar.gz"
      sha256 "dee3a9eb485c2ddd84748e686389ffb4491f0a89c26600932180d40c552aabb0"
    end
    on_intel do
      url "https://github.com/OleksandrGeronime/serp/releases/download/v#{version}/serp-dev-#{version}-x86_64_sequoia.tar.gz"
      sha256 "FILL_X86_SERPDEV_SHA256"
    end
  end

  depends_on "OleksandrGeronime/serp/serp"
  # serptest is a Python application: product test engines run in a real interpreter.
  depends_on "python@3.13"

  def install
    # Namelinks for runtime libs (versioned files come from the `serp` dependency)
    lib.install Dir["lib/libserp_*.dylib"].reject { |f| f =~ /\.\d+\./ }
    # Full install for dev-only libs (runtime adapter + test engine)
    lib.install Dir["lib/libserp_runtime*.dylib"]
    lib.install Dir["lib/libserp_test_engine*.dylib"]

    # Public headers
    include.install "include/serp"

    # CMake package config
    (lib/"cmake").install "lib/cmake/Serp"
    (lib/"cmake").install "lib/cmake/SerpUi" if File.directory?("lib/cmake/SerpUi")

    # serp_ui source-only UI SDK: the common/, lvgl/ and swiftui/ source+CMake trees
    # that SerpUiConfig.cmake points generated consumers at. Installed as a
    # unit under share/serp/ui by serp_ui/CMakeLists.txt.
    if File.directory?("share/serp/ui")
      (share/"serp/ui").install Dir["share/serp/ui/*"]
    end

    # serpgen binary (nuitka standalone — needs its sibling .so files)
    (libexec/"serpgen").install Dir["libexec/serpgen/*"]
    bin.write_exec_script libexec/"serpgen/serpgen"

    # serptest is a separate standalone tool and consumes only generated JSON contracts.
    (libexec/"serptest").install Dir["libexec/serptest/*"]
    bin.write_exec_script libexec/"serptest/serptest"

    # serpai standalone bundle is kept separate from serpgen's sibling libraries.
    (libexec/"serpai").install Dir["libexec/serpai/*"]
    bin.write_exec_script libexec/"serpai/serpai"
  end

  # Homebrew's post_install sandbox cannot write to the home directory, so the per-user skills
  # install (what makes every SERP project's agents find SERP knowledge) is one explicit step.
  def caveats
    <<~EOS
      SERP ships its AI knowledge as Agent Skills. Make them visible to Claude Code, Codex and
      other agents in every SERP project (re-run after `brew upgrade serp-dev`):
        serpai skills install --global
    EOS
  end

  test do
    assert_predicate include/"serp/core/App.hpp", :exist?
    assert_predicate lib/"cmake/Serp/SerpConfig.cmake", :exist?
    # serp_ui source-only SDK: installed unconditionally regardless of
    # whether SERP itself was built with SERP_BUILD_UI_LVGL.
    assert_predicate lib/"cmake/SerpUi/SerpUiConfig.cmake", :exist?
    assert_predicate share/"serp/ui/lvgl/CMakeLists.txt", :exist?
    assert_predicate share/"serp/ui/lvgl/include/serp_ui/lvgl/HmiRuntime.hpp", :exist?
    assert_predicate share/"serp/ui/swiftui/SerpHmiRuntime.swift", :exist?
    assert_predicate share/"serp/ui/swiftui/SerpHmiViewScreen.swift", :exist?
    system bin/"serpgen", "--version"
    system bin/"serptest", "--help"
    system bin/"serpai", "--version"
    system bin/"serpai", "skills", "validate"
  end
end

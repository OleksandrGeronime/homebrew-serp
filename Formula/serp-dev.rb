class SerpDev < Formula
  desc "SERP development files, generator, acceptance-test instrument, and AI runner"
  homepage "https://github.com/OleksandrGeronime/serp"
  license "Proprietary"

  on_macos do
    on_arm do
      version "0.15.1"
      revision 1
      url "https://github.com/OleksandrGeronime/serp/releases/download/v#{version}/serp-dev-#{version}-arm64_sequoia-r1.tar.gz"
      sha256 "a89a578edb768dbd3d1639810a55496ed211db76cdd76f040dea963637852b4e"
    end
    on_intel do
      version "0.12.5"
      url "https://github.com/OleksandrGeronime/serp/releases/download/v#{version}/serp-dev-#{version}-x86_64_sequoia.tar.gz"
      sha256 "1ea8ce9b94a2f1a11e00dff3dd7829c995fe6755c8302a67122e728393afc2ef"
    end
  end

  depends_on "OleksandrGeronime/serp/serp"
  # serptest is a Python application: product test engines run in a real interpreter.
  on_arm do
    depends_on "googletest"
    depends_on "python@3.13"
  end

  def install
    # Namelinks for runtime libs (versioned files come from the `serp` dependency)
    lib.install Dir["lib/libserp_*.dylib"].reject { |f| f =~ /\.\d+\./ }
    # Full install for dev-only libs (runtime adapter + test engine)
    lib.install Dir["lib/libserp_runtime*.dylib"]
    lib.install "lib/libserp_test_engine.a" if version >= "0.15.1"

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
    if version >= "0.15.1"
      (libexec/"serptest").install Dir["libexec/serptest/*"]
      bin.write_exec_script libexec/"serptest/serptest"
    end

    # serpai standalone bundle is kept separate from serpgen's sibling libraries.
    (libexec/"serpai").install Dir["libexec/serpai/*"]
    bin.write_exec_script libexec/"serpai/serpai"
  end

  # Homebrew's post_install sandbox cannot write to the home directory, so the per-user skills
  # install (what makes every SERP project's agents find SERP knowledge) is one explicit step.
  def caveats
    return if version < "0.15.1"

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
    assert_predicate share/"serp/ui/swiftui/SerpHmiRuntime.swift", :exist?
    system bin/"serpgen", "--version"
    system bin/"serpai", "--version"
    if version >= "0.15.1"
      assert_predicate lib/"libserp_test_engine.a", :exist?
      assert_predicate share/"serp/ui/lvgl/include/serp_ui/lvgl/HmiRuntime.hpp", :exist?
      assert_predicate share/"serp/ui/swiftui/SerpHmiViewScreen.swift", :exist?
      system bin/"serptest", "--help"
      system bin/"serpai", "skills", "validate"
    else
      assert_predicate share/"serp/ui/lvgl/include/serp_ui/lvgl/ScreenHost.hpp", :exist?
      assert_predicate share/"serp/ui/swiftui/SerpHmiLayout.swift", :exist?
      assert_predicate share/"serp/ui/swiftui/SerpHmiScreenHost.swift", :exist?
      assert_predicate share/"serp/ui/compose/SerpHmiRuntime.kt", :exist?
    end
  end
end

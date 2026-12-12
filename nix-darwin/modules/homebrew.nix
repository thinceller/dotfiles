{ ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      # GUI アプリ (casks) は各アプリの自動更新に任せる。darwin-rebuild 中の
      # 更新は起動中のアプリを壊すことがある (dia で発生) ため upgrade しない。
      # brews の更新も手動 (`brew upgrade`) になる点に注意。
      # メタデータは更新する。古い cask 定義のままだと、新規追加した cask が
      # 配布元から消えた旧版 URL を取りに行き 404 で activation ごと失敗する。
      autoUpdate = true;
      upgrade = false;
      # nix-darwin master (2026-06-17 以降) は cleanup = "uninstall" 時に
      # deprecated な --cleanup ではなく --force-cleanup を渡すようになった。
      cleanup = "uninstall";
    };
    # Homebrew 6.0 は HOMEBREW_REQUIRE_TAP_TRUST がデフォルト有効となり、非公式 tap は
    # `trusted: true` を Brewfile で明示しないと brew bundle install の cleanup フェーズ
    # (内部で brew cleanup を呼ぶ) が UntrustedTapError で exit 1 になる。
    taps = [
      {
        name = "nikitabobko/tap";
        trusted = true;
      }
      {
        name = "abue-ammar/tinycast";
        trusted = true;
      }
    ];
    casks = [
      "1password"
      "aerospace"
      "alacritty"
      "arc"
      "azookey"
      "chatgpt"
      "claude"
      "devin-desktop"
      "firefox"
      "ghostty"
      "herdr-app"
      "hhkb-studio"
      "karabiner-elements"
      "keycastr"
      "linear"
      "logi-options+"
      "microsoft-edge"
      "nani"
      "obsidian"
      "opencode-desktop"
      "orbstack"
      "raycast"
      "shottr"
      "thaw"
      "thebrowsercompany-dia"
      "tinycast"
      "visual-studio-code"
      "wezterm"
      "zen"
    ];
  };
}

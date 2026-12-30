_:
let
  configs = ../configs;
in
{
  # ホームディレクトリ直下のファイル
  # NOTE: ~/.homebrew/trust.json は nix-darwin/modules/homebrew.nix の preActivation で
  # 管理する (home.file 経由だと trust.json が Nix store への symlink になり、Homebrew 6.x が
  # brew bundle 後に trust store を書き戻そうとして "Refusing to write insecure trust store" で
  # 停止するため)。
  home.file = {
    # herdr プロジェクトランチャー (configs/bin/herdr-launch)。
    ".local/bin/herdr-launch" = {
      source = configs + /bin/herdr-launch;
    };
  };

  # ディレクトリに `recursive = true` は付けない。付けると home-manager が既存の
  # ディレクトリ symlink を辿り、リンク先の中に個別の symlink を作ってしまう。
  xdg.configFile = {
    # AeroSpace
    "aerospace" = {
      source = configs + /.config/aerospace;
    };
    # Alacritty
    "alacritty" = {
      source = configs + /.config/alacritty;
    };
    # Ghostty
    "ghostty/config.ghostty" = {
      source = configs + /.config/ghostty/config.ghostty;
    };
    # herdr
    # 単一ファイル symlink にする理由: herdr は ~/.config/herdr/ 配下に
    # herdr.log / herdr-server.log / agent-detection/ ローカル override を
    # 書くため、ディレクトリごと symlink すると書き込みが弾かれる。
    "herdr/config.toml" = {
      source = configs + /.config/herdr/config.toml;
    };
    # karabiner
    # Nix store 上の読み取り専用ファイルになるため、GUI での変更は保存されない。
    # https://github.com/pqrs-org/Karabiner-Elements/issues/3248
    "karabiner" = {
      source = configs + /.config/karabiner;
    };
    # Neovim
    # init.lua は programs.neovim が生成するため、lua/ 配下のみを symlink する。
    "nvim/lua" = {
      source = configs + /.config/nvim/lua;
    };
    # pnpm
    "pnpm" = {
      source = configs + /.config/pnpm;
    };
    "cage" = {
      source = configs + /.config/cage;
    };
    # WezTerm
    "wezterm/wezterm.lua" = {
      source = configs + /.config/wezterm/wezterm.lua;
    };
  };
}

{
  ...
}:
{
  # NOTE: services.aerospace を有効にすると AeroSpace.app が /Applications/Nix Apps/ に配置され、
  # darwin-rebuild switch のたびに macOS の "App Management" TCC 権限がリセットされる問題があるため無効化
  # （Alacritty などから darwin-rebuild が打てなくなる）
  # 自作フォーク (github.com/thinceller/AeroSpace) を home-manager の activation で
  # /Applications/AeroSpace.app と ~/.local/bin/aerospace にインストールする
  # (home-manager/programs/aerospace)。
  # upstream の cask を宣言すると darwin-rebuild switch でフォーク版が上書き・削除されうるので、
  # homebrew.nix に aerospace cask を戻さないこと。
  # 設定は configs/.config/aerospace/aerospace.toml で管理（home-manager/files.nix の symlink 経由）
  services.aerospace.enable = false;
}

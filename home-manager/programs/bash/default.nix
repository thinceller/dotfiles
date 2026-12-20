# darwin 専用の bash 設定。portable 部分は common.nix にある。
{
  lib,
  ...
}:
{
  imports = [ ./common.nix ];

  programs.bash = {
    # common.nix の ~/.local/bin より先に積み、~/.local/bin を PATH の先頭に保つ。
    bashrcExtra = lib.mkOrder 500 ''
      _path_prepend /opt/homebrew/bin
      _path_prepend /Applications/Obsidian.app/Contents/MacOS
      _path_prepend /Applications/Ghostty.app/Contents/MacOS
    '';
    profileExtra = ''
      # Added by OrbStack: command-line tools and integration
      source ~/.orbstack/shell/init.bash 2>/dev/null || :
    '';
    initExtra = ''
      eval "$(wt config shell init bash)"
      source <(op completion bash)

      alias ccc='cage claude'
      # sandbox-exec が /bin/ps をブロックするため ccstatusline の
      # ターミナル幅検出が失敗する。COLUMNS を明示的に渡して回避。
      scc() {
        local git_root
        if ! git_root=$(git rev-parse --show-toplevel 2>/dev/null); then
          echo "Not in a git repository"
          return 1
        fi
        cd "$git_root" || return
        COLUMNS=$(tput cols) cage claude --dangerously-skip-permissions "$@"
      }
    '';
  };
}

# bash の portable 設定 (darwin / linux 共通)。
# darwin 専用 (homebrew PATH, op/wt completion, cage 系) は default.nix、
# サーバー追加分は server.nix に置く。
#
# fish の機能は次で置き換える:
#   autosuggestion / syntax highlight / 補完メニュー / abbr / 履歴共有 → ble.sh
#   hydro prompt → starship
#   fish-ghq (Ctrl-G) → ble-bind で ghq + fzf
{
  config,
  lib,
  pkgs,
  userConfig,
  ...
}:
let
  inherit (userConfig) homeDir;

  # ble.sh の sabbrev は Space で展開される。fish の setCursor 相当の機能はない。
  abbrs = {
    gs = "git status --short --branch";
    gcim = "git commit -m";
    gcf = "git commit --fixup";
    gri = "git rebase -i";
    gsw = "git switch -c";
    gca = "git commit --amend --no-edit";
    gd = "git diff --no-index";
    null = ">/dev/null 2>&1";
    fbr = "git branch --list | fzf --preview \"git log --pretty=format:'%h %cd %s' --date=format:'%Y-%m-%d %H:%M' {}\" | xargs git switch";
    dc = "docker compose";
  };
in
{
  # herdr-launch (configs/bin/herdr-launch) と各リポジトリの .herdr-setup.fish が
  # fish スクリプトのため、ログインシェルをやめた後もインタプリタとしては残す。
  home.packages = [ pkgs.fish ];

  programs.bash = {
    enable = true;
    historySize = 100000;
    historyFileSize = 100000;
    historyControl = [
      "erasedups"
      "ignoreboth"
    ];
    shellOptions = [
      "histappend"
      "extglob"
      "globstar"
      "checkjobs"
      "autocd"
    ];

    # 非対話の login shell (`bash -lc ...`) でも効かせたいので bashrcExtra に置く。
    bashrcExtra = lib.mkMerge [
      (lib.mkOrder 100 ''
        # fish と違い bash は hm-session-vars.sh を login shell (~/.profile) でしか読まないため、
        # 非 login の bash (ssh <host> <cmd> など) でも読む。二重読み込みはファイル側で防がれる。
        . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"

        _path_prepend() {
          case ":$PATH:" in
            *":$1:"*) ;;
            *) PATH="$1:$PATH" ;;
          esac
        }
      '')
      ''
        _path_prepend ${homeDir}/.local/bin
      ''
    ];

    initExtra = lib.mkMerge [
      # ble.sh は .bashrc の先頭で読み込み、最後に attach する (ble.sh README の推奨)。
      (lib.mkOrder 50 ''
        source ${pkgs.blesh}/share/blesh/ble.sh --attach=none
      '')
      ''
        # Nix で管理しない、マシンごとの環境変数。
        if [[ -f "${config.xdg.configHome}/bash/env.sh" ]]; then
          source "${config.xdg.configHome}/bash/env.sh"
        fi

        eval "$(herdr completion bash)"

        # ble.sh は `bash -ic` や TTY なしでは読み込まれないので、その場合は飛ばす。
        if [[ ''${BLE_VERSION-} ]]; then
          bleopt history_share=1
          # fish と同じく Enter でも略語を展開してから実行する。
          bleopt edit_magic_accept=sabbrev:verify-syntax
          ${lib.concatStringsSep "\n  " (
            lib.mapAttrsToList (k: v: "ble-sabbrev ${lib.escapeShellArg "${k}=${v}"}") abbrs
          )}

          __ghq_cd() {
            local repo
            repo=$(ghq list --full-path | fzf --prompt='repo> ') || return
            cd -- "$repo"
          }
          ble-bind -c C-g __ghq_cd
        fi

        # nvim の :terminal から起動された bash では direnv state が継承されるが
        # _path_prepend / mise activate に PATH を上書きされる。reload で復元する。
        if [[ -n ''${NVIM-} && -n ''${DIRENV_DIR-} ]]; then
          direnv reload 2>/dev/null
        fi
      ''
      (lib.mkOrder 9999 ''
        [[ ! ''${BLE_VERSION-} ]] || ble-attach
      '')
    ];
  };

  # hydro (tokyonight palette) の見た目に寄せる。
  programs.starship = {
    enable = true;
    settings = {
      format = "$hostname$directory$git_branch$git_status$cmd_duration$line_break$character";
      # SSH 接続中は prompt 先頭にホスト名を出す。
      # ローカルとリモートで shell 設定が同一なため、接続の成否が prompt から判別できない。
      hostname = {
        ssh_only = true;
        format = "[$hostname]($style) ";
        style = "#9ece6a";
      };
      directory = {
        truncation_length = 1;
        fish_style_pwd_dir_length = 1;
        truncate_to_repo = false;
        style = "#7dcfff";
      };
      git_branch = {
        format = "[$branch]($style)";
        style = "#bb9af7";
      };
      git_status = {
        format = "([$all_status$ahead_behind]($style)) ";
        style = "#bb9af7";
      };
      cmd_duration = {
        format = "[$duration]($style) ";
        style = "#e0af68";
      };
      character = {
        success_symbol = "[❱](#7aa2f7)";
        error_symbol = "[❱](#f7768e)";
      };
    };
  };
}

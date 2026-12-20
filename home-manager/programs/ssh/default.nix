{
  lib,
  pkgs,
  userConfig,
  ...
}:
{
  programs.ssh = {
    enable = true;
    # `Host *` を完全に自前管理する (home-manager 既定の Host * は出力しない)。
    enableDefaultConfig = false;
    # orbstack が `~/.orbstack/ssh/config` を動的に管理するため、それを include するだけにする。
    # orbstack は初回のみ ~/.ssh/config に追記するため、home-manager 生成後の再追記は発生しない。
    # `~/.ssh/conf.d/*` は Nix 管理外のホスト設定 (機密情報を含むものや一時的なもの) を置く場所。
    includes = [
      "~/.orbstack/ssh/config"
      "~/.ssh/conf.d/*"
    ];

    # settings は freeform で OpenSSH のディレクティブ名を直接キーに使う (旧 matchBlocks)。
    settings = {
      # admin 主経路: Tailscale (MagicDNS で tailnet IP に解決)。
      # Tailscale SSH なので鍵認証は tailscaled が処理 (IdentityFile 不要)。
      "oberon" = {
        HostName = "oberon";
        User = "thinceller";
        ServerAliveInterval = 60;
        # 手元の LC_ALL=ja_JP.UTF-8 がそのまま渡ると、ja_JP の locale を持たない
        # oberon の bash が警告を出し、nix copy や rsync のプロトコルが壊れる。
        SetEnv.LC_ALL = "C.UTF-8";
      };
      # fallback: cloudflared 経由 (Tailscale 故障時 / 経路系 deploy 時)。
      "oberon-cf" = {
        HostName = "oberon.thinceller.dev";
        User = "thinceller";
        IdentityFile = "~/.ssh/id_ed25519";
        ProxyCommand = "cloudflared access ssh --hostname %h";
        ServerAliveInterval = 60;
        SetEnv.LC_ALL = "C.UTF-8";
      };
      # Forgejo SSH clone: clone URL は git@forgejo.thinceller.dev だが
      # tunnel ingress は forgejo-ssh.thinceller.dev に分かれているため、
      # ProxyCommand で別 hostname に流す非対称構成。
      "forgejo.thinceller.dev" = {
        HostName = "forgejo.thinceller.dev";
        User = "git";
        IdentityFile = "~/.ssh/id_ed25519";
        ProxyCommand = "cloudflared access ssh --hostname forgejo-ssh.thinceller.dev";
        ServerAliveInterval = 60;
      };
    }
    // lib.optionalAttrs (pkgs.stdenv.hostPlatform.isDarwin && userConfig.isPersonal) {
      # 個人 Mac 限定: Claude Code Remote Control でモバイル操作中は 1Password の
      # 鍵利用承認が押せず止まるため、github.com だけ Secure Enclave 鍵 (Touch ID 不要)
      # を使う。鍵ファイルは Nix 管理外で手動作成 (docs/reference/SECURE_ENCLAVE_SSH.md 参照)。
      # `IdentityAgent none` は下の `Host *` の 1Password agent を無効化するため。
      # home-manager は `Host *` を必ず最後に出力するので順序は問題ない。
      "github.com" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/id_github_se";
        IdentitiesOnly = "yes";
        IdentityAgent = "none";
        SecurityKeyProvider = "/usr/lib/ssh-keychain.dylib";
      };
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      # macOS 限定: 1Password の SSH agent を全ホストに適用。
      # `IdentityAgent` のパスに空白が含まれるため、ダブルクオートを値ごと出力する。
      "*".IdentityAgent = "\"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock\"";
    };
  };

  # `Include ~/.ssh/conf.d/*` の受け皿。ディレクトリが無いと毎回 ssh が
  # `No such file or directory` を stderr に吐くため、activation で用意しておく。
  # ssh は ~/.ssh とその配下を 700 でないと拒否するので、パーミッションも合わせる。
  home.activation.sshConfDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    CONF_D="$HOME/.ssh/conf.d"
    if [ ! -d "$CONF_D" ]; then
      ${pkgs.coreutils}/bin/mkdir -p "$CONF_D"
    fi
    ${pkgs.coreutils}/bin/chmod 700 "$CONF_D"
  '';
}

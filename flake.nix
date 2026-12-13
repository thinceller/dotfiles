{
  description = "thinceller's nix configurations";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://thinceller-dotfiles.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "thinceller-dotfiles.cachix.org-1:ygv46mR2J9KTVXN+c13mtokug8dwhYmuYdoXaAGKIBY="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # NixOS サーバ (oberon) 用は cache hit 率の高い stable channel を使う。
    # unstable はビルドキャッシュが Hydra に追いつかないことがあり、
    # 2GB RAM の kexec installer 上で大きな build が走ると OOM するため。
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";
    # activate-user 削除 (nix-darwin #1825) の直前に固定。comin の darwin deploy が
    # activate-user を前提にしており壊れるため (nlewo/comin#238)。comin input を
    # comin#239 を含む rev に上げたら pin を外し、update.yml の pinned からも消す。
    nix-darwin = {
      url = "github:LnL7/nix-darwin/99de553ddfa9052644c6df5f621eb0ddc6812e51";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # oberon (NixOS stable) 用。HM master は nixpkgs unstable の
    # lib/services/lib.nix を要求し stable pkgs では評価できないため、
    # stable と同世代の release branch を別 input で持つ。
    home-manager-stable = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # oberon を pull 型 GitOps でデプロイするためのツール。
    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    edgepkgs = {
      url = "github:natsukium/edgepkgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cage = {
      url = "github:Warashi/cage";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gh-prism = {
      url = "github:kawarimidoll/gh-prism";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hunk = {
      url = "github:modem-dev/hunk";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # master 追従 (preview 相当)。`nix run .#update` で最新化される。
    herdr = {
      url = "github:ogulcancelik/herdr";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # codex 0.125.0 (gpt-5.5 サポート: 0.123 以降) を含む nixpkgs リビジョン。
    # cache.nixos.org にビルド済みの最新を選んでいる。
    # 通常の nixpkgs が追いついたら削除する。
    nixpkgs-codex.url = "github:NixOS/nixpkgs/0de8465d2b54";
    # gh 2.99.0 を含む nixpkgs リビジョン。
    # cache.nixos.org にビルド済みの最新を選んでいる。
    # 通常の nixpkgs が追いついたら削除する。
    nixpkgs-gh.url = "github:NixOS/nixpkgs/9387b3fcc0c2";
    # cloudflared 2026.10.3 (Go 1.27.3 ビルド: eMudhra 中間証明書の失効対応) を含む
    # nixos-unstable-small のリビジョン。oberon の services.cloudflared.package 用。
    # 通常の nixpkgs が 2026.10.2 以上に追いついたら削除する (pin なので update PR は来ない)。
    nixpkgs-cloudflared.url = "github:NixOS/nixpkgs/efdabaf43b36";
    # hermes-agent は nixos-unstable + uv2nix で独自ビルドするため nixpkgs follows は付けない。
    # oberon の本番稼働に直結するので main ではなくリリースタグに pin する
    # (2026-09-02 の main は py-modules 漏れで gateway がクラッシュループした)。
    # v2026.9.7 未満は OpenCode Go が 2026-09-08 から必須化した x-opencode-session
    # ヘッダを送らず、全リクエストが 400 MissingSessionID になる。
    hermes-agent.url = "github:NousResearch/hermes-agent/v2026.9.11";
    # 自作 AeroSpace。ここで固定した rev を `nix run .#install-aerospace` がビルドして入れる。
    aerospace = {
      url = "github:thinceller/AeroSpace";
      flake = false;
    };
  };

  outputs =
    inputs@{
      flake-parts,
      git-hooks-nix,
      treefmt-nix,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];
      imports = [
        git-hooks-nix.flakeModule
        treefmt-nix.flakeModule
      ];
      flake = {
        darwinConfigurations = {
          "kohei-m4-mac-mini" = import ./hosts/kohei-m4-mac-mini { inherit inputs; };
          "SC-N-843" = import ./hosts/SC-N-843 { inherit inputs; };
        };
        nixosConfigurations = {
          "oberon" = import ./hosts/oberon { inherit inputs; };
        };
      };
      perSystem =
        {
          config,
          pkgs,
          lib,
          ...
        }:
        {
          apps = {
            update = {
              type = "app";
              program = "${pkgs.writeShellScriptBin "update" ''
                set -e
                echo "Updating flake inputs..."
                nix flake update
                echo "Executing nvfetcher..."
                nvfetcher
              ''}/bin/update";
            };
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
            install-aerospace =
              let
                # inputs.aerospace.rev だと評価時に tarball を取得してしまうので lock を直接読む
                locked = (lib.importJSON ./flake.lock).nodes.aerospace.locked;
              in
              {
                type = "app";
                program = lib.getExe (
                  pkgs.writeShellApplication {
                    name = "install-aerospace";
                    runtimeInputs = [ pkgs.git ];
                    runtimeEnv = {
                      AEROSPACE_REPO = "https://github.com/${locked.owner}/${locked.repo}.git";
                      AEROSPACE_REV = locked.rev;
                    };
                    text = builtins.readFile ./scripts/install-aerospace.sh;
                  }
                );
              };
          };

          # 更新ワークフロー (.github/workflows/update.yml) が Linux 上でビルドして
          # vendorHash を検証・更新できるように、nvfetcher 管理の Go パッケージを flake outputs として露出する。
          packages =
            let
              sources = pkgs.callPackage ./_sources/generated.nix { };
            in
            {
              tcmux = import ./home-manager/programs/tmux/tcmux.nix { inherit pkgs sources; };
              gh-pr-graph = import ./home-manager/programs/gh/gh-pr-graph.nix { inherit pkgs sources; };
            };

          pre-commit = {
            check.enable = true;
            settings = {
              src = ./.;
              hooks = {
                treefmt.enable = true;
              };
            };
          };

          treefmt = {
            projectRootFile = "flake.nix";
            programs = {
              nixfmt.enable = true;
              stylua.enable = true;
            };
            settings = {
              global = {
                excludes = [
                  "_sources/**"
                ];
              };
            };
          };

          devShells = {
            default = pkgs.mkShell {
              # see:
              # * https://github.com/numtide/treefmt-nix#flake-parts
              # * https://community.flake.parts/haskell-flake/devshell#composing-devshells
              inputsFrom = [
                config.pre-commit.devShell
                config.treefmt.build.devShell
              ];
            };
          };
        };
    };
}

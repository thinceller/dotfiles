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
    # activate-user 削除 (nix-darwin #1825) の直前に固定。comin の darwin deploy が
    # activate-user を前提にしており壊れるため (nlewo/comin#238)。comin を
    # comin#239 を含む rev に上げたら pin を外し、update.yml の pinned からも消す。
    nix-darwin = {
      url = "github:LnL7/nix-darwin/99de553ddfa9052644c6df5f621eb0ddc6812e51";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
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
    # 自作 AeroSpace。ここで固定した rev のビルド済み Release を `nix run .#install-aerospace` が入れる。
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
        darwinConfigurations.example = import ./examples/darwin { inherit inputs; };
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
                    runtimeInputs = [ pkgs.curl ];
                    runtimeEnv = {
                      AEROSPACE_REPO = "${locked.owner}/${locked.repo}";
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

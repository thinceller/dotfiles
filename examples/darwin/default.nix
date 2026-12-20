# このリポジトリのモジュールを組み合わせた nix-darwin 構成の例。
# CI はこれをビルドして、モジュールが壊れていないことを確かめ、cachix に載せる。
# 実機の構成は別リポジトリでこのリポジトリを flake input として読み込んでいる。
{ inputs }:
let
  inherit (inputs)
    self
    nixpkgs
    nix-darwin
    home-manager
    edgepkgs
    nix-index-database
    gh-prism
    cage
    nixpkgs-codex
    nixpkgs-gh
    hunk
    herdr
    ;
  system = "aarch64-darwin";
  userConfig =
    let
      username = "thinceller";
      homeDir = "/Users/${username}";
    in
    {
      inherit username homeDir system;
      uid = 501;
      hostname = "example";
      dotfilesDir = homeDir + "/.dotfiles";
      isPersonal = true;
    };

  pkgs-codex = import nixpkgs-codex { inherit system; };
  pkgs-gh = import nixpkgs-gh { inherit system; };

  pkgs = import nixpkgs {
    inherit system;
    config.allowUnfree = true;
    overlays = [
      edgepkgs.overlays.default
      (_final: _prev: {
        cage = cage.packages.${system}.default;
        herdr = herdr.packages.${system}.default;
        codex = pkgs-codex.codex;
        gh = pkgs-gh.gh;
      })
    ];
  };

  sources = pkgs.callPackage ../../_sources/generated.nix { };
in
nix-darwin.lib.darwinSystem {
  inherit pkgs;
  specialArgs = {
    inherit self system userConfig;
  };
  modules = [
    ../../nix-darwin/modules/users.nix
    ../../nix-darwin/modules/shells.nix
    ../../nix-darwin/modules/fonts.nix
    ../../nix-darwin/modules/nix.nix
    ../../nix-darwin/modules/nix-linux-builder.nix
    ../../nix-darwin/modules/system.nix
    ../../nix-darwin/modules/networking.nix
    ../../nix-darwin/modules/homebrew.nix
    ../../nix-darwin/modules/services/aerospace.nix
    ../../nix-darwin/modules/services/karabiner-elements.nix
    ../../nix-darwin/modules/programs/1password.nix
    home-manager.darwinModules.home-manager
    {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.backupFileExtension = "backup";
      home-manager.sharedModules = [
        nix-index-database.homeModules.nix-index
        gh-prism.homeManagerModules.default
        hunk.homeManagerModules.default
      ];
      home-manager.extraSpecialArgs = {
        inherit userConfig sources;
      };
      home-manager.users.${userConfig.username} = {
        imports = [
          ../../home-manager/programs
          ../../home-manager/modules/common.nix
          ../../home-manager/modules/pkgs
          ../../home-manager/files.nix
          ../../home-manager/services
        ];
      };
    }
  ];
}

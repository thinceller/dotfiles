# 自作フォーク (github.com/thinceller/AeroSpace) を switch / comin の適用時に入れる。
# nix store から直接起動せず /Applications にコピーするのは、更新のたびにパスが変わると
# アクセシビリティ許可とログイン項目が外れうるため。
{
  pkgs,
  lib,
  sources,
  ...
}:
let
  installAerospace = import ./install.nix { inherit pkgs sources; };
in
{
  home.activation = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    # linkGeneration の後: 新しい AeroSpace が新しい aerospace.toml を読んで起動するようにする
    installAerospace = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run ${lib.getExe installAerospace} \
        || warnEcho "AeroSpace を更新できませんでした。nix run .#install-aerospace で入れ直してください"
    '';
  };
}

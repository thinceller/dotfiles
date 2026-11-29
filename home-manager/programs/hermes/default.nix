{
  config,
  lib,
  userConfig,
  ...
}:
let
  hermesHome = "${config.home.homeDirectory}/.hermes";
in
lib.mkIf (userConfig.hostname == "kohei-m4-mac-mini") {
  # 本体は公式インストーラで導入する (upstream の Nix パッケージは pnpm 依存の
  # 固定ハッシュが aarch64-darwin で一致せずビルドできない)。
  # 設定の実体は private リポジトリ thinceller/dot-hermes の clone にあり、clone への
  # symlink も dot-hermes の bin/link が張る。symlink の宣言と先のファイルを同じ commit で
  # 反映するため。ここでは secret の配置だけを持つ。
  # 手順は docs/reference/hermes-mac-mini.md を参照。
  sops.secrets."hermes-env" = {
    sopsFile = ../../../secrets/hermes-mac.env;
    format = "dotenv";
    path = "${hermesHome}/.env";
  };

  # thinceller-hermes (GitHub machine account) の SSH 秘密鍵。vault の clone に設定した
  # core.sshCommand が読む。個人の Secure Enclave 鍵は無人の push に使えないため分ける。
  # 鍵の実体は oberon と共有している (secrets/oberon.yaml)。oberon の Hermes を
  # 撤去するときに、このキーを消さないこと。
  sops.secrets."hermes-github-ssh-key" = {
    sopsFile = ../../../secrets/oberon.yaml;
    path = "${hermesHome}/github-ssh-key";
    mode = "0400";
  };
}

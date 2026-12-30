# configs

`home-manager/files.nix` で配置する設定ファイルを格納するディレクトリ。

基本的にはこのディレクトリの構造の通りに、ホームディレクトリ直下へ Nix store 経由の symlink を作成する。
編集した内容は switch するまで反映されない。

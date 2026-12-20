# dotfiles

management dotfiles

## Documentation

ドキュメントは `docs/reference/` (ストック: 継続参照) と `docs/plans/` (フロー: 実装計画の履歴) に分けて管理している。

### Reference (ストック)

- [Secure Enclave SSH](docs/reference/SECURE_ENCLAVE_SSH.md) - Manual setup of a Secure Enclave SSH key for github.com on personal Macs (not managed by Nix)
- [Linux builder](docs/reference/LINUX_BUILDER.md) / [bootstrap](docs/reference/linux-builder-bootstrap.md) - nix-darwin の Linux builder VM

### Plans (フロー)

実装計画の履歴は `docs/plans/` を参照。

## Usage

### Update dependencies

```bash
# update flake.lock and _sources by nvfetcher
$ nix run .#update
```

### Build the example configuration

このリポジトリは共通モジュールと構成例 (`examples/darwin`) だけを持つ。
実機の構成は、このリポジトリを flake input として読み込む別のリポジトリにある。

```bash
$ nix build .#darwinConfigurations.example.system --no-link
```

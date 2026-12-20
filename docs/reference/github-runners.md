# GitHub Actions self-hosted runner (kohei-m4-mac-mini)

`nix-darwin/modules/services/github-runners.nix` で、thinceller/personal-agent 用の runner を
launchd daemon `org.nixos.github-runner-personal-agent` として動かしている。

- 実行ユーザー: `_github-runner` (uid / gid 533、nix-darwin が作成)
- ラベル: `self-hosted`, `macOS`, `ARM64`, `personal-agent`
- 状態 (登録情報): `/var/lib/github-runners/personal-agent/`
- 作業ディレクトリ: `/private/var/lib/github-runners/_work/personal-agent/`
- ログ: `/var/log/github-runners/personal-agent/`

## 登録 (初回、または登録し直すとき)

登録トークンは 1 時間で失効する使い捨てで、登録後は `.runner` などの状態ファイルで
認証するため、リポジトリ (sops 含む) には置かない。

1. GitHub の personal-agent → Settings → Actions → Runners → New self-hosted runner に
   出る登録トークンをコピーする
2. Mac mini で持ち主と権限を付けた状態で一度に書き込む (末尾の改行は起動スクリプトが落とす)

   ```bash
   pbpaste | sudo install -m 600 -o _github-runner -g _github-runner /dev/stdin /var/lib/github-runners/personal-agent.token
   ```

   launchd が tokenFile の変更を見て runner を起動し直し、登録する。Idle にならなければ
   `sudo launchctl kickstart -k system/org.nixos.github-runner-personal-agent` で起動し直す。
3. Runners に Idle で出ることを確かめる

登録し直すときは、GitHub 側で古い runner を消し、
`sudo rm -rf /var/lib/github-runners/personal-agent/{.runner,.credentials,.credentials_rsaparams}`
してから同じ手順でトークンを置く (`.runner` がある間は tokenFile を読まない)。

## 確認

```bash
# 個人データに触れないこと。/Users/thinceller は 750 + group staff なので、
# _github-runner が staff に入っていなければ Permission denied になる。
# 一覧が出たら chmod 700 /Users/thinceller で閉じる
dsmemberutil checkmembership -U _github-runner -G staff
sudo -u _github-runner ls /Users/thinceller

sudo launchctl print system/org.nixos.github-runner-personal-agent | head
tail -f /var/log/github-runners/personal-agent/launchd-stderr.log
```

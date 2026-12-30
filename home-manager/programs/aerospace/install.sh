# フォークの CI がビルドした Release (AEROSPACE_ZIP) を /Applications と ~/.local に入れる。
# AEROSPACE_ZIP と AEROSPACE_REV は install.nix が _sources から渡す。

# home-manager の activation は macOS 標準コマンドを PATH に含まない
PATH="$PATH:/usr/bin:/bin"

app=/Applications/AeroSpace.app
prefix="$HOME/.local"

# 実行ファイルにはビルド元の commit hash が埋め込まれている。
# switch のたびに AeroSpace を再起動しないよう、同じ版なら何もしない。
if grep -qF "$AEROSPACE_REV" "$app/Contents/MacOS/AeroSpace" 2>/dev/null \
  && grep -qF "$AEROSPACE_REV" "$prefix/bin/aerospace" 2>/dev/null; then
  echo "AeroSpace $AEROSPACE_REV is already installed"
  exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
ditto -x -k "$AEROSPACE_ZIP" "$work"
dist="$(echo "$work"/AeroSpace-v*/)"
codesign --verify --strict "${dist}AeroSpace.app"

# 起動中のアプリを止めるのは置き換えが済んでから。
# 権限不足などで置き換えに失敗しても、古い AeroSpace が動き続けるようにする。
rm -rf "$app.new" "$app.old"
ditto "${dist}AeroSpace.app" "$app.new"
if [ -e "$app" ]; then mv "$app" "$app.old"; fi
if ! mv "$app.new" "$app"; then
  if [ -e "$app.old" ]; then mv "$app.old" "$app"; fi
  exit 1
fi

mkdir -p \
  "$prefix/bin" \
  "$prefix/share/man/man1" \
  "$prefix/share/zsh/site-functions" \
  "$prefix/share/fish/vendor_completions.d" \
  "$prefix/share/bash-completion/completions"
cp "${dist}manpage/"*.1 "$prefix/share/man/man1"
cp "${dist}shell-completion/zsh/_aerospace" "$prefix/share/zsh/site-functions/_aerospace"
cp "${dist}shell-completion/fish/aerospace.fish" "$prefix/share/fish/vendor_completions.d/aerospace.fish"
cp "${dist}shell-completion/bash/aerospace" "$prefix/share/bash-completion/completions/aerospace"

pkill -x AeroSpace || true
# AeroSpace は SIGTERM でウィンドウを元に戻してから終了するので、終わるのを待つ。
for _ in $(seq 100); do
  pgrep -x AeroSpace >/dev/null || break
  sleep 0.1
done
if pgrep -x AeroSpace >/dev/null; then
  echo "起動中の AeroSpace が終了しません" >&2
  exit 1
fi
open "$app" || echo "AeroSpace を起動できませんでした。次のログイン時に起動します" >&2
rm -rf "$app.old"

# 冒頭の判定は CLI の版も見るので、CLI を最後に入れれば途中で失敗した更新は次回やり直される
install -m 755 "${dist}bin/aerospace" "$prefix/bin/aerospace"
echo "Installed AeroSpace $AEROSPACE_REV to $app and $prefix/bin/aerospace"

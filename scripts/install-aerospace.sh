# flake.lock で固定した自作 AeroSpace を、フォークの CI がビルドした GitHub Release から入れる。
# AEROSPACE_REPO (owner/repo) と AEROSPACE_REV は flake.nix が flake.lock の aerospace input から渡す。
# Release はフォークの .github/workflows/release.yml が main の commit ごとに build-<sha> で作る。

url="https://github.com/$AEROSPACE_REPO/releases/download/build-$AEROSPACE_REV/AeroSpace.zip"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

echo "Downloading $url"
if ! curl -fL --retry 3 -o "$work/AeroSpace.zip" "$url"; then
  echo "build-$AEROSPACE_REV の Release を取得できませんでした。" >&2
  echo "フォークの CI がまだビルド中か失敗しています: https://github.com/$AEROSPACE_REPO/actions" >&2
  exit 1
fi
ditto -x -k "$work/AeroSpace.zip" "$work"
dist="$(echo "$work"/AeroSpace-v*/)"
codesign --verify --strict "${dist}AeroSpace.app"

# 起動中のアプリを置き換えるのは展開が済んでから。失敗しても AeroSpace が消えた状態にしない。
rm -rf /Applications/AeroSpace.app.new
ditto "${dist}AeroSpace.app" /Applications/AeroSpace.app.new
xattr -dr com.apple.quarantine /Applications/AeroSpace.app.new 2>/dev/null || true
pkill -x AeroSpace || true
# AeroSpace は SIGTERM でウィンドウを元に戻してから終了するので、終わるのを待つ。
for _ in $(seq 100); do
  pgrep -x AeroSpace >/dev/null || break
  sleep 0.1
done
rm -rf /Applications/AeroSpace.app.old
if [ -e /Applications/AeroSpace.app ]; then mv /Applications/AeroSpace.app /Applications/AeroSpace.app.old; fi
mv /Applications/AeroSpace.app.new /Applications/AeroSpace.app
rm -rf /Applications/AeroSpace.app.old

prefix="$HOME/.local"
mkdir -p \
  "$prefix/bin" \
  "$prefix/share/man/man1" \
  "$prefix/share/zsh/site-functions" \
  "$prefix/share/fish/vendor_completions.d" \
  "$prefix/share/bash-completion/completions"
install -m 755 "${dist}bin/aerospace" "$prefix/bin/aerospace"
cp "${dist}manpage/"*.1 "$prefix/share/man/man1"
cp "${dist}shell-completion/zsh/_aerospace" "$prefix/share/zsh/site-functions/_aerospace"
cp "${dist}shell-completion/fish/aerospace.fish" "$prefix/share/fish/vendor_completions.d/aerospace.fish"
cp "${dist}shell-completion/bash/aerospace" "$prefix/share/bash-completion/completions/aerospace"

open /Applications/AeroSpace.app
echo "Installed AeroSpace $AEROSPACE_REV to /Applications/AeroSpace.app and $prefix/bin/aerospace"

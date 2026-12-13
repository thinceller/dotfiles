# flake.lock で固定した自作 AeroSpace をビルドしてインストールする。
# AEROSPACE_REPO と AEROSPACE_REV は flake.nix が flake.lock の aerospace input から渡す。

# ビルドは git の作業ツリーを要求するので、flake input の store path ではなく clone を使う。
# 増分ビルドのキャッシュ (.build などは gitignore 済み) を残すため、場所は固定にする。
dir="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/aerospace"
if [ ! -d "$dir/.git" ]; then
  mkdir -p "$(dirname "$dir")"
  git clone "$AEROSPACE_REPO" "$dir"
fi
git -C "$dir" fetch origin "$AEROSPACE_REV"
# 前回のビルドが追跡ファイルを書き換えていても checkout できるようにする。
git -C "$dir" checkout --force --detach "$AEROSPACE_REV"

# direnv で入った devShell (dotfiles 自身のものなど) の CC / LD などが残っていると、
# xcodebuild がそれをビルド設定として読み、ld に clang 用のオプションを渡して失敗する。
unset CC CXX LD AR AS NM RANLIB STRIP OBJCOPY OBJDUMP SIZE STRINGS \
  NIX_CC NIX_BINTOOLS NIX_CFLAGS_COMPILE NIX_LDFLAGS NIX_HARDENING_ENABLE

nix develop "$dir" --command "$dir/install-without-brew.sh"

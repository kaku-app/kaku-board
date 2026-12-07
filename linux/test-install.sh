#!/bin/sh
# Automated staging and default-install checks for linux/install.sh.
set -eu

linux_dir="$(CDPATH='' cd -- "$(dirname "$0")" && pwd)"
repo_root="$(CDPATH='' cd -- "$linux_dir/.." && pwd)"
prebuilt="$linux_dir/target/release/kaku-board"

if [ ! -x "$prebuilt" ]; then
    (cd "$linux_dir" && cargo build --release --locked)
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

assert_mode_755() {
    [ -f "$1" ] || fail "missing file: $1"
    mode="$(stat -c '%a' "$1")"
    [ "$mode" = "755" ] || fail "expected mode 755 on $1, got $mode"
}

assert_same_file() {
    [ -f "$1" ] || fail "missing file: $1"
    cmp -s "$1" "$2" || fail "file mismatch: $1 != $2"
}

assert_desktop_line() {
    [ -f "$1" ] || fail "missing desktop file: $1"
    grep -Fxq "$2" "$1" || fail "missing line '$2' in $1"
}

# Shims to verify cargo is not reinvoked for prebuilt binaries and cache hooks
# are skipped whenever DESTDIR is set.
mkdir -p "$tmp/shims"
cat > "$tmp/shims/cargo" <<'SHIM'
#!/bin/sh
echo "unexpected cargo invocation: $*" >&2
exit 99
SHIM
cat > "$tmp/shims/gtk-update-icon-cache" <<'SHIM'
#!/bin/sh
if [ -n "${CACHE_LOG:-}" ]; then
    printf 'gtk-update-icon-cache %s\n' "$*" >> "$CACHE_LOG"
fi
SHIM
cat > "$tmp/shims/update-desktop-database" <<'SHIM'
#!/bin/sh
if [ -n "${CACHE_LOG:-}" ]; then
    printf 'update-desktop-database %s\n' "$*" >> "$CACHE_LOG"
fi
SHIM
chmod 755 "$tmp/shims/cargo" "$tmp/shims/gtk-update-icon-cache" "$tmp/shims/update-desktop-database"

id="io.github.kaku.Board"
icon256="$repo_root/site/shared/icons/kaku-dragon.png"
icon48="$linux_dir/icons/kaku-dragon-48.png"

# 1. Staging install from source with prebuilt binary (PREFIX=/usr, DESTDIR=<tmpdir>)
stage_src="$tmp/stage-src"
cache_stage_src="$tmp/cache-stage-src.log"
PATH="$tmp/shims:$PATH" \
    CACHE_LOG="$cache_stage_src" \
    PREFIX=/usr \
    DESTDIR="$stage_src" \
    HOME="$tmp/unused-home" \
    "$linux_dir/install.sh"

assert_mode_755 "$stage_src/usr/bin/kaku-board"
assert_same_file "$stage_src/usr/bin/kaku-board" "$prebuilt"
assert_same_file "$stage_src/usr/share/icons/hicolor/256x256/apps/$id.png" "$icon256"
assert_same_file "$stage_src/usr/share/icons/hicolor/48x48/apps/$id.png" "$icon48"
desktop_src="$stage_src/usr/share/applications/$id.desktop"
assert_desktop_line "$desktop_src" "Exec=/usr/bin/kaku-board"
assert_desktop_line "$desktop_src" "Icon=$id"
assert_desktop_line "$desktop_src" "StartupWMClass=$id"
if grep -Fq "$stage_src" "$desktop_src"; then
    fail "DESTDIR leaked into $desktop_src"
fi
if [ -s "$cache_stage_src" ]; then
    fail "cache hooks ran during staging install: $(cat "$cache_stage_src")"
fi

# 2. User-local default install (no PREFIX, no DESTDIR)
user_home="$tmp/user-home"
cache_user="$tmp/cache-user.log"
(
    unset PREFIX DESTDIR XDG_BIN_HOME XDG_DATA_HOME
    PATH="$tmp/shims:$PATH" \
        CACHE_LOG="$cache_user" \
        HOME="$user_home" \
        "$linux_dir/install.sh"
)

assert_mode_755 "$user_home/.local/bin/kaku-board"
assert_same_file "$user_home/.local/bin/kaku-board" "$prebuilt"
assert_same_file "$user_home/.local/share/icons/hicolor/256x256/apps/$id.png" "$icon256"
assert_same_file "$user_home/.local/share/icons/hicolor/48x48/apps/$id.png" "$icon48"
desktop_user="$user_home/.local/share/applications/$id.desktop"
assert_desktop_line "$desktop_user" "Exec=$user_home/.local/bin/kaku-board"
assert_desktop_line "$desktop_user" "Icon=$id"
assert_desktop_line "$desktop_user" "StartupWMClass=$id"
grep -Fq "gtk-update-icon-cache" "$cache_user" || fail "expected gtk-update-icon-cache in user-local install"
grep -Fq "update-desktop-database" "$cache_user" || fail "expected update-desktop-database in user-local install"

# 3. Tarball mode staging install (unpacked release directory)
tarball_dir="$tmp/tarball"
stage_tarball="$tmp/stage-tarball"
cache_stage_tarball="$tmp/cache-stage-tarball.log"
mkdir -p "$tarball_dir"
cp "$prebuilt" "$tarball_dir/kaku-board"
cp "$icon256" "$tarball_dir/kaku-board.png"
cp "$icon48" "$tarball_dir/kaku-board-48.png"
cp "$linux_dir/install.sh" "$tarball_dir/install.sh"
chmod 755 "$tarball_dir/kaku-board" "$tarball_dir/install.sh"

PATH="$tmp/shims:$PATH" \
    CACHE_LOG="$cache_stage_tarball" \
    PREFIX=/usr \
    DESTDIR="$stage_tarball" \
    HOME="$tmp/unused-home" \
    "$tarball_dir/install.sh"

assert_mode_755 "$stage_tarball/usr/bin/kaku-board"
assert_same_file "$stage_tarball/usr/bin/kaku-board" "$prebuilt"
assert_same_file "$stage_tarball/usr/share/icons/hicolor/256x256/apps/$id.png" "$icon256"
assert_same_file "$stage_tarball/usr/share/icons/hicolor/48x48/apps/$id.png" "$icon48"
desktop_tarball="$stage_tarball/usr/share/applications/$id.desktop"
assert_desktop_line "$desktop_tarball" "Exec=/usr/bin/kaku-board"
assert_desktop_line "$desktop_tarball" "Icon=$id"
assert_desktop_line "$desktop_tarball" "StartupWMClass=$id"
if grep -Fq "$stage_tarball" "$desktop_tarball"; then
    fail "DESTDIR leaked into $desktop_tarball"
fi
if [ -s "$cache_stage_tarball" ]; then
    fail "cache hooks ran during tarball staging install: $(cat "$cache_stage_tarball")"
fi

echo "PASS: staging, user-local, and tarball install checks succeeded"

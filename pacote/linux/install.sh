#!/bin/sh
# DST Server Turbo, for 64-bit Linux dedicated servers.
#   sh install.sh                      finds the server and installs
#   sh install.sh /path/to/server      the folder that has bin64 and data
#   sh install.sh --uninstall
# Where it is already installed, the first form asks whether to update or to uninstall.
# Everything goes to one folder of yours. The game's folder is not touched and root is not needed.
# Run it again after a game update: it downloads the latest accelerated engine from its author's page.
# To pick another version: ENGINE_FROM=https://github.com/f1sherb0y/StarveJIT/releases/download/v1.3.0 sh install.sh
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
to=${TURBO_HOME:-${XDG_DATA_HOME:-${HOME:?}/.local/share}/dst-server-turbo}
exe=bin64/dontstarve_dedicated_server_nullrenderer_x64
from=${ENGINE_FROM:-https://github.com/f1sherb0y/StarveJIT/releases/latest/download}
fail() { echo "ERROR: $*" >&2; exit 1; }

# Only when there is someone to answer: from a script, or with the folder given, it updates.
if [ $# = 0 ] && [ -f "$to/turbo" ] && [ -t 0 ]; then
  printf 'The optimizations are already installed in %s\n\n  1  Update\n  2  Uninstall\n  3  Cancel\n\n' "$to"
  while :; do
    printf '1, 2 or 3 (Enter = 1): '
    read -r i || exit 1
    case $i in '' | 1) break ;; 2) set -- --uninstall; break ;; 3) exit 1 ;; esac
  done
fi

if [ "${1:-}" = --uninstall ]; then
  [ -f "${to:?}/turbo" ] || fail "nothing installed in $to"
  # Only what this package puts there, file by file: anything else of yours in the folder stays.
  rm -f -- "${to:?}/engine/"*/libstarvejit*.so "${to:?}/engine/"*/LICENSE "${to:?}/lib/nativo.so" "${to:?}/log/"*.jsonl* "${to:?}/log/"*.travas*
  for f in turbo turbo.conf start.sh server.path LICENSE README.md VERSION; do rm -f -- "${to:?}/$f"; done
  rmdir -- "${to:?}/engine/"*/ "${to:?}/engine" "${to:?}/lib" "${to:?}/log" "${to:?}" 2>/dev/null
  echo "Removed. Start the server with your old command, without \"turbo\" in front."
  exit 0
fi

[ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ] || fail "this package is for 64-bit Linux (x86_64)"
glibc=$(getconf GNU_LIBC_VERSION 2>/dev/null | sed 's/^glibc 2\.//')
case $glibc in '' | *[!0-9]*) fail "this system does not use glibc (Alpine, for example). Use Debian, Ubuntu, Fedora or similar" ;; esac
[ "$glibc" -ge 29 ] || fail "this system is too old: glibc 2.$glibc, and it takes 2.29 or newer (Debian 11, Ubuntu 20.04...)"
for f in turbo turbo.conf start.sh lib/nativo.so LICENSE; do [ -f "$here/$f" ] || fail "$f is missing: extract the whole package first"; done

server=${1:-}
if [ -z "$server" ]; then
  echo "Looking for the server in $HOME ..."
  found=$(find -L "$HOME" -maxdepth 8 -path "*/$exe" -type f -print 2>/dev/null | sed "s|/$exe\$||" | sort -u)
  n=$(printf '%s\n' "$found" | grep -c .)
  [ "$n" -ge 1 ] || fail "server not found. Say where it is: sh install.sh /path/to/server"
  if [ "$n" -gt 1 ]; then
    printf '%s\n' "$found" | nl -w3 -s') '
    [ -t 0 ] || fail "there is more than one. Say which: sh install.sh /path/to/server"
    printf 'Which one? Number: '
    read -r i
    case $i in '' | *[!0-9]*) fail "that is not a number" ;; esac
    found=$(printf '%s\n' "$found" | sed -n "${i}p")
    [ -n "$found" ] || fail "there is no such number"
  fi
  server=$found
fi
[ -d "$server" ] || fail "folder not found: $server"
server=$(CDPATH= cd -- "$server" && pwd) || exit 1
[ -f "$server/$exe" ] || fail "$server does not have $exe"

mkdir -p -- "$to/lib" "$to/engine" || fail "could not write to $to"
# Copy and then rename: a running server keeps the file it already opened.
put() { cp -- "${3:-$here/$1}" "$to/$1.new" && chmod "$2" "$to/$1.new" && mv -f -- "$to/$1.new" "$to/$1" || fail "could not write $to/$1"; }
put lib/nativo.so 644
for f in turbo start.sh; do put $f 755; done
for f in LICENSE README.md VERSION; do [ -f "$here/$f" ] && put $f 644; done
[ -f "$to/turbo.conf" ] || put turbo.conf 644
printf '%s\n' "$server" > "$to/server.path"

# The accelerated engine is the official StarveJIT. Only its two libraries: the program that sends crash reports stays out.
download() { if command -v curl >/dev/null 2>&1; then curl -fsSL --retry 2 -o "$2" "$from/$1"; else wget -q -O "$2" "$from/$1"; fi; }
engine() {
  download SHA256SUMS.txt "$tmp/sums" || return 1
  sum=$(grep -E '^[0-9a-f]{64} [ *]StarveJIT-v[0-9.]+-linux-x64-dst-server[.]tar[.]gz$' "$tmp/sums" | head -1)
  file=${sum#* [ *]}
  v=$(printf '%s' "$file" | sed 's/^StarveJIT-v//; s/-linux.*//')
  [ -n "$v" ] && download "$file" "$tmp/$file" || return 1
  (cd "$tmp" && printf '%s\n' "$sum" | sha256sum -c --status) || { echo "the downloaded file is damaged" >&2; return 1; }
  tar -xzf "$tmp/$file" -C "$tmp" --strip-components=1 --wildcards '*/libstarvejit.so' '*/libstarvejit_dst.so' '*/LICENSE' || return 1
  mkdir -p -- "$to/engine/$v" || return 1
  for f in libstarvejit.so libstarvejit_dst.so LICENSE; do put "engine/$v/$f" 644 "$tmp/$f"; done
  # The other versions leave: the launcher uses the only one in the folder.
  for d in "$to"/engine/*/; do
    o=$(basename -- "$d")
    [ "$o" = "$v" ] || { rm -f -- "${to:?}/engine/${o:?}/"libstarvejit*.so "${to:?}/engine/${o:?}/LICENSE"; rmdir -- "${to:?}/engine/${o:?}" 2>/dev/null; }
  done
}
tmp=$(mktemp -d "$to/download.XXXXXX") || fail "could not write to $to"
trap 'rm -r -- "${tmp:?}"' EXIT
echo "Downloading the accelerated engine ..."
engine || echo "WARNING: the accelerated engine could not be downloaded. Everything else is installed. Run this again later." >&2

echo
echo "Installed in $to"
for d in "$to"/engine/*/; do [ -d "$d" ] && echo "Engine:      StarveJIT $(basename -- "$d")"; done
echo "Server:      $server ($(cat "$server/version.txt" 2>/dev/null || echo 'unknown version'))"
echo
echo "To start a world (surface and caves together):"
for c in "${DST_WORLDS:-$HOME/.klei/DoNotStarveTogether}"/*/cluster.ini; do [ -f "$c" ] && echo "  $to/start.sh $(basename -- "$(dirname -- "$c")")"; done
echo
echo "If you already have a start script, put this in front of the server's command:"
echo "  $to/turbo"
echo
echo "In the game, the panel's Server page shows what is on. To update or uninstall, run this again."

#!/bin/sh
# DST Server Turbo, for 64-bit Linux dedicated servers.
#   sh install.sh                      finds the server and installs
#   sh install.sh /path/to/server      the folder that has bin64 and data
#   sh install.sh --uninstall
# Everything goes to one folder of yours. The game's folder is not touched and root is not needed.
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
to=${TURBO_HOME:-${XDG_DATA_HOME:-${HOME:?}/.local/share}/dst-server-turbo}
exe=bin64/dontstarve_dedicated_server_nullrenderer_x64
fail() { echo "ERROR: $*" >&2; exit 1; }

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
put() { cp -- "$here/$1" "$to/$1.new" && chmod "$2" "$to/$1.new" && mv -f -- "$to/$1.new" "$to/$1" || fail "could not write $to/$1"; }
put lib/nativo.so 644
for f in turbo start.sh; do put $f 755; done
for f in LICENSE README.md VERSION; do [ -f "$here/$f" ] && put $f 644; done
[ -f "$to/turbo.conf" ] || put turbo.conf 644
for d in "$here"/engine/*/; do
  [ -d "$d" ] || continue
  v=$(basename -- "$d")
  mkdir -p -- "$to/engine/$v"
  for f in "$d"*; do put "engine/$v/$(basename -- "$f")" 644; done
done
# Older engines of ours leave: the launcher uses the last one in the folder.
for d in "$to"/engine/*/; do
  v=$(basename -- "$d")
  [ -d "$here/engine/$v" ] || { rm -f -- "${to:?}/engine/${v:?}/"libstarvejit*.so "${to:?}/engine/${v:?}/LICENSE"; rmdir -- "${to:?}/engine/${v:?}" 2>/dev/null; }
done
printf '%s\n' "$server" > "$to/server.path"

echo
echo "Installed in $to"
echo "Server:      $server ($(cat "$server/version.txt" 2>/dev/null || echo 'unknown version'))"
echo
echo "To start a world (surface and caves together):"
for c in "${DST_WORLDS:-$HOME/.klei/DoNotStarveTogether}"/*/cluster.ini; do [ -f "$c" ] && echo "  $to/start.sh $(basename -- "$(dirname -- "$c")")"; done
echo
echo "If you already have a start script, put this in front of the server's command:"
echo "  $to/turbo"
echo
echo "In the game, the panel's Server page shows what is on. To remove: sh install.sh --uninstall"

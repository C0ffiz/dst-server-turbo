#!/bin/sh
# Starts every shard (surface, caves...) of one world with the optimizations. Ctrl+C saves and closes them all.
#   start.sh             lists your worlds
#   start.sh Cluster_1   starts that one
here=$(CDPATH= cd -- "$(dirname -- "$(readlink -f -- "$0")")" && pwd) || exit 1
[ -f "$here/server.path" ] && read -r SERVER < "$here/server.path"
worlds=${DST_WORLDS:-$HOME/.klei/DoNotStarveTogether}
if [ $# -ne 1 ]; then
  echo "Worlds in $worlds:"
  for c in "$worlds"/*/cluster.ini; do [ -f "$c" ] && echo "  $(basename -- "$(dirname -- "$c")")"; done
  echo "Start one with: $0 NAME"
  exit 1
fi
[ -f "$worlds/$1/cluster.ini" ] || { echo "There is no world called $1 in $worlds"; exit 1; }
[ -f "$SERVER/bin64/dontstarve_dedicated_server_nullrenderer_x64" ] || { echo "Server not found. Run install.sh again."; exit 1; }
cd -- "$SERVER/bin64" || exit 1
# In a group of their own, or Ctrl+C would reach the shards twice: from the terminal and from here.
own=$(command -v setsid)
pids=
stop() { trap '' INT TERM; [ -n "$pids" ] && kill -INT $pids 2>/dev/null; }
trap stop INT TERM
for s in "$worlds/$1"/*/server.ini; do
  [ -f "$s" ] || continue
  $own "$here/turbo" ./dontstarve_dedicated_server_nullrenderer_x64 -cluster "$1" -shard "$(basename -- "$(dirname -- "$s")")" < /dev/null &
  pids="$pids $!"
done
[ -n "$pids" ] || { echo "The world $1 has no server.ini in any folder."; exit 1; }
for p in $pids; do
  while kill -0 "$p" 2>/dev/null; do wait "$p"; done
done

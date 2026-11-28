#!/bin/sh
set -eu
umask 077

game_dir=$SUBNAUTICA_INSTALLATION_PATH
if [ ! -r "$game_dir/Subnautica.exe" ] || \
   [ ! -r "$game_dir/Subnautica_Data/Managed/Assembly-CSharp.dll" ] || \
   [ ! -r "$game_dir/Subnautica_Data/resources.assets" ]; then
    printf 'Mount a complete Subnautica installation at %s.\n' "$game_dir" >&2
    exit 1
fi

case "$NITROX_SAVE" in
    ''|.|..|*/*) printf 'NITROX_SAVE must be a single directory name.\n' >&2; exit 1 ;;
esac

save_dir=/var/lib/nitrox/saves/$NITROX_SAVE
mkdir -p "$save_dir"
config=$save_dir/server.cfg
if [ ! -e "$config" ]; then
    defaults=$(mktemp "$save_dir/.server.cfg.XXXXXX")
    printf '%s\n' 'AutoPortForward=False' 'LANDiscoveryEnabled=False' 'LocalhostIsAdmin=False' > "$defaults"
    mv -n "$defaults" "$config"
    rm -f "$defaults"
fi

# Keep stdin open so Nitrox's console reader blocks between commands.
console_dir=$(mktemp -d)
mkfifo "$console_dir/input"
exec 3<> "$console_dir/input"
rm "$console_dir/input"
rmdir "$console_dir"

/opt/nitrox/Nitrox.Server.Subnautica --data-path /var/lib/nitrox --save "$NITROX_SAVE" <&3 3>&- &
server_pid=$!

# The console stop command saves the world before shutting down.
shutdown() {
    trap '' TERM INT
    printf 'stop\n' >&3
    wait "$server_pid"
    exit 0
}
trap shutdown TERM INT
wait "$server_pid"

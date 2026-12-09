#!/bin/sh
set -eu

GH=imathanasia
URL=https://github.com/imathanasia
DESC="OpenWrt SNAPSHOT r0-25058cf · $GH · $URL"
MODEL="ASUS RT-AC68U V3 · Mod by $GH"

for f in /etc/openwrt_release /etc/os-release /usr/lib/os-release; do
	[ -f "$f" ] || continue
	sed -i "s#^DISTRIB_DESCRIPTION=.*#DISTRIB_DESCRIPTION='$DESC'#" "$f"
	sed -i "s#^PRETTY_NAME=.*#PRETTY_NAME=\"$DESC\"#" "$f"
	sed -i "s#^OPENWRT_RELEASE=.*#OPENWRT_RELEASE=\"$DESC\"#" "$f"
done

if [ -f /etc/board.json ]; then
	sed -i "s#\"name\"[[:space:]]*:[[:space:]]*\"ASUS RT-AC68U V3\"#\"name\": \"$MODEL\"#" /etc/board.json
fi

mkdir -p /tmp/sysinfo
printf '%s\n' "$MODEL" > /tmp/sysinfo/model
exit 0

#!/bin/sh
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TREE=${TREE:-$HERE/../openwrt-acphy}
COMMIT=25058cf725f1994e5d5b4f012d321ecec5ef413d

if [ ! -d "$TREE/.git" ]; then
	git clone --depth 1 --branch b43-ac-phy https://github.com/flatstik/AC66U_B1.git "$TREE"
fi

cd "$TREE"
git rev-parse --verify "$COMMIT" >/dev/null 2>&1 || {
	echo "pinned commit $COMMIT is missing from $TREE" >&2
	exit 1
}
git checkout -q "$COMMIT"

./scripts/feeds update -a
./scripts/feeds install -a

if ! grep -q 'no-same-owner' include/unpack.mk 2>/dev/null; then
	patch -p1 --forward < "$HERE/patches/0001-unpack-no-same-owner.patch"
fi

if [ -d feeds/luci/.git ]; then
	cd feeds/luci
	if ! git apply --reverse --check "$HERE/patches/luci-footer-badge.patch" 2>/dev/null; then
		git apply --check "$HERE/patches/luci-footer-badge.patch"
		git apply "$HERE/patches/luci-footer-badge.patch"
	fi
	cd "$TREE"
fi

rm -rf files
cp -a "$HERE/files" files

CFG=${CFG:-$HERE/config/config.homelab-v3}
cp "$CFG" .config
FORCE_UNSAFE_CONFIGURE=1 make defconfig

FW=broadcom-wl-6.30.163.46.tar.bz2
mkdir -p dl
if [ ! -s "dl/$FW" ]; then
	for d in "$HERE/../openwrt/dl" "$HERE/../openwrt-acphy/dl"; do
		[ -s "$d/$FW" ] && { cp "$d/$FW" dl/; break; }
	done
fi
if [ ! -s "dl/$FW" ]; then
	echo "Missing dl/$FW (sha256 a07c3b6b277833c7dbe61daa511f908cd66c5e2763eb7a0859abc36cd9335c2d)." >&2
	exit 1
fi

for rootfs in build_dir/target-*/root-bcm53xx; do
	[ -d "$rootfs" ] || continue
	rm -f "$rootfs"/etc/config/nextdns "$rootfs"/etc/config/smartdns \
		"$rootfs"/etc/config/cloudflared "$rootfs"/etc/config/https-dns-proxy
	rm -f "$rootfs"/etc/rc.d/*nextdns* "$rootfs"/etc/rc.d/*smartdns* \
		"$rootfs"/etc/rc.d/*cloudflared* "$rootfs"/etc/rc.d/*https-dns-proxy*
done

FORCE_UNSAFE_CONFIGURE=1 make -j"$(nproc)"

ART=bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac68u-v3-squashfs.trx
[ -s "$ART" ] || { echo "missing artifact: $ART" >&2; exit 1; }
tail -c 512 "$ART" | grep -aq 'RT-AC68U' || { echo "artifact lacks RT-AC68U model string" >&2; exit 1; }
sha256sum "$ART"

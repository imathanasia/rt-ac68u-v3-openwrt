#!/bin/sh
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TREE=${TREE:-$HERE/../openwrt-acphy}
COMMIT=25058cf725f1994e5d5b4f012d321ecec5ef413d

if [ ! -d "$TREE/.git" ]; then
	git clone --depth 1 --branch b43-ac-phy https://github.com/flatstik/AC66U_B1.git "$TREE"
fi

cd "$TREE"
if ! git rev-parse --verify "$COMMIT" >/dev/null 2>&1; then
	git fetch --unshallow 2>/dev/null || git fetch --all 2>/dev/null || true
fi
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
case "$CFG" in
	/*) ;;
	*) CFG="$HERE/$CFG" ;;
esac
cp "$CFG" .config
sed -i \
  -e 's/^# CONFIG_TARGET_bcm53xx_generic_DEVICE_asus_rt-ac68u is not set$/CONFIG_TARGET_bcm53xx_generic_DEVICE_asus_rt-ac68u=y/' \
  -e 's/^CONFIG_TARGET_bcm53xx_generic_DEVICE_asus_rt-ac68u-v3=y$/# CONFIG_TARGET_bcm53xx_generic_DEVICE_asus_rt-ac68u-v3 is not set/' \
  -e 's/^CONFIG_TARGET_PROFILE="DEVICE_asus_rt-ac68u-v3"$/CONFIG_TARGET_PROFILE="DEVICE_asus_rt-ac68u"/' \
  .config
FORCE_UNSAFE_CONFIGURE=1 make defconfig

FW=broadcom-wl-6.30.163.46.tar.bz2
FW_SHA256=a07c3b6b277833c7dbe61daa511f908cd66c5e2763eb7a0859abc36cd9335c2d
mkdir -p dl
if [ ! -s "dl/$FW" ]; then
	for d in "$HERE/../openwrt/dl" "$HERE/../openwrt-acphy/dl"; do
		[ -s "$d/$FW" ] && { cp "$d/$FW" dl/; break; }
	done
fi
if [ ! -s "dl/$FW" ]; then
	echo "Missing dl/$FW (sha256 $FW_SHA256)." >&2
	exit 1
fi
echo "$FW_SHA256  dl/$FW" | sha256sum -c - || { echo "corrupt dl/$FW" >&2; exit 1; }

FORCE_UNSAFE_CONFIGURE=1 make -j"$(nproc)"

ART=bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx
[ -s "$ART" ] || { echo "missing artifact: $ART" >&2; exit 1; }
tail -c 512 "$ART" | grep -aq 'RT-AC68U' || { echo "artifact lacks RT-AC68U model string" >&2; exit 1; }
sha256sum "$ART"

IMG="$ART" M="$(dirname "$ART")/openwrt-bcm53xx-generic-asus_rt-ac68u.manifest" sh "$HERE/scripts/validate.sh"

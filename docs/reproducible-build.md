# Reproducible Build — ASUS RT-AC68U V3

The image is rebuilt from a pinned source commit, a checked-in `.config`, and the `files/` tree in
this repository. `scripts/build.sh` performs the whole sequence for the checked-in `-v3` profile,
which is **not** the profile used for the staged v1.6 image. The verified v1.6 image was built
incrementally for the upstream `asus_rt-ac68u` device because the live board reports
`asus,rt-ac68u`; that exact recipe is in [`build.md`](build.md). On a fresh clone the `-v3` path
also needs the two V3 device/DTS patches, which `build.sh` does not apply.

## Build environment

- Host OS: Debian 12 or Ubuntu 22.04+, x86_64
- Disk: ~40 GB free; RAM 4+ GB; 4+ cores (12 for a fast parallel build)
- The Broadcom wl firmware tarball must be supplied locally; no download is attempted.

## Build dependencies

```sh
sudo apt install build-essential flex bison g++ gawk gettext rsync swig unzip \
  zlib1g-dev libncurses-dev libssl-dev python3-setuptools file wget libelf-dev
```

## Build

From this repository:

```sh
./scripts/build.sh
```

Equivalent manual steps, with `REPO` pointing at the checkout of this repository and `TREE` at the
OpenWrt source tree:

```sh
git clone --depth 1 --branch b43-ac-phy https://github.com/flatstik/AC66U_B1.git "$TREE"
cd "$TREE"
git checkout 25058cf725f1994e5d5b4f012d321ecec5ef413d

./scripts/feeds update -a
./scripts/feeds install -a

patch -p1 --forward < "$REPO/patches/0001-unpack-no-same-owner.patch"
cd feeds/luci
git apply --check "$REPO/patches/luci-footer-badge.patch" && \
  git apply "$REPO/patches/luci-footer-badge.patch"
cd "$TREE"

rm -rf files && cp -a "$REPO/files" files
cp "$REPO/config/config.homelab-v3" .config
FORCE_UNSAFE_CONFIGURE=1 make defconfig

mkdir -p dl
cp broadcom-wl-6.30.163.46.tar.bz2 dl/
FORCE_UNSAFE_CONFIGURE=1 make -j"$(nproc)"
```

The checked-in script produces the `-v3` image, not v1.6. The verified v1.6 artifact is
`serve/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx` with SHA-256
`7fddaf14a68601c343283e4bb29c6bf9c5d6decbb68913323d90dbdd9e138122`.

For the plain AC-PHY config, set `CFG=config/config.acphy`.

## Output

```
bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac68u-v3-squashfs.trx
```

The v1.6 incremental build instead emits
`bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx`.
`scripts/build.sh` checks that the artifact exists, that its last 512 bytes contain `RT-AC68U`,
and prints `sha256sum`. Validate the image further with:

```sh
sh "$REPO/scripts/validate.sh"
```

That checks the image size and digest, TRX header and product ID, required packages, firmware files
and AC-PHY symbols.

## Configuration notes

### config.homelab-v3 (default)

- Target: `asus_rt-ac68u-v3`; driver: `kmod-b43-next`, kernel 6.18.
- The live board reports `asus,rt-ac68u`, so v1.6 was built for that upstream device; the
  checked-in config still selects `-v3`.
- Firmware: b43 AC-PHY, core rev 42, PHY type AC.
- Packages: AdGuard Home + LuCI app, Tailscale, WireGuard, SQM, ksmbd, aria2, stats and more.
- `smartdns`, `luci-app-https-dns-proxy` and `https-dns-proxy` are disabled; AdGuard Home is the
  only DNS filter.
- Exact package count and image size are recorded in the release notes for each build.

### config.acphy

- Same target and driver, without the homelab package set; used to isolate driver issues.
- Inert symbols from the old `kmod-b43` path are removed by `make defconfig`.

## IRQ name change

With `kmod-b43-next`, interrupt names change from `b43` to `b43_next`. Rules matching ` b43$` must
be updated to ` b43_next$`.

## Flashing

See [`install.md`](install.md) and [`recovery.md`](recovery.md). Install from stock/DD-WRT through
CFE recovery. Once OpenWrt is running, update in place with
`sysupgrade -n /tmp/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx` (verified with v1.6);
CFE recovery is the fallback.

## Reproducibility limits

- Source, commit, config and overlay files are pinned in this repository.
- Binary bit-for-bit reproducibility is not guaranteed: build timestamps and paths differ.
- The functional result — package set and baked first-boot configuration — is deterministic.

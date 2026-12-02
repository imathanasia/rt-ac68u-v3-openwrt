# Build

## Source

- Repo: `https://github.com/flatstik/AC66U_B1` branch `b43-ac-phy`
- Pinned commit: `25058cf725f1994e5d5b4f012d321ecec5ef413d` (2026-11-10) — OpenWrt main snapshot carrying the b43 AC-PHY work.
- Upstream packaging (not yet merged in 25.12):
  - `kmod-b43-next`: openwrt/openwrt#26717 (replaces #26349/#25922, depends on #26255 for apk `CONFLICTS`).
  - Device wiring: openwrt/openwrt#26719 (RT-AC68U / RT-AC66U B1), stacked on #26717.
- Kernel 6.18 (build logs show 6.18.60); verify `CONFIG_LINUX_6_18` before building.
- `kmod-b43-next` conflicts with `kmod-b43`; do not select both.

## One-command build

```sh
./scripts/build.sh                            # config/config.homelab-v3
CFG=config/config.acphy ./scripts/build.sh    # plain AC-PHY config
TREE=/path/to/openwrt-acphy ./scripts/build.sh
```

The script:

1. clones the pinned tree if `$TREE/.git` is missing and checks out the pinned commit;
2. runs `./scripts/feeds update -a` and `install -a`;
3. applies `patches/0001-unpack-no-same-owner.patch` to `include/unpack.mk` only when absent;
4. applies `patches/luci-footer-badge.patch` to the LuCI feed with `git apply --check` first;
5. replaces the tree's `files/` with a fresh copy of this repo's `files/`;
6. copies the selected config, runs `make defconfig`, then builds with `make -j$(nproc)`;
7. asserts the TRX exists and carries `RT-AC68U` in its last 512 bytes, then prints its SHA-256.

Before the build it also removes stale `nextdns`, `smartdns`, `cloudflared` and `https-dns-proxy`
config files and rc.d links from any existing rootfs. The source configs no longer select those
packages; AdGuard Home is the only DNS filter in the image.

## Host quirk: tar ownership

When building as root, the unpack patch is required: without `--no-same-owner`, packages with
foreign-owned tarball entries fail with `Cannot change ownership ... Invalid argument`.

## Firmware input

The build needs `broadcom-wl-6.30.163.46.tar.bz2` in `dl/` (Broadcom wl 6.30.163.46 via
b43-fwcutter). SHA-256:
`a07c3b6b277833c7dbe61daa511f908cd66c5e2763eb7a0859abc36cd9335c2d`.
The script looks for a local copy in sibling build trees; it never downloads it.

## Two configs

- **`config/config.homelab-v3` (default)** — `asus_rt-ac68u-v3`, `kmod-b43-next`, AC-PHY firmware
  squash (core rev 42, PHY type AC), AdGuard Home, LuCI, Tailscale, SQM, ksmbd and the rest of the
  homelab package set.
- **`config/config.acphy`** — `asus_rt-ac68u-v3` with `kmod-b43-next` but without the homelab
  packages; useful for isolating driver problems. Old `kmod-b43` symbols in it are inert and are
  dropped by `make defconfig`.

Config essentials:

- `CONFIG_TARGET_bcm53xx_generic_DEVICE_asus_rt-ac68u-v3=y`
- `CONFIG_PACKAGE_kmod-b43-next=y`
- `CONFIG_B43_NEXT_FW_SQUASH_COREREVS="42"`, `CONFIG_B43_NEXT_FW_SQUASH_PHYTYPES="AC"`
- `CONFIG_PACKAGE_adguardhome=y`, `CONFIG_PACKAGE_luci-app-adguardhome=y`
- `CONFIG_PACKAGE_wpad-basic-mbedtls=y`

## Output

`bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac68u-v3-squashfs.trx`

## Notes

- The image is deliberately from an unmerged PR; upstream `openwrt-25.12` 6.12 cannot take these
  patches cleanly (fuzz miscompiles b43).
- No kernel or bootloader modification is performed by the image; ASUS recovery can restore stock
  firmware.
- IRQ names change from `b43` to `b43_next` with kmod-b43-next; rules matching ` b43$` must be
  updated to ` b43_next$`.

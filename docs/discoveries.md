# What was repaired and discovered

## Flashing

- The V3 boots DD-WRT's `asus_rt-ac68u` image (same BCM47094 + 2× BCM4360 as the B1).
- DD-WRT cannot flash a large OpenWrt image: its `linux` mtd partition is 30 MB. Its upgrade page
  can answer "success" and reboot into the *old* firmware. The CFE recovery page
  (`http://192.168.1.1/`, POST to `/f2.htm`) writes the whole TRX at `0x1e0000` and works; it
  reports `Receive file size=` 48 bytes above the real size.
- The AC-PHY image is an ASUS `HDR0` TRX; CFE accepts it directly.

## Build traps

- **Initramfs**: with the homelab packages the initramfs TRX exceeds its 32 MiB cap
  (`trx -m 33554432`). Only the squashfs image is built
  (`# CONFIG_TARGET_ROOTFS_INITRAMFS is not set`).
- Package resolution is clean: `make defconfig` selects the added packages on the pinned
  `b43-ac-phy` tree (feeds: base, packages, luci, routing, telephony).
- Unpacking as root needs `--no-same-owner`; `patches/0001-unpack-no-same-owner.patch` handles it.
- The LuCI footer patch targets the `feeds/luci` checkout, not the main tree.

## First boot

- LuCI answered 403 (`x-luci-login-required: yes`) with an empty root password. The image now
  ships a baked SHA-512 hash for `root / ac68u-admin`, so LuCI is reachable immediately.
- Radios were originally opt-in: `router-wifi` was disabled and `95-wifi-off.sh` forced
  `disabled=1` on every `wifi-device`. The current image replaces that with `95-wifi-on.sh`,
  which enables both radios, sets PL/ch1 HT20 and ch36 VHT80, and enables `router-wifi`.
- Tailscale still stays off until it has a node key; AdGuard Home is now on by default with its
  config in `/etc/adguardhome/adguardhome.yaml` (DNS `127.0.0.1:5353`, web `:3000`).
- The image build auto-enables every init script, so `97-adguard.sh` explicitly disables the old
  `adguard-hl` helper and enables the packaged `adguardhome` service.
- DNS defaults: dnsmasq on `:53` forwards to AdGuard and `9.9.9.9` with `noresolv=1`; the old
  `smartdns` and `https-dns-proxy` packages are no longer selected.

## Hardware facts confirmed

- femctrl 6 on both radios; table 0x0a and `phyreg 0x040a = 0x0532` read-back captured with
  the wl-mmio-trap and posted to aleferri/b43-ac-wip#50 (see `femctrl6-readback.md`).
- IRQs for Ethernet and both radios need pinning; without it the 2.4 GHz receive ring can overflow
  when 5 GHz is busy. `/etc/init.d/router-irq` and irqbalance handle this.

## Management path

Reach the router directly on its LAN address `192.168.1.1`; no port forwarding or additional
host is required. The built-in page is at `/router.html` (or *Services → ★ Router project*).

## First-boot Wi-Fi failure in v1.5 (2026-12-03)

The flashed v1.5 image (`e601df4aab99f781f1d1e576a7f22b1d694de9769c11f44b777e06dca6c1ad14`)
probed both BCM4360s, loaded firmware 784.2 and ran `S15b43-next` correctly, but no AP came
up. Three independent faults combined:

1. `/tmp/sysinfo/board_name` is `asus,rt-ac68u`, not `asus,rt-ac68u-v3`. The
   `router-wifi` service gated on the `-v3` name and returned without logging, so the
   S95 bring-up never ran. The same gate in `94-legacy-aliases.sh` skipped the legacy names.
2. `98-ap-mode.sh` used `set -eu` and `uci -q delete` of options that may be absent;
   `-q` suppresses the message but not the non-zero status, so the script aborted before
   committing and before writing `/etc/router-wifi.conf`. It was still present in
   `/etc/uci-defaults/` on the live unit, and the config file was missing.
3. The image had no `/rom/etc/config/wireless`. `95-wifi-on.sh` waited up to 120 s for
   `wifi-device` sections that `10-wifi-detect` generates only after a phy appears, timed
   out, and called `wifi up` on an empty config. uci-defaults run once, so there was no retry.

Running `/rom/etc/uci-defaults/95-wifi-on.sh` manually after boot produced two APs
(`AC68U-V3-2G` ch1 HT20, `AC68U-V3-5G` ch36 VHT80), confirming the driver and firmware
were fine. The image fix bakes the verified working `/etc/config/wireless`, removes the
board-name and `set -e` faults, and keeps `95-wifi-on.sh` as a harmless guard. On the next
boot, success is `iw dev` showing both APs within a minute, with no manual script run.

TRX/squashfs note for future checks: the flashed TRX is byte-identical to
`bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx`; its
`HDR0` header stores the total length at offset 4, and the squashfs `hsqs` superblock is
at file offset `0x441000`. The host `unsquashfs 4.5.1` and the build-tree `4.7.5` both
fail to list this image (`read_id_table` corruption), so `-cat`/`-ll` output is not
evidence that a file is absent from the image; check `/rom/` on the live unit instead.

### v1.6 rebuild verification (2026-12-03)

- Built in `<openwrt-build-tree>` without running `scripts/build.sh`: that script
  checks out the pinned commit and asserts a `-v3` artifact, which this tree does not produce
  because the two V3 device/DTS patches are not applied and the out-of-tree `b43-next`
  package is untracked. The working recipe copies the fixed `files/` overlay over the tree,
  copies `config/config.homelab-v3` to `.config`, switches the device/profile symbols from
  `asus_rt-ac68u-v3` to `asus_rt-ac68u`, runs `make defconfig`, then `make -j$(nproc)`.
- Artifact: `serve/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx`, 52,953,088 bytes,
  SHA-256 `7fddaf14a68601c343283e4bb29c6bf9c5d6decbb68913323d90dbdd9e138122` (2026-12-09 rebuild;
  the 2026-12-03 image was 52,822,016 bytes, `5de3e1d4…`).
  `otrx check` reports valid TRX version 1, the last 512 bytes carry `RT-AC68U`, and the
  `hsqs` superblock is again at `0x441000`.
- Built rootfs checked directly: `etc/config/wireless` present (2 devices, 2 APs, both
  enabled, SSIDs `AC68U-V3-2G`/`AC68U-V3-5G`), `etc/init.d/router-wifi` accepts
  `asus,rt-ac68u`, `94-legacy-aliases.sh` accepts both board spellings, `98-ap-mode.sh`
  uses `set -u` and guards every `uci -q delete`, and `95-wifi-on.sh` remains as a guard.
- Flashed on the live unit with `sysupgrade -n /tmp/v16.trx` and verified on the clean boot:
  `iw dev` showed `phy0-ap0` (`AC68U-V3-2G`, ch 1 HT20) and `phy1-ap0` (`AC68U-V3-5G`,
  ch 36 VHT80) both `AP-ENABLED` within about 25 seconds. `/etc/router-wifi.conf` was present,
  every uci-default had been consumed, `logread` had no `unsupported board: router-wifi` line,
  LAN was `192.168.1.1`, and `b43_next` was loaded.

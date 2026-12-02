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

# Limitations

- **Frozen snapshot, no auto-updates**: the image is an OpenWrt main `SNAPSHOT` (`r0-25058cf`) with an
  unmerged b43 AC-PHY driver. It does not receive automatic updates. Fixes require a rebuild and reflash.
- **Validated hardware only**: this image was validated on the ASUS RT-AC68U **V3** (BCM47094,
  2× BCM4360 AC-PHY). Do not flash RT-AC68U V1/V2, RT-AC66U, RT-AC66U B1, or RT-AC3200.
- **V3 DTS is not applied**: the shipped image uses the upstream `asus,rt-ac68u` device/DTS. Boot and
  both APs are verified, but USB3, switch port mapping, LEDs and buttons are not verified against this
  image; check them on the unit before relying on them.
- **Router mode by default**: LAN `192.168.1.1/24`, DHCP on, WAN DHCP client. To put it behind
  another router instead, set `network.wan.proto=dhcp`, give LAN a different subnet and turn
  `dhcp.lan.ignore` on; commit and restart `network`.
- **Updates use `sysupgrade`**: copy the `.trx` to `/tmp/` and run
  `sysupgrade -n /tmp/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx` (verified with v1.6;
  no Reset hold). CFE recovery remains the fallback if the unit does not boot.
- **Single-slot update**: there is no A/B slot. Power loss while the kernel or UBI rootfs is being
  written leaves the unit unbootable until CFE recovery. CFE is in a protected partition.
- **No product-ID gate in `sysupgrade`**: the NAND-aware updater accepts any valid bcm53xx UBI/TRX.
  Flash only the supplied `RT-AC68U` image; a wrong image is CFE-recoverable.
- **Project page**: the staged v1.6 rebuild contains the corrected `/router.html`; the unit
  flashed with the 2026-12-03 image still serves the old page until it is re-flashed.
- **The built-in page is unauthenticated**: `/router.html` and `/cgi-bin/router` are readable by any
  LAN client. The page shows radio/client status, exposes diagnostics, can trigger a Wi-Fi reload,
  and can generate Wi-Fi QR codes from the router's live wireless config. The page text never
  prints credentials, but the QR image encodes the current PSK by design. Restrict the LAN or
  remove the page if that is not acceptable.
- **AC-PHY Wi-Fi** is open-source b43 work, not the vendor driver: 2.4 GHz is HT20 only,
  5 GHz VHT80 on ch36; 160 MHz and some upper bands are not characterised. `no HW NAT offload`.
- **Radios are on at boot**: if you need a silent room, run `wifi-radio off`; the setting does not
  survive a reflash, which restores the shipped defaults.
- **Tailscale daemon starts by default**: `tailscaled` runs but is not logged in, so it does not
  create a tunnel until a node key is supplied. The opt-in `tailscale-hl` helper is disabled.
- **Credentials**: root has an empty hash in the image and `90-rootpass.sh` sets `root / ac68u-admin`
  at first boot; AdGuard `admin / ac68u-admin` and Wi-Fi `ac68u-change-me-now` are baked into the
  image. Change all three before connecting WAN.
- **WPS does not clear NVRAM on OpenWrt**: clear NVRAM with the previous firmware's method before
  flashing. On the OpenWrt image, hold Reset for at least 5 seconds to factory-reset the overlay.

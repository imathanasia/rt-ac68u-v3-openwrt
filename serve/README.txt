# ASUS RT-AC68U V3 build artifact — v1.6 rebuild (2026-12-09)

Built from OpenWrt main SNAPSHOT `r0-25058cf` (b43-ac-phy tree @ 25058cf), target
bcm53xx/generic, device asus_rt-ac68u. Install from stock/DD-WRT via ASUS recovery
mode, or update an existing OpenWrt install with `sysupgrade -n` (no 30-30-30).

Validated only on the ASUS RT-AC68U V3. Do not flash V1/V2, RT-AC66U, RT-AC66U B1,
or RT-AC3200.

v1.6 fixes first-boot Wi-Fi: the board reports `asus,rt-ac68u`, not `-v3`; the
baked wireless config and tolerant uci-default mean both APs come up without
the manual `95-wifi-on.sh` run that v1.5 needed. TRX SHA-256:
`7fddaf14a68601c343283e4bb29c6bf9c5d6decbb68913323d90dbdd9e138122`.
The previous v1.5 image was `e601df4aab99f781f1d1e576a7f22b1d694de9769c11f44b777e06dca6c1ad14`.
See `docs/discoveries.md` for the full root cause. The original v1.6 was flashed with
`sysupgrade -n /tmp/v16.trx` and verified on a clean boot on 2026-12-03: both
APs came up in about 25 seconds with no manual intervention. This 2026-12-09
rebuild adds the corrected page, dynamic SVG QR, and review fixes (Wi-Fi settings
persist across reboots, first-boot setup runs once, stock Tailscale disabled); it is
not yet hardware-tested.

Default LAN: 192.168.1.1/24, DHCP on, WAN DHCP client, root/ac68u-admin.
Default Wi-Fi: ON — AC68U-V3-2G ch1 HT20, AC68U-V3-5G ch36 VHT80.
Firmware Version: OpenWrt SNAPSHOT r0-25058cf · imathanasia · https://github.com/imathanasia
Model: ASUS RT-AC68U V3 · Mod by imathanasia.
DNS: dnsmasq -> AdGuard Home 127.0.0.1#5353 -> public fallback.
Project page: crafted /router.html with live CGI status, Wi-Fi SSID list, and dynamic QR (from live wireless config).

Verify from this directory:
  sha256sum -c SHA256SUMS

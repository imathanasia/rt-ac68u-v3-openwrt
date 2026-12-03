# ASUS RT-AC68U V3 build artifact — v1.6 (2026-12-03)

Built from OpenWrt 25.12 (b43-ac-phy tree @ 25058cf), target bcm53xx/generic,
device asus_rt-ac68u. Flash via ASUS recovery mode (no 30-30-30).

v1.6 fixes first-boot Wi-Fi: the board reports `asus,rt-ac68u`, not `-v3`; the
baked wireless config and tolerant uci-default mean both APs come up without
the manual `95-wifi-on.sh` run that v1.5 needed. TRX SHA-256:
`5de3e1d478afc7e87be6b2e91d21b44e55c0b1839ff9ce8cbff5ad3cce27fe54`.
The previous v1.5 image was `e601df4aab99f781f1d1e576a7f22b1d694de9769c11f44b777e06dca6c1ad14`.
See `docs/discoveries.md` for the full root cause. NOT yet reflashed on hardware.

Default LAN: 192.168.1.1/24, DHCP on, WAN DHCP client, root/ac68u-admin.
Default Wi-Fi: ON — AC68U-V3-2G ch1 HT20, AC68U-V3-5G ch36 VHT80.
Firmware Version: OpenWrt 25.12 · imathanasia · https://github.com/imathanasia
Model: ASUS RT-AC68U V3 · Mod by imathanasia.
DNS: dnsmasq -> AdGuard Home 127.0.0.1#5353 -> public fallback.
Project page: crafted /router.html with live CGI status and Wi-Fi QR images.

Verify:
  sha256sum -c SHA256SUMS

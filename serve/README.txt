# ASUS RT-AC68U V3 build artifact

Built from OpenWrt 25.12 (b43-ac-phy tree @ 25058cf), target bcm53xx/generic,
device asus_rt-ac68u. Flash via ASUS recovery mode (no 30-30-30).

Default LAN: 192.168.1.1/24, DHCP on, WAN DHCP client, root/ac68u-admin.
Default Wi-Fi: ON — AC68U-V3-2G ch1 HT20, AC68U-V3-5G ch36 VHT80.
Firmware Version: OpenWrt 25.12 · imathanasia · https://github.com/imathanasia
Model: ASUS RT-AC68U V3 · Mod by imathanasia.
DNS: dnsmasq -> AdGuard Home 127.0.0.1#5353 -> public fallback.
Project page: crafted /router.html with live CGI status and Wi-Fi QR images.

Verify:
  sha256sum -c SHA256SUMS

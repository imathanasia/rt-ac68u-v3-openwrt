# Limitations

- **Router mode by default**: LAN `192.168.1.1/24`, DHCP on, WAN DHCP client. To put it behind
  another router instead, set `network.wan.proto=dhcp`, give LAN a different subnet and turn
  `dhcp.lan.ignore` on; commit and restart `network`.
- **No sysupgrade image** for bcm53xx/ASUS: updates are flashed from the CFE recovery page
  (power off, hold reset, power on, `http://192.168.1.1/`).
- **AC-PHY Wi-Fi** is open-source b43 work, not the vendor driver: 2.4 GHz is HT20 only,
  5 GHz VHT80 on ch36; 160 MHz and some upper bands are not characterised. `no HW NAT offload`.
- **Radios are on at boot**: if you need a silent room, run `wifi-radio off`; the setting does not
  survive a reflash, which restores the shipped defaults.
- **Tailscale is off until configured** with a node key; it does not expose the router by default.
- **Credentials are baked into the image**: `root / ac68u-admin`, AdGuard `admin / ac68u-admin`,
  Wi-Fi `ac68u-change-me-now`. Change all three after flashing.
- **The built-in page** reads status through `/cgi-bin/router` and shows radio and client state;
  it never prints AdGuard credentials.

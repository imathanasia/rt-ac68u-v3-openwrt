# What this box does

OpenWrt SNAPSHOT `r0-25058cf` homelab build for the ASUS RT-AC68U V3 (BCM47094, 2× BCM4360 AC-PHY). It boots as a
router at `192.168.1.1` with DHCP, DNS filtering and both APs already running.

- **Router and DHCP** — LAN `192.168.1.1/24`, leases `100–249` for 12 h, WAN DHCP client.
- **Ad blocking** — AdGuard Home on `127.0.0.1:5353` (web `:3000`) with a Quad9 DoH upstream,
  AdGuard filter on, per-device stats; dnsmasq on `:53` forwards to it with a fallback upstream.
- **Wi-Fi from the first boot** — `AC68U-V3-5G` ch 36 VHT80 and `AC68U-V3-2G` ch 1 HT20, WPA2,
  country PL. `wifi-radio off` stops both if you need them silent; `wifi-radio on` restores them.
- **Remote access** — Tailscale (off until a node key exists), WireGuard, OpenVPN, ocserv packages installed; no active remote endpoint/tunnel is configured in this image.
- **Traffic shaping** — SQM/cake on the uplink.
- **Storage** — ksmbd SMB3 share, aria2 on a hot-plugged disk, smartmontools.
- **Visibility** — nlbwmon per device, vnstat2 totals, collectd graphs, speedtest-go.
- **Peripherals** — ser2net, p910nd print server, usbip, WoL/UPnP.
- **Guard rails** — banip, watchcat, mwan3 failover, wifischedule.
- **In-router page** — *Services → ★ Router project* embeds `/router.html`: live temperature,
  load, RAM, uptime, clients, both radios, recovery notes, ping/diag tools and both SSIDs. The page is also available directly at `/router.html`.

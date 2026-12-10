<p align="center"><img src="images/logo-rt-ac68u.svg" alt="ASUS RT-AC68U V3 running OpenWrt" width="900"></p>

# ASUS RT-AC68U V3 — a 2012 router running a 2026 homelab stack

**Project and packaging: [imathanasia](https://github.com/imathanasia).**

<p>
<img src="images/badges/openwrt.svg" alt="OpenWrt SNAPSHOT r0-25058cf"> <img src="images/badges/kernel.svg" alt="kernel 6.18">
<img src="images/badges/soc.svg" alt="BCM47094"> <img src="images/badges/wifi.svg" alt="2x BCM4360 AC-PHY">
<img src="images/badges/ram.svg" alt="256 MB"> <img src="images/badges/flash.svg" alt="128 MB NAND">
</p>

This is a 1 GHz Cortex-A9 with 256 MB of RAM and 128 MB of NAND — the kind of box that shipped with
Linux 2.6 and a web UI with three tabs. The current image boots as a normal router: LAN `192.168.1.1/24`,
DHCP server on, WAN as a DHCP client, both BCM4360 radios broadcasting, and AdGuard Home filtering DNS.
Nothing here is emulated or "demo": every number on the built-in page is read from the running unit, and
every package was built for this board.

## What this image gives you

- **Ad blocking for every device** — AdGuard Home on `127.0.0.1:5353`, Quad9 DoH upstream; dnsmasq
  on `:53` forwards to it and falls back to `9.9.9.9` if it is down.
- **A working router out of the box** — LAN `192.168.1.1/24`, DHCP `100–249` with 12 h leases,
  WAN DHCP client. No second router is required.
- **Wi-Fi on at boot** — `AC68U-V3-2G` (ch 1, HT20) and `AC68U-V3-5G` (ch 36, VHT80), WPA2,
  country PL; both bridged to LAN.
- **Remote access without ports** — Tailscale (off until it has a node key), WireGuard, OpenVPN, ocserv packages installed; no active remote endpoint/tunnel is configured in this image.
- **Calls stay smooth** — SQM/cake shaping on the uplink.
- **Storage** — ksmbd SMB3 shares, aria2 downloads onto a hot-plugged disk, smartmontools.
- **Visibility** — nlbwmon per device, vnstat totals, collectd graphs, speedtest-go.
- **Peripherals** — ser2net, p910nd print server, usbip, WoL/UPnP.
- **Guard rails** — banip, watchcat, mwan3 failover, Wi-Fi schedule.
- **A real project page** — *Services → ★ Router project*: live temperature, load, RAM, uptime,
  clients, radio state, hardware notes, recovery steps, and both SSIDs.
- **Branding you can see** — GitHub-accredited version strings, model name and a footer badge on
  every LuCI page.

## What is already configured

All of this is applied on first boot by `/etc/uci-defaults`; nothing needs a terminal.

| Area | What you get |
|---|---|
| **Router mode** | LAN `192.168.1.1/24`, DHCP server on (`100–249`, 12 h), WAN DHCP client |
| **Wi-Fi** | `AC68U-V3-2G` ch 1 HT20 and `AC68U-V3-5G` ch 36 VHT80, WPA2-PSK, country PL, on by default |
| **DNS / adblock** | AdGuard Home (`127.0.0.1:5353`, web `:3000`, AdGuard filter on, Quad9 DoH); dnsmasq forwards to it |
| **VPN** | Tailscale (+LuCI), WireGuard (+LuCI), OpenVPN client/server, ocserv packages installed; no active remote endpoint/tunnel is configured |
| **QoS** | SQM / cake |
| **Stats** | collectd RRD graphs, nlbwmon per device, vnstat totals, web terminal (ttyd) |
| **Storage** | ksmbd SMB3, ext4 automount, SMART, aria2 |
| **Ops** | banip, watchcat, mwan3, udpxy, mosquitto, USB tethering fallback |
| **Project page** | *Services → ★ Router project* opens `/router.html` with live status via `/cgi-bin/router` |
| **Hygiene** | baked root and AdGuard passwords, logs capped in RAM |

## Why this is more than "another router image"

- **AC-PHY b43**: the open driver for BCM4360 (d11 rev 42) with both radios working on a
  BCM47094 — no proprietary `wl` blob, no half-broken 2.4 GHz.
- **It runs the modern stack on 256 MB**: AdGuard Home + Tailscale + WireGuard + SQM + ksmbd + aria2.
- **It is ready on first boot**: DHCP, DNS filtering and both APs are already on, so it works as a
  standalone router without another device upstream.
- **It documents itself**: the built-in page, `docs/discoveries.md`, and the PHY read-back data
  published upstream in [aleferri/b43-ac-wip#50](https://github.com/aleferri/b43-ac-wip/issues/50).

## Screenshots

Captured from a running unit with headless Chromium. All files are in [`images/`](images/).

<p align="center">
<img src="images/luci-overview.png" alt="LuCI overview" width="420">
<img src="images/router-page.png" alt="RT-AC68U project page" width="420">
</p>

More in [`images/`](images/) — login, statistics, nlbwmon, SQM, wireless, AdGuard.

## Hardware

| | |
|---|---|
| SoC | Broadcom **BCM47094** (BCM53011 switch), ARMv7 Cortex-A9, 2 cores @ 1 GHz |
| RAM | 256 MB |
| Flash | 128 MB NAND (Macronix, 2 KB page, BCH ECC) |
| Wi-Fi | 2× **BCM4360** (d11 core rev 42, AC-PHY rev 1, radio 0x2069 rev 4, femctrl **6**) |
| Ethernet | 4× GbE LAN + 1× GbE WAN (BCM53011) |
| USB | 1× USB 3.0 + 1× USB 2.0 |

## Builds

| Build | What changed |
|---|---|
| **v1.6** (current) | First-boot Wi-Fi fix: the board reports `asus,rt-ac68u`, so the overlay now accepts it, bakes a working wireless config, and tolerates missing UCI options. Flashed and verified; both APs come up on a clean boot. |
| v1.5 | Router mode by default (LAN `192.168.1.1`, DHCP on, WAN DHCP), Wi-Fi and AdGuard on, GitHub branding in firmware/model strings, crafted `/router.html` page with live status via CGI. |
| v3.1 / v3 | Internal builds: LuCI theme fix, project page, branding; radios were opt-in then. |
| v2 | Homelab package set, authenticated LuCI page; radios opt-in. |
| v1 | First hardware-validated AC-PHY image. |

The current v1.6 rebuild artifact is published as the
**[v1.6 release](https://github.com/imathanasia/rt-ac68u-v3-openwrt/releases/tag/v1.6)** (also tracked in
[`serve/`](serve/)); its SHA-256 is `7fddaf14a68601c343283e4bb29c6bf9c5d6decbb68913323d90dbdd9e138122`. The 2026-12-09 rebuild adds the
corrected page, dynamic SVG QR, and review fixes (Wi-Fi settings persist across reboots, one-time
first-boot setup, stock Tailscale service disabled); it is not yet hardware-tested. The v1.5 image remains at
the **[v1.5 release](https://github.com/imathanasia/rt-ac68u-v3-openwrt/releases/tag/v1.5)**.
Checksums are in [`serve/SHA256SUMS`](serve/SHA256SUMS). From the `serve/` directory, verify with
`sha256sum -c SHA256SUMS`.

> **v1.5 caveat:** the v1.5 GitHub release has a known first-boot Wi-Fi defect: both phys probe but no AP
> is created until `/rom/etc/uci-defaults/95-wifi-on.sh` is run manually. Use the v1.6 artifact in `serve/`
> for a working first boot.

## Build

```sh
./scripts/build.sh                      # config/config.homelab-v3
CFG=config/config.acphy ./scripts/build.sh   # the plain AC-PHY image
```

The script clones the pinned flatstik `b43-ac-phy` tree when needed, checks out commit `25058cf7`,
updates feeds, applies the unpack and LuCI footer patches, copies `files/` into the image tree,
scrubs stale DNS rc.d links, builds with `make -j$(nproc)`, asserts the `RT-AC68U` model string in
the TRX trailer, and prints the SHA-256.

The checked-in script targets the `-v3` profile. The v1.6 image was built for the upstream
`asus_rt-ac68u` device because the live board reports `asus,rt-ac68u`; the exact manual recipe is in
[`docs/build.md`](docs/build.md). Running `./scripts/build.sh` unchanged does **not** reproduce the
staged v1.6 TRX.

Source: OpenWrt main `SNAPSHOT` (`r0-25058cf`) + flatstik/AC66U_B1 branch `b43-ac-phy` @ `25058cf7`,
kernel 6.18.60, b43 AC-PHY. Artifact:
`bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx`.
Build notes and traps in [`docs/build.md`](docs/build.md) and [`docs/discoveries.md`](docs/discoveries.md).

## Flash and recover

Validated only on the ASUS RT-AC68U **V3** (BCM47094, 2× BCM4360 AC-PHY). Do not flash
RT-AC68U V1/V2, RT-AC66U, RT-AC66U B1, or RT-AC3200.

From stock ASUS firmware or DD-WRT, install from **CFE recovery** (the stock web UI rejects
unsigned images):

1. Power off, hold **reset**, power on, release when the power LED blinks slowly.
2. Set your PC to `192.168.1.10/24`, open `http://192.168.1.1/` and upload the `.trx` — or use ASUS
   **Firmware Restoration** with the same file, or `curl -T firmware.trx tftp://192.168.1.1/`.
3. Clear NVRAM with the previous firmware's method before flashing. On this OpenWrt image, the WPS
   button does **not** clear NVRAM; hold Reset for at least 5 seconds to reset the overlay.

Once OpenWrt is running, update in place with `sysupgrade -n /path/to/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx`
(verified with v1.6; the NAND-aware platform upgrade does not need a Reset hold). CFE recovery
remains the fallback if the unit does not boot. The update is single-slot, so do not cut power during
the kernel or UBI write.

## First run

| | |
|---|---|
| Address | `192.168.1.1` (router mode, DHCP on, WAN DHCP) |
| Login | `root` / `ac68u-admin` — change it with `passwd` |
| Wi-Fi | `AC68U-V3-5G` and `AC68U-V3-2G`, key `ac68u-change-me-now` |
| AdGuard | `admin` / `ac68u-admin` at `http://192.168.1.1:3000/` |
| Page | *Services → ★ Router project* (`/cgi-bin/luci/admin/services/router`, embeds `/router.html`) |

`/router.html` and `/cgi-bin/router` are also reachable directly without LuCI authentication. They
read status and can reload Wi-Fi; use LuCI for authenticated access.

## Credentials

| | user | password |
|---|---|---|
| SSH / LuCI | `root` | `ac68u-admin` |
| AdGuard Home | `admin` | `ac68u-admin` |
| Wi-Fi (both SSIDs) | — | `ac68u-change-me-now` |

Change all three after flashing: `passwd`, AdGuard → *Settings*, and the wireless config on the
*Network → Wireless* page. The root hash is set by `90-rootpass.sh`, the AdGuard hash lives in
`files/etc/adguardhome/adguardhome.yaml`.

## Documentation

[use-cases](docs/use-cases.md) · [limitations](docs/limitations.md) ·
[optional packages](docs/optional-packages.md) · [discoveries](docs/discoveries.md) ·
[features preview](docs/features-preview.html) · [AC3200 backport list](docs/ac3200-backport.md) ·
[R7000 probe plan](docs/r7000-probe-plan.md) · [femctrl 6 read-back](docs/femctrl6-readback.md)

## Versioning

The release trail continues from **v1.5**; **v1.6** is the current verified build, staged in
[`serve/`](serve/). The internal build trail (v1 AC-PHY image, v2 homelab packages, v3 page/branding)
is kept in [`CHANGELOG.md`](CHANGELOG.md). Older release images remain in **Releases**; the tree
mirrors the current build in `serve/` with checksums.

## License and credits

Project files, page and docs: MIT (see `LICENSE`). Firmware: OpenWrt (GPL-2.0) with
flatstik's AC-PHY b43 work, built on aleferri/b43-ac-wip. See [`NOTICE`](NOTICE).

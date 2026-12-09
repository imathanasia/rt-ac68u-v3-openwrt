## v1.6 — first-boot Wi-Fi fix (2026-12-03, flashed and verified)

- **Root cause found**: the v1.5 image boots with board name `asus,rt-ac68u`, but
  `/etc/init.d/router-wifi` only accepted `asus,rt-ac68u-v3|netgear,r7000`, so the
  service returned silently and never configured the radios. `98-ap-mode.sh` also
  aborted under `set -eu` on a `uci -q delete` of an absent option, so
  `/etc/router-wifi.conf` was never created; with no `/rom/etc/config/wireless`,
  `95-wifi-on.sh` waited for sections that hotplug had not generated yet and
  silently timed out. Result: both phys probed and firmware loaded, but no AP.
- **Fix**: accept `asus,rt-ac68u` in `router-wifi` and `94-legacy-aliases.sh`, log
  unsupported boards instead of returning silently, make `98-ap-mode.sh` tolerant
  of missing UCI options, and bake a working `files/etc/config/wireless` (paths,
  channels, SSIDs and keys captured from the live unit after a manual
  `95-wifi-on.sh` run brought both APs up).
- Verified offline: shell syntax, baked config byte-identical to the working live
  config, and `wifi config` only creates `/etc/config/wireless` when absent, so
  the hotplug detector cannot duplicate the baked sections.
- Rebuilt successfully in `<openwrt-build-tree>` with the fixed overlay and
  `config.homelab-v3` switched to the `asus_rt-ac68u` device/profile (the same device
  v1.5 used). Artifact: `serve/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx`,
  52,953,088 bytes, valid `HDR0` TRX, `RT-AC68U` product ID, squashfs magic at `0x441000`,
  375 packages including `kmod-b43-next`. SHA-256:
  `7fddaf14a68601c343283e4bb29c6bf9c5d6decbb68913323d90dbdd9e138122`; `SHA256SUMS` updated.
  The built rootfs contains the baked wireless config, both board-gate fixes and
  `98-ap-mode.sh` without `set -e`.
- Flashed on the live RT-AC68U with `sysupgrade -n /tmp/v16.trx` (the NAND-aware TRX path in
  `/lib/upgrade/platform.sh`, no physical Reset hold needed). Verified on the clean boot:
  `phy0-ap0` (`AC68U-V3-2G`, ch 1 HT20) and `phy1-ap0` (`AC68U-V3-5G`, ch 36 VHT80) both
  `AP-ENABLED` within ~25 s, `router-wifi.conf` present, every uci-default consumed, no
  `unsupported board` warning, LAN `192.168.1.1`, `b43_next` loaded.
- **2026-12-09 review fixes** (staged rebuild, not yet re-flashed):
  - `router-wifi` runs its forced setup once (`/etc/router-wifi.configured`) and on later
    boots only waits for the radios and reloads Wi-Fi, so LuCI changes to SSID, key, channel,
    encryption or a deliberately disabled radio survive reboots.
  - The stock `tailscale` service (no `enabled` gate) is disabled and stopped alongside the
    custom `tailscale-hl`, so nothing Tailscale runs until explicitly enabled.
  - `?stat` neighbour parsing uses `awk '$2=="lladdr"'` on `ip -4 neigh` instead of
    word-splitting the raw output, which had produced bogus clients (`ip == mac`, tokens such
    as `lladdr`/`REACHABLE`, IPv6 neighbours).
  - QR selects `default_radioN` by name, maps combined `psk+owe` to OWE, omits the key for
    OWE/nopass, and escapes `"` after the WIFI: separators.
  - USB tether joins the `wan` firewall zone so LAN clients get NAT when the phone becomes
    the default route.
  - The root-password log line no longer prints the default password; redundant
    `encryption`/`key` copies on the `wifi-device` sections were removed.
  - The project page builds SSID/IP/MAC rows as text nodes instead of `innerHTML`.
  - `validate.sh` adds `sh -n` over the overlay, an overlay secret scan with a documented
    allowlist, stub-driven `stat` JSON and QR payload tests, a baked-QR-PNG rootfs check and
    `sha256sum -c` for `serve/`; `build.sh` now verifies the vendor-blob checksum and runs
    `validate.sh` on the fresh artifact.
- The 2026-12-09 rebuild puts the corrected page, dynamic SVG QR and the fixes above in the
  staged TRX; the previously flashed unit still runs the 2026-12-03 image.

## v1.5 — pre-configured router image

> Known first-boot defect: both phys probe and firmware loads, but no AP is created until
> `/rom/etc/uci-defaults/95-wifi-on.sh` is run manually. Do not use v1.5 for a working first boot.

- **Router mode by default**: LAN `192.168.1.1/24`, no LAN gateway/DNS, WAN DHCP client,
  DHCP server on (`100–249`, 12 h), dnsmasq forwarding to AdGuard and Quad9.
- **Wi-Fi on by default**: both b43 AC-PHY radios enabled, `AC68U-V3-2G` (ch 1, HT20) and
  `AC68U-V3-5G` (ch 36, VHT80), country PL, WPA2 with `ac68u-change-me-now`.
- **AdGuard Home on by default**: config in `/etc/adguardhome/adguardhome.yaml`, DNS on
  `127.0.0.1:5353`, web `:3000`, Quad9 DoH and the AdGuard filter enabled; `adguardhome`
  init enabled, the old `adguard-hl` helper disabled.
- **Credentials**: root / `ac68u-admin` via a deterministic SHA-512 shadow hash, AdGuard
  `admin` / `ac68u-admin` via a bcrypt hash — no interactive `passwd` at first boot.
- **Branding**: GitHub-accredited `DISTRIB_DESCRIPTION`, `PRETTY_NAME`, `OPENWRT_RELEASE`,
  board model and `/tmp/sysinfo/model`; LuCI pinned to `/luci-static/openwrt.org`.
- **Crafted page**: `/router.html` with live status through `/cgi-bin/router` (stat, dynamic QR from
  live wireless config for both SSIDs, ping, diag, Wi-Fi reload), embedded in the LuCI project view.
- **Build hygiene**: pinned source checkout, idempotent patches, stale DNS rc.d links
  scrubbed from the rootfs, artifact model-string assertion and SHA-256 print.
- Removed the wrong-brand AC3200 logo assets and lab addresses from docs and scripts.

Entries below describe older builds; current defaults are the v1.6 ones above.

## v3.1 — page fixes after first-boot review

- **Theme**: `luci.main.mediaurlbase` pointed at `/luci-static/openwrt.org`, which this image does
  not ship, so every page ran in LuCI's *theme fallback*; pinned to `/luci-static/bootstrap`.
- **Project page**: load average was printed in 16.16 fixed point (×65536), RAM in KB labelled MB,
  and radios were reported from uci instead of the live AP state. Service tiles read the wrong
  ubus shape, so everything said "not installed"; now uses `service list {name:"*",verbose:true}`
  and real `network.wireless status`, with corrected init-script names.
- **Content**: recovery now names ASUS **Firmware Restoration** and the WPS NVRAM clear, and says
  plainly that this board has no sysupgrade image; the old "first 5 minutes" list became a Quick
  start with links that exist.
- Diagnostics for the above: `docs/discoveries.md`.

## v3 — project page, branding, authenticated UI

- **Services → ★ RT-AC68U**: the project page is a LuCI view (login required by
  construction), showing radio state, hardware (femctrl 6, table 0x0a link), service states,
  recovery steps, a first-5-minutes checklist, and a Wi-Fi QR when a radio is on.
- **Footer badge on every page**: `patches/luci-footer-badge.patch` adds a fixed
  "★ RT-AC68U project" link to the LuCI base footer (theme-independent).
- **Branding**: `DISTRIB_DESCRIPTION` and `os-release PRETTY_NAME` become
  `OpenWrt SNAPSHOT (r0-25058cf) · RT-AC68U V3 mod by ImAthanasia`; the DTS model string gains
  `, mod by ImAthanasia`.
- **Baked default credentials**: `root / changeme` in that build (v1.5 ships `ac68u-admin`).
- `qrencode` added for the Wi-Fi QR. Radios still ship off; the QR only appears when one is on.
- Docs: `use-cases.md`, `limitations.md`, `optional-packages.md`, `discoveries.md`,
  `r7000-probe-plan.md`, `ac3200-backport.md`; screenshot script under `scripts/`.

## v2 — homelab feature set, radios off by default

- **Radios stay off unless asked.** `wifi-radio on|off|status` (`/usr/sbin/wifi-radio`)
  starts/stops the APs; at boot the b43 phy driver loads but no AP interface is up, so the
  unit transmits nothing. `/etc/init.d/ac68u-wifi` ships disabled and
  `/etc/uci-defaults/95-wifi-off.sh` enforces it.
- **Packages added** (on top of the 353-package AC-PHY image): `ser2net`, `p910nd`,
  `usbip`, `udpxy`, `watchcat`, `wifischedule`, `ttyd` + LuCI apps, `luci-app-statistics`,
  `luci-app-commands`, `luci-app-wol`, `luci-app-upnp`, `smartmontools`, `htop`, `curl`,
  `speedtest-go`. Image: 52,428,800 B, 378 packages.
- **Tailscale is off until it has a node key** (`/etc/uci-defaults/96-tailscale-off.sh`);
  AdGuard Home stays on (LAN DNS → 127.0.0.1:5353 → DoH).
- **Not changed:** AP-mode network (192.168.1.200, upstream 192.168.1.1, DHCP off),
  AdGuard Home, SQM, ksmbd, aria2, nlbwmon, vnstat2, banip, mwan3 — all present since v1.
- The 32 MiB initramfs image is no longer built (`CONFIG_TARGET_ROOTFS_INITRAMFS` off):
  with the extra packages it exceeded the trx limit for the initramfs variant only.
- Flashed from DD-WRT r66631 through the CFE recovery page (DD-WRT's own upgrade cannot
  write it: its `linux` mtd is only 30 MB).

## v1 — OpenWrt with open-source BCM4360 Wi-Fi (AC-PHY)

- First hardware-validated image: both radios broadcasting, LuCI reachable, IRQ layout fixed.
- Source: flatstik/AC66U_B1 `b43-ac-phy` @ 25058cf7, kernel 6.18.60, b43 AC-PHY, femctrl 6.

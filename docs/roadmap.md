# Roadmap

**2026-11-14 update — driver move.**  b43-next is now the maintained line;
#26349 is being closed in favour of it and its package is
openwrt/openwrt#26717 (`kmod-b43-next`).  A b43-next build (f864076b) was
flashed and validated on the unit: both bands as AP, handover to
`bcma-next-pci-bridge` (bcmn0/bcmn1), IRQ pinning intact, LuCI fine.  The
driver-rebase item below is therefore superseded by "track b43-next
commits and rebuild from the package".

# Roadmap and deep-dive findings

Current state: the v1.6 image boots in router mode (`192.168.1.1`, DHCP on, WAN DHCP), with both
APs and AdGuard Home on. It was flashed with `sysupgrade -n` and verified on a clean boot on
2026-12-03; both APs came up without manual intervention. The items below are realistic next
steps, ordered by value. Any rebuild still needs explicit approval.

## A. Driver: track b43-next (rebase plan superseded)

v1.6 uses **`kmod-b43-next 6.18.60.2026.11.14~ee7ed443-r1`** from
openwrt/openwrt#26717. It no longer embeds the **b43-ac-wip `7bc6476` (2026‑11‑06)** patch set
via OpenWrt PR #26349. The earlier plan to regenerate `816-02/03` from b43-ac-wip at `c509fb83`
is historical and should not be applied on top of the b43-next package. Keep following b43-next
commits and rebuild from the package.

**Do not** switch to OpenWrt PR #25922 (the N-PHY/HT-PHY series): the PR author measured
**316–347 Mbit/s** there versus **397–421 Mbit/s** for the AC-PHY path on the same RT-AC56U,
because the AC header no longer fits the TX headroom and frames get reallocated
(`ieee80211_skb_resize`).

## B. Driver features we can test now, no rebuild

| Knob | How | Notes |
|---|---|---|
| `txbf=1` | `echo options b43 txbf=1 >> /etc/modules.d/*b43*` or `insmod b43 txbf=1` | TX beamforming on an open BSS; measure before/after |
| DFS channels | set 5 GHz to ch52/100 with country PL | driver has ETSI/FCC radar detection, **not certified** |
| multi-BSS (guest SSID) | add a second `wifi-iface` on each radio | driver supports up to 4 SSIDs per radio; needs a firewall zone |
| 2.4 GHz HT40 | `htmode HT40` on ch1–11 | upstream says 2.4 GHz 40 MHz is **not characterised**; not recommended |

## C. Packages worth adding (all present in feeds)

| Package | Purpose | Size/risk |
|---|---|---|
| `acme-acmesh` + `luci-app-acme` | Let's Encrypt certs for LuCI/AdGuard | small |
| `miniupnpd` + `luci-app-upnp` | UPnP/NAT-PMP for consoles and games | small, security trade-off |
| `tinyproxy` + `luci-app-tinyproxy` | HTTP proxy for the LAN | small |
| `zerotier` | SD-WAN VPN (CLI/UCI only, no LuCI app in this feed) | medium |

Already present: `aria2` (Download Master), ksmbd (Samba), AdGuard Home (DNS filtering). No DLNA
media server is shipped and none is planned: the USB disk is exposed as an SMB share instead.
`cloudflared`, `smartdns` and `https-dns-proxy` were removed from the build in favour of AdGuard
Home's Quad9 DoH upstream.

Not available in these feeds: `luci-app-diskman`, `luci-app-hdd`, `luci-app-nft-qos`,
`luci-app-zerotier`.

## D. ASUSWRT-Merlin / community features → OpenWrt equivalents

| Merlin / add-on | OpenWrt on this image |
|---|---|
| AiProtection (Trend Micro) | AdGuard Home + banip (already) |
| Adaptive QoS | SQM/CAKE (already) |
| Traffic Analyzer | nlbwmon (already), vnstat2 (already) |
| VPN Fusion / multiple tunnels | WireGuard + ocserv + mwan3/pbr (already) |
| Download Master | aria2 (already) |
| Media Server | SMB share via ksmbd (already); no DLNA server |
| Samba share | ksmbd (already) |
| Let's Encrypt | **add acme** |
| DDNS | ddns-scripts (already) |
| Guest network | **multi-BSS, doable** (driver supports it) |
| Beamforming | **txbf=1, doable** |
| Diversion (adblock) | AdGuard / adblock-fast (already) |
| Skynet (firewall) | banip (already) |
| spdMerlin (speed logging) | iperf3 cron / collectd; optionally `speedtest-go` |
| connmon (latency log) | collectd ping plugin / smokeping |
| scribe (remote syslog) | logd remote (already) |
| AiMesh / Smart Connect / roaming assistant | **not possible**: b43 AC-PHY has no 802.11k/v, no band steering |
| 160 MHz | **not possible**: driver exposes 80 MHz max |
| MU-MIMO | not on BCM4360 (Wave 1) |
| CPU overclock (Merlin NVRAM) | not applicable; clocks are fixed by the bootloader |

## E. What is deliberately not planned

- Proprietary Broadcom `wl` blob (licensing unclear, untested on this board) — open-source
  b43 works, so there is no reason.
- N-PHY/HT-PHY series (#25922) — costs throughput and is not needed here.
- 2.4 GHz HT40 — uncharacterised upstream and bad for a crowded band.
- DFS certification claim — the detector is experimental.

## F. Next steps, in order

1. Run `WiFiTest.ps1` on both bands (the user has the script); get real throughput numbers.
2. From those numbers decide whether to test `txbf=1`/DFS (B) and whether to track a newer
   b43-next package.
3. Add 2–4 packages (C) — acme, UPnP and zerotier are the most useful.
4. Guest SSID + firewall zone (B/C).
5. Rebuild, validate, reflash; keep the wired SNAPSHOT image as fallback.

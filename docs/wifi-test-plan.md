# Wi-Fi test status and remaining checks

## Already verified on the unit (2026‑11‑14, clean flash)

- Both radios probe: `b43-phy0/phy1: Broadcom 4360 WLAN found (core revision 42)`,
  AC‑PHY rev 1, radio `0x2069` rev 4, **no `-95`**.
- The image configures the APs itself on first boot:
  `AC68U-V3-2G` channel 1 / HT20 / 20 dBm, `AC68U-V3-5G` channel 36 / VHT80 / 23 dBm.
- LuCI: login + overview HTTP 200. Dashboard `http://192.168.1.1/router.html` HTTP 200 (legacy `/ac68u.html` redirects).
- Interrupt pinning active: eth0 + 2.4 GHz radio on CPU1, 5 GHz radio on CPU0.
- DNS: dnsmasq → AdGuard Home (191k filter rules) → Quad9 DoH.

## 2026-12-03 status: first-boot regression and v1.6 fix

- The v1.5 image flashed on the unit had no AP after boot. Both phys still probed, firmware
  784.2 loaded and `b43-next` worked; the failure was configuration. `board_name` is
  `asus,rt-ac68u`, so `router-wifi` skipped the board, `98-ap-mode.sh` aborted under `set -eu`
  before writing `/etc/router-wifi.conf`, and `95-wifi-on.sh` timed out waiting for UCI sections
  that no hotplug had generated. Running `/rom/etc/uci-defaults/95-wifi-on.sh` manually brought
  both APs up, confirming the hardware path.
- v1.6 bakes the working `/etc/config/wireless` and removes both board/config faults. It was
  flashed with `sysupgrade -n /tmp/v16.trx` and verified on a clean boot on 2026-12-03:
  `phy0-ap0` (`AC68U-V3-2G`, ch 1 HT20) and `phy1-ap0` (`AC68U-V3-5G`, ch 36 VHT80) both reached
  `AP-ENABLED` within about 25 seconds, `router-wifi.conf` was present, every uci-default had
  been consumed, there was no `unsupported board` warning, LAN was `192.168.1.1`, and
  `b43_next` was loaded.
- Keep the throughput and contention tests below as the remaining work.

## Remaining: client throughput and contention

From a laptop/phone joined to `<SSID>-2G` and `<SSID>-5G` (default key `ac68u-change-me-now`,
change it first in `/etc/router-wifi.conf`):

```sh
iperf3 -c 192.168.1.1 -P 4      # client -> router
iperf3 -c 192.168.1.1 -P 4 -R   # router -> client
```

Reference from the same driver on other boards: 2.4 GHz HT20 ≈ 140/160, 5 GHz VHT80
≈ 360/380 Mbit/s (EA6900 soak); up to 414/414 on an RT‑AC56U. This board is a 1 GHz
class SoC, so expect somewhat less.

**The important test**: keep a sustained 5 GHz download running and, at the same time, check
that a 2.4 GHz client stays associated and still passes traffic. Without the pinning the
2.4 GHz receive ring overflows under that load, the radio stops acknowledging for 30–90 s and
the client drops while beacons keep going out.

```sh
router-wifi-test            # radios, IRQ spread, driver health, overflow/restart counters
router-wifi-test --watch    # follow the radio interrupts live
router-wifi-test --iperf    # start an iperf3 server on the router
```

## Remaining functional checks

The shipped image uses the upstream `asus,rt-ac68u` DTS, not the V3 DTS. Confirm the hardware paths
that are not covered by the Wi-Fi verification:

1. Cold boot: both APs are `AP-ENABLED` within ~30 s; `iw dev` shows AP on both phys.
2. Ethernet: all four LAN ports and the WAN port link and pass traffic at the expected speed;
   `swconfig dev switch0 show` reports the expected port map.
3. USB: test both ports; `lsusb -t` must show 5000M on a SuperSpeed device in the USB 3.0 port.
4. Buttons/LEDs: Reset ≥5 s triggers factory reset; short Reset reboots; LAN/WAN/Wi-Fi LEDs follow
   link and radio state. WPS does not clear NVRAM on this image.
5. Update/recovery: `sysupgrade -n` round-trip boots with both APs; CFE recovery accepts the same TRX;
   power loss during the kernel/UBI write is recoverable only through CFE.
6. Routing/DNS: WAN obtains DHCP; LAN DHCP serves `192.168.1.100–249`; `dig @192.168.1.1` resolves
   through AdGuard on `127.0.0.1#5353`; AdGuard UI answers on port 3000.
7. Service sanity: `tailscaled` may run without a node key but must not create a tunnel; UPnP is off,
   NAT-PMP state is intentional; no service is in a crash loop (`logread | grep -i -E 'oom|segfault|respawn'`).

## Still open

- USB 3.0 with a real SuperSpeed device (`lsusb -t` should show 5000M; the controller
  already reports `Host supports USB 3.0 SuperSpeed`).
- Long soak (look for `Controller restarted`, ucode fatal, TX queue stall).
- Known upstream issue: an A‑MPDU TX-queue stall (association stays up, downlink stops).
  If seen, it is a driver bug — report at `https://github.com/aleferri/b43-ac-wip/issues`
  with `dmesg`.
- CPU temperature sits around 63–66 °C with all services running; fine, but worth watching
  under load.

## Reporting this board upstream

`docs/upstream-report-ac68u-v3.md` has the full text (first femctrl‑6 ASUS board, first
BCM47094 report). `docs/upstream-report-uhttpd-luci.md` covers the two image/web-UI
findings: `luci-light` missing `uhttpd-mod-ucode`, and uhttpd 2026.11 requiring CGI headers.

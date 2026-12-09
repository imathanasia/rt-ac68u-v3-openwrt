# Installing OpenWrt on ASUS RT-AC68U V3

This document describes how to flash the OpenWrt `SNAPSHOT` (`r0-25058cf`) image onto the ASUS RT-AC68U V3
(BCM47094, 2× BCM4360 AC-PHY).

## Prerequisites

- ASUS RT-AC68U V3 router
- A computer with an Ethernet port
- An Ethernet cable
- The OpenWrt `.trx` image file (built from this repo; v1.6 is staged in `serve/`)

> **Hardware check:** validated only on the ASUS RT-AC68U **V3** (BCM47094, 2× BCM4360 AC-PHY).
> Do not flash RT-AC68U V1/V2, RT-AC66U, RT-AC66U B1, or RT-AC3200. Confirm with
> `ubus call system board` before flashing.

Verify the image before flashing, from the `serve/` directory:

```sh
sha256sum -c SHA256SUMS
```

## Flashing Overview

The stock ASUS web UI accepts only ASUS-signed firmware images, so it rejects OpenWrt. Use **ASUS Recovery Mode** (CFE recovery mode), which performs no signature check, or the ASUS Firmware Restoration utility, which drives the same recovery path.

## Step 1: Enter Recovery Mode

1. Power off the router.
2. Hold the **Reset** button.
3. Power on while still holding Reset.
4. Keep holding until the Power LED blinks slowly (~5–10 seconds).
5. Release Reset. The CFE bootloader is active at `http://192.168.1.1/`.

## Step 2: Flash the Image

1. Connect your computer to a LAN port.
2. Set a static IP: `192.168.1.10/24`, gateway `192.168.1.1`.
3. Open `http://192.168.1.1/` in a browser.
4. Upload the `.trx` image via the CFE recovery page (POST to `/f2.htm`).
5. Alternatively, use ASUS Firmware Restoration with the same `.trx` file.
6. Wait for the upload and reboot to complete.

> The CFE recovery page reports "Receive file size=" with a value 48 bytes above the actual file size. This is normal.

## Step 3: First Boot

1. Default LAN address: `192.168.1.1/24` (router mode, DHCP server on, WAN DHCP client).
2. Default login: `root` / `ac68u-admin`; AdGuard Home is `admin` / `ac68u-admin` at
   `http://192.168.1.1:3000/`.
3. **Change the passwords immediately**: `passwd` and AdGuard → *Settings*.
4. Wi-Fi is on by default: `AC68U-V3-5G` (ch 36, VHT80) and `AC68U-V3-2G` (ch 1, HT20),
   key `ac68u-change-me-now`. Use `wifi-radio off` if you need to stop the radios;
   `wifi-radio status` shows their state.
5. `/router.html` and `/cgi-bin/router` are reachable without LuCI login; use LuCI for authenticated
   access and do not leave the router on an untrusted LAN before changing the defaults.

## Updating an Existing OpenWrt Install

Once OpenWrt is running, no CFE recovery is needed for a normal update. Copy the `.trx` to the
router and run `sysupgrade`; the NAND-aware platform upgrade does not need a Reset hold.

```sh
scp openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx root@192.168.1.1:/tmp/
ssh root@192.168.1.1 'sysupgrade -n /tmp/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx'
```

`-n` discards the saved configuration and restores the baked defaults. It was used for the
verified v1.6 update because the Wi-Fi/board fixes live in the image defaults. Omit `-n` only if
you have reviewed the config you want to keep. CFE recovery remains the fallback if the router
does not come back.

## Clearing NVRAM

When coming from another firmware, clear NVRAM using that firmware's method before flashing the OpenWrt
image:
1. Power off the router.
2. Hold **WPS**, power on, keep holding ~10 seconds.
3. Release WPS.

This WPS sequence is a stock-ASUS/CFE action. On the OpenWrt image, the WPS button does not clear
NVRAM; hold Reset for at least 5 seconds to reset the overlay.

## Returning to Stock ASUS Firmware

Use the same CFE recovery procedure with the stock ASUS firmware `.trx` file.

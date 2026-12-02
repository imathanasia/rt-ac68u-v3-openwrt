# Installing OpenWrt on ASUS RT-AC68U V3

This document describes how to flash OpenWrt 25.12 onto the ASUS RT-AC68U V3 (BCM47094, 2× BCM4360 AC-PHY).

## Prerequisites

- ASUS RT-AC68U V3 router
- A computer with an Ethernet port
- An Ethernet cable
- The OpenWrt `.trx` image file (built from this repo or downloaded from Releases)

## Flashing Overview

The stock ASUS web UI and ASUS Firmware Restoration utility only accept ASUS-signed firmware images. OpenWrt images are not signed, so they are rejected. Use **ASUS Recovery Mode** (CFE recovery mode), which performs no signature check.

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

## Clearing NVRAM

When coming from another firmware, clear NVRAM:
1. Power off the router.
2. Hold **WPS**, power on, keep holding ~10 seconds.
3. Release WPS.

## Returning to Stock ASUS Firmware

Use the same CFE recovery procedure with the stock ASUS firmware `.trx` file.

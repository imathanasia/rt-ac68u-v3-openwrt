# Flashing the ASUS RT-AC68U V3 (no serial console)
## Why not the web UI
Stock ASUS and Asuswrt-Merlin accept only ASUS-signed images. Our image is a valid TRX (it carries the RT-AC68U product ID) but it is not signed, so the web UI answers: "Invalid Firmware Upload — to comply with regulatory amendments… uncertified third party firmware."
## Entering recovery mode
Power off. Hold **Reset**, power on, keep holding until the **Power LED blinks slowly** (~5–10 s), release.
PC: static IP 192.168.1.10/24, gateway 192.168.1.1, cable to a LAN port.
## Flash with either:
* **ASUS Firmware Restoration** utility (Windows) — from the ASUS RT-AC68U support page, or
* plain TFTP: curl -T openwrt-...trx tftp://192.168.1.1/
## Wait 5–10 minutes; it reboots into OpenWrt. First boot applies the baked defaults.
Going back to ASUS firmware: same procedure with the stock RT-AC68U V3 restore image from ASUS.
Never use 30-30-30 on this board (Broadcom ARM).
After the first boot, extra software comes from LuCI → System → Software ("apk"). To update an existing OpenWrt install, copy the `.trx` to `/tmp/` and run `sysupgrade -n /tmp/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx` (verified with v1.6; no Reset hold needed). CFE recovery remains the fallback.

# Recovery — ASUS RT-AC68U V3

The RT-AC68U V3 is difficult to brick permanently because the CFE bootloader resides in a protected boot partition and always provides a recovery mode.

## Recovery Modes

### CFE Recovery Mode (Web/TFTP)

This is the primary recovery method. No serial console is required.

1. Power off the router.
2. Hold **Reset**, power on, keep holding until the Power LED blinks slowly (~5–10 s).
3. Release Reset. The CFE bootloader is active at `http://192.168.1.1/`; set your PC to
   `192.168.1.10/24`.
4. Flash a known-good `.trx` image via the CFE recovery web page or ASUS Firmware Restoration.
5. Wait for the reboot to complete. The image comes up at `192.168.1.1` with DHCP on; log in as
   `root` / `ac68u-admin`.

### Updating an Existing OpenWrt Install

CFE is not required for a normal update. Copy the `.trx` to `/tmp/` and run:

```sh
sysupgrade -n /tmp/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx
```

`-n` restores the baked defaults. This was verified with v1.6; the NAND-aware platform upgrade
does not need a Reset hold. If the unit does not return, fall back to CFE recovery below.

## If the Router Appears Dead After Flashing

The router is almost certainly still in CFE recovery mode. Re-enter it (power off, hold Reset while powering on) and flash again.

A bad flash on the RT-AC68U V3 almost never kills the device because CFE lives in a separate protected partition.

## Wi-Fi Does Not Come Up

The RT-AC68U V3 uses the open-source **b43 AC-PHY** driver for both BCM4360 radios. No proprietary `wl` blob is required.

Symptoms of wireless issues:
- Radios do not appear
- `dmesg` shows `b43-phy0: Broadcom 4360 WLAN found` but no AP interfaces
- `dmesg` shows `FOUND UNSUPPORTED PHY`

### Recovery Steps:

1. Verify `kmod-b43-next` is installed (not `kmod-b43` — they conflict).
2. Verify the AC-PHY firmware is included with `kmod-b43-next` (firmware for AC-PHY BCM4360); there is no separate `b43-firmware-784-ac` package.
3. Check `dmesg | grep b43` for probe errors.
4. Check `wifi-radio status`: both APs are on by default (`AC68U-V3-2G` ch 1,
   `AC68U-V3-5G` ch 36). If someone stopped them, run `wifi-radio on`.
5. Confirm the generated wireless config with `uci show wireless` and restart with
   `/etc/init.d/router-wifi restart`.

## CFE Corruption

CFE lives in a protected boot partition. It is **never** touched by OpenWrt sysupgrade or the `.trx` flash from CFE recovery.

If CFE is corrupted:
1. You will need an external SPI-NAND programmer to restore it.
2. There is no software recovery path from a corrupted CFE.
3. Always back up `mtd0` (CFE) and `mtd1` (NVRAM) before any flash:
   ```sh
   # From the router via SSH:
   dd if=/dev/mtd0 of=/tmp/mtd0-cfe.bin
   dd if=/dev/mtd1 of=/tmp/mtd1-nvram.bin
   # Copy /tmp/mtd0-cfe.bin and /tmp/mtd1-nvram.bin off the device
   ```

## NVRAM and femctrl 6

The RT-AC68U V3 uses `femctrl=6` for both BCM4360 radios. The FEM table is derived from NVRAM, not from an SROM on the chip. NVRAM values:
- `femctrl=6` (both radios)
- `boardflags3=0x04000000` (2.4 GHz radio, femctrl_sub 0)
- `devpath0=pci/1/1` (2.4 GHz)
- `devpath1=pci/2/1` (5 GHz)

Do not modify these values unless you understand the FEM table implications.

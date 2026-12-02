# Verified hardware facts
Taken from the running unit (`ubus` call system board, `dmesg`, `/proc/mtd` and `iw`), and from the ASUS/Merlin boot log of the same board.

```
SoC | Broadcom BCM47094 (BCM53011 switch), ARMv7 Cortex-A9, 2 cores @ 1 GHz
RAM | 256 MB DDR3
Flash | 128 MB NAND (Macronix, 2 KB page, BCH ECC)
Wi-Fi | 2× BCM4360 (d11 core rev 42, AC-PHY rev 1, radio 0x2069 rev 4, femctrl 6)
Ethernet | 4× GbE LAN + 1× GbE WAN (BCM53011)
USB | 1× USB 3.0 + 1× USB 2.0
Serial | internal 4-pin 3.3 V TTL header, 115200 8N1 (not needed for flashing)
Recovery | ASUS CFE web/TFTP recovery at 192.168.1.1
```

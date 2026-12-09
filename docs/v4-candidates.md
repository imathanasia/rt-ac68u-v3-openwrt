# v4 candidate features — research notes

**Status: partly shipped.** Everything marked ✅ is in the v1.0 image now; the rest is the shortlist for future builds. Install-at-runtime instructions are in [optional-packages.md](optional-packages.md).

## Candidate features awaiting inclusion

1. **VHT80 on 5 GHz** — VHT80 on channel 36 is shipped and enabled by default (`AC68U-V3-5G`); VHT40 on adjacent blocks (36+40, 44+48) works. Regulatory domain changes do not unlock 80 MHz. A custom CLM blob could enable additional blocks, but is not publicly redistributable.
2. **160 MHz** — Not attempted; the b43-next port has no 160 MHz support for BCM4360.
3. **MU-MIMO** — Not implemented by b43-next on this hardware.
4. **Beamforming** — Not implemented; relies on driver-level CSI feedback which is absent.
5. **DFS without CAC** — Not viable; 60-second CAC is required before AP starts on a DFS channel.
6. **4×4 MIMO** — Hardware is 3×3; 4×4 capability not validated.
7. **WPA3-PSK** — Not validated on b43-next; WPA2-PSK (psk2) is the tested and working mode.
8. ** Concurrent AP on both bands with full speed** — Tested and working: both APs up simultaneously carry traffic with WPA2-CCMP in hardware. Long-term stability and DFS were not tested.
9. ** Hardware offload / FA** — Broadcom flow acceleration (FA) is submitted to net-next; without it, routing stays CPU-bound (~600 Mbit/s ceiling). FA would improve NAT/throughput for users with gigabit lines.
10. **LDPC and A-MSDU reception** — Already implemented in b43-next; measured improvements in throughput and reliability.
11. **2.4 GHz 40 MHz** — Works but is antisocial in dense areas; HT20 is the seeded default.
12. ** Concurrent AP + SQM + AdGuard** — All three run simultaneously on 256 MB RAM; AdGuard’s default filter lists plus query logs can grow; prune or move them to avoid OOM.

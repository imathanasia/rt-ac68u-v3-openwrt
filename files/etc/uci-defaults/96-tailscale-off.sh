#!/bin/sh
# Tailscale is opt-in: the binary ships (or is staged in /opt/tailscale) but
# does not start until it has a node key.  After copying it in:
#   touch /opt/tailscale/enabled && /etc/init.d/tailscale-hl start
#   tailscale --socket=/tmp/tailscaled.sock up
/etc/init.d/tailscale-hl disable 2>/dev/null
/etc/init.d/tailscale-hl stop 2>/dev/null
# The stock tailscale service has no enabled gate and would otherwise start
# tailscaled on every boot; disable it too.  Enable either one explicitly
# (in LuCI or `service enable`) when a node key is available.
/etc/init.d/tailscale disable 2>/dev/null
/etc/init.d/tailscale stop 2>/dev/null
exit 0

#!/bin/sh
n=0
while [ "$n" -lt 60 ]; do
	[ -n "$(uci -q show wireless 2>/dev/null | sed -n 's/^wireless\.\([^.]*\)=wifi-device$/\1/p')" ] && break
	sleep 2
	n=$((n + 1))
done

for dev in $(uci -q show wireless 2>/dev/null | sed -n 's/^wireless\.\([^.]*\)=wifi-device$/\1/p'); do
	band=$(uci -q get "wireless.$dev.band")
	case "$band" in
		2g) ch=1; htmode=HT20; ssid=AC68U-V3-2G ;;
		5g) ch=36; htmode=VHT80; ssid=AC68U-V3-5G ;;
		*)
			ch=$(uci -q get "wireless.$dev.channel")
			case "$ch" in
				''|1|2|3|4|5|6|7|8|9|10|11|12|13|14) ch=1; htmode=HT20; ssid=AC68U-V3-2G ;;
				*) ch=36; htmode=VHT80; ssid=AC68U-V3-5G ;;
			esac
			;;
	esac
	uci -q set "wireless.$dev.disabled=0"
	uci -q set "wireless.$dev.country=PL"
	uci -q set "wireless.$dev.channel=$ch"
	uci -q set "wireless.$dev.htmode=$htmode"
	uci -q set "wireless.$dev.encryption=psk2"
	uci -q set "wireless.$dev.key=ac68u-change-me-now"
	for ifc in $(uci -q show wireless 2>/dev/null | sed -n 's/^wireless\.\([^.]*\)=wifi-iface$/\1/p'); do
		[ "$(uci -q get "wireless.$ifc.device")" = "$dev" ] || continue
		uci -q set "wireless.$ifc.disabled=0"
		uci -q set "wireless.$ifc.ssid=$ssid"
		uci -q set "wireless.$ifc.encryption=psk2"
		uci -q set "wireless.$ifc.key=ac68u-change-me-now"
	done
done

uci -q commit wireless
/etc/init.d/router-wifi enable 2>/dev/null
wifi up 2>/dev/null || true
exit 0

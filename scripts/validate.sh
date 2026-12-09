#!/bin/sh
# Static validation of the experimental AC-PHY image. No device access.
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
IMG=${IMG:-$HERE/serve/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx}
M=${M:-$HERE/serve/openwrt-bcm53xx-generic-asus_rt-ac68u.manifest}
TREE=${TREE:-$HERE/../openwrt-acphy}

echo "== size / hash"
stat -c '%s bytes' "$IMG"; sha256sum "$IMG"
if [ "$IMG" = "$HERE/serve/openwrt-bcm53xx-generic-asus_rt-ac68u-squashfs.trx" ] && [ -f "$HERE/serve/SHA256SUMS" ]; then
	(cd "$HERE/serve" && sha256sum -c SHA256SUMS)
fi

echo "== TRX / product id"
"$TREE/staging_dir/host/bin/otrx" check "$IMG"
tail -c 512 "$IMG" | grep -aq 'RT-AC68U' && echo "product id RT-AC68U" \
	|| { echo "product id missing"; exit 1; }

echo "== manifest"
for p in luci luci-ssl luci-app-firewall kmod-b43-next wpad-basic-mbedtls kmod-usb3; do
	grep -q "^$p " "$M" && echo "present $p" || { echo "MISSING $p"; exit 1; }
done

echo "== firmware files"
R=$TREE/build_dir/target-arm_cortex-a9_musl_eabi/linux-bcm53xx_generic/root.squashfs
unsquashfs -l "$R" 2>/dev/null | grep -E 'firmware/b43/(ucode42|ac1initvals42|ac1bsinitvals42)\.fw'
if unsquashfs -l "$R" 2>/dev/null | grep -Eq 'qr[0-9]+\.png'; then
	echo "baked QR PNG in rootfs"; exit 1
fi

echo "== AC-PHY symbols in b43-next.ko"
KO=$(find "$TREE/build_dir" -path '*/linux-bcm53xx_generic/b43-next-*/b43-next.ko' -print -quit 2>/dev/null)
[ -n "$KO" ] || { echo "b43-next.ko missing"; exit 1; }
nm "$KO" 2>/dev/null | grep -q 'b43_5ghz_acphy_chantable' && echo "AC-PHY tables present" || { echo "AC-PHY missing"; exit 1; }

echo "== source project page"
for stale in 'ac68u-admin' 'ac68u-change-me-now' 'OpenWrt 25.12'; do
	grep -q "$stale" "$HERE/files/www/router.html" && { echo "stale source page: $stale"; exit 1; }
done
for qr in files/www/qr0.png files/www/qr1.png; do
	[ ! -e "$HERE/$qr" ] || { echo "stale baked QR asset: $qr"; exit 1; }
done
grep -q 'qrencode' "$HERE/files/www/cgi-bin/router" || { echo "dynamic QR handler missing"; exit 1; }
grep -q '/cgi-bin/router?qr=' "$HERE/files/www/router.html" || { echo "page QR links missing"; exit 1; }
echo "source page has no baked credentials/25.12 label, no baked QR PNGs, and has dynamic QR"

echo "== shell syntax"
for f in $(find "$HERE/files" "$HERE/scripts" -type f); do
	case "$(head -c 2 "$f" 2>/dev/null)" in
		'#!') sh -n "$f" || { echo "syntax error: $f"; exit 1; } ;;
	esac
done
echo "shell syntax OK"

echo "== overlay behavior guards"
grep -q 'router-wifi.configured' "$HERE/files/etc/init.d/router-wifi" \
	|| { echo "router-wifi one-time setup marker missing"; exit 1; }
grep -q '/etc/init.d/tailscale disable' "$HERE/files/etc/uci-defaults/96-tailscale-off.sh" \
	|| { echo "stock tailscale service not disabled"; exit 1; }
grep -q 'lladdr' "$HERE/files/www/cgi-bin/router" \
	|| { echo "stat neighbour parsing without lladdr filter"; exit 1; }
grep -q 'default_radio\$n' "$HERE/files/www/cgi-bin/router" \
	|| { echo "QR handler not using named default_radioN"; exit 1; }

echo "== overlay secret scan"
if grep -rn 'ac68u-admin' "$HERE/files"; then
	echo "plaintext root password in overlay"; exit 1
fi
if grep -rn 'ac68u-change-me-now' "$HERE/files" \
	| grep -vE "^$HERE/files/(etc/config/wireless|etc/uci-defaults/95-wifi-on.sh|etc/uci-defaults/98-ap-mode.sh|usr/bin/router-wifi-ap):"; then
	echo "default PSK outside the documented default files"; exit 1
fi
echo "no plaintext root password; default PSK only in documented defaults"

echo "== CGI stub tests"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/bin"
cat > "$TMP/bin/ip" <<'EOF'
#!/bin/sh
case "$*" in
*neigh*)
	printf '%s\n' \
		'192.168.1.100 lladdr aa:bb:cc:dd:ee:ff REACHABLE' \
		'192.168.1.101 lladdr 11:22:33:44:55:66 STALE' \
		'192.168.1.102 FAILED' \
		'fe80::1 dev br-lan lladdr 66:77:88:99:aa:bb router'
	;;
*) exit 1 ;;
esac
EOF
cat > "$TMP/bin/uci" <<'EOF'
#!/bin/sh
[ "$1" = "-q" ] && shift
[ "$1" = "get" ] || exit 1
case "$2" in
wireless.default_radio0.ssid) printf '%s\n' "${T_SSID:-Test AP;,:}" ;;
wireless.default_radio0.key) printf '%s\n' "${T_KEY:-pass;,:\\word}" ;;
wireless.default_radio0.encryption) printf '%s\n' "${T_ENC:-psk2}" ;;
*) exit 1 ;;
esac
EOF
cat > "$TMP/bin/qrencode" <<'EOF'
#!/bin/sh
for last do :; done
printf '%s' "$last"
EOF
chmod +x "$TMP/bin/ip" "$TMP/bin/uci" "$TMP/bin/qrencode"

cgi() { PATH="$TMP/bin:$PATH" QUERY_STRING="$1" sh "$HERE/files/www/cgi-bin/router"; }
body() { cgi "$1" | tr -d '\r' | sed '1,/^$/d'; }

b=$(body stat)
printf '%s' "$b" | jq -e '.clients | length == 2' >/dev/null \
	|| { echo "stat clients count: $b"; exit 1; }
if printf '%s' "$b" | jq -e '.clients[] | select(.ip == .mac)' >/dev/null; then
	echo "stat client with ip == mac: $b"; exit 1
fi
if printf '%s' "$b" | jq -e '.clients[] | select(.ip | test("^[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+$") | not)' >/dev/null; then
	echo "stat client with non-IPv4 ip: $b"; exit 1
fi

qr() { body qr=0; }
expect() {
	case "$2" in
		*"$3"*) ;;
		*) echo "QR FAIL: $1 (payload: $2)"; exit 1 ;;
	esac
}
expect_not() {
	case "$2" in
		*"$3"*) echo "QR FAIL: $1 (payload: $2)"; exit 1 ;;
		*) ;;
	esac
}
p=$(T_ENC=psk2 qr)
expect 'psk2 uses WPA' "$p" 'WIFI:T:WPA;S:'
expect 'psk2 includes key' "$p" 'P:'
expect 'semicolon escaped' "$p" '\;'
expect 'colon escaped' "$p" '\:'
p=$(T_ENC=psk2+owe qr)
expect 'psk+owe maps to OWE' "$p" 'WIFI:T:OWE;S:'
expect_not 'OWE omits key' "$p" 'P:'
p=$(T_ENC=sae qr)
expect 'sae uses WPA' "$p" 'WIFI:T:WPA;S:'
p=$(T_ENC=none qr)
expect 'none uses nopass' "$p" 'WIFI:T:nopass;S:'
expect_not 'nopass omits key' "$p" 'P:'
echo "stat parsing and QR payloads OK"

echo "NOTE: source overlay is not compared with the staged TRX; rebuild after overlay changes"
echo "OK (static only; v1.6 boot verified separately, throughput unverified)"

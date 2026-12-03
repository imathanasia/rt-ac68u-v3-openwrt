#!/bin/sh
set -u

LAN_IP="192.168.1.1"
LAN_MASK="255.255.255.0"

uci -q set network.lan.proto='static'
uci -q set network.lan.ipaddr="$LAN_IP"
uci -q set network.lan.netmask="$LAN_MASK"
uci -q delete network.lan.gateway 2>/dev/null || true
uci -q delete network.lan.dns 2>/dev/null || true

uci -q set network.wan.proto='dhcp'
uci -q delete network.wan.ipaddr 2>/dev/null || true
uci -q delete network.wan.netmask 2>/dev/null || true
uci -q delete network.wan.gateway 2>/dev/null || true
uci -q delete network.wan.dns 2>/dev/null || true

uci -q set dhcp.lan.ignore='0'
uci -q delete dhcp.lan.dhcp_option 2>/dev/null || true
uci -q set dhcp.lan.start='100'
uci -q set dhcp.lan.limit='150'
uci -q set dhcp.lan.leasetime='12h'

uci -q delete dhcp.@dnsmasq[0].server 2>/dev/null || true
uci -q add_list dhcp.@dnsmasq[0].server='127.0.0.1#5353'
uci -q add_list dhcp.@dnsmasq[0].server='9.9.9.9'
uci -q set dhcp.@dnsmasq[0].noresolv='1'

uci -q set system.@system[0].hostname='ac68u'

uci commit network
uci commit dhcp
uci commit system

if [ ! -f /etc/router-wifi.conf ]; then
cat > /etc/router-wifi.conf <<EOC
SSID="AC68U-V3"
KEY="ac68u-change-me-now"
COUNTRY="PL"
CH_2G="1"
CH_5G="36"
HTMODE_5G="VHT80"
EOC
fi

logger -t router-image "router mode: LAN $LAN_IP/24, DHCP on, WAN DHCP, DNS via AdGuard"

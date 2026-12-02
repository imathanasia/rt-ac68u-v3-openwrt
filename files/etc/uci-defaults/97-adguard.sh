#!/bin/sh
mkdir -p /etc/adguardhome /var/lib/adguardhome
chown -R adguardhome:adguardhome /etc/adguardhome /var/lib/adguardhome 2>/dev/null
chmod 700 /etc/adguardhome
chmod 600 /etc/adguardhome/adguardhome.yaml 2>/dev/null

if [ -f /etc/init.d/adguardhome ]; then
	if grep -q '^config_file=' /etc/init.d/adguardhome; then
		sed -i 's|^config_file=.*|config_file=/etc/adguardhome/adguardhome.yaml|' /etc/init.d/adguardhome
	else
		sed -i "/^USE_PROCD=/a config_file=/etc/adguardhome/adguardhome.yaml" /etc/init.d/adguardhome
	fi
	/etc/init.d/adguardhome enable 2>/dev/null
fi

/etc/init.d/adguard-hl disable 2>/dev/null
/etc/init.d/adguard-hl stop 2>/dev/null
exit 0

#!/bin/sh
HASH='$6$ac68uv3x$SWnvjOmoS7XQpj3UkAsOyOmnJwhO.9XWetXSmtNmUU4LJ2JzgulInIacIeN.8i7QbdG5Lua1e6KyR/AKkhApx.'

if [ -f /etc/shadow ]; then
	sed -i "s|^root:[^:]*:|root:${HASH}:|" /etc/shadow
fi

logger -t router-image "root password set to 'ac68u-admin' - change it with 'passwd'"
exit 0

#!/bin/sh
# Generate vnstati images for the LAN interface.
# Interface is detected at runtime: br-lan on bridged boards, eth0/end0 otherwise.
IFACE=""
for i in br-lan eth0 end0 eth1; do
	[ -d "/sys/class/net/$i" ] && { IFACE="$i"; break; }
done
[ -z "$IFACE" ] && exit 0

OUT=/www/vnstati
mkdir -p "$OUT"
vnstati -s -i "$IFACE" -o "$OUT/br-lan_vnstat_s.png"
vnstati -5 -i "$IFACE" -o "$OUT/br-lan_vnstat_5.png"
vnstati -h -i "$IFACE" -o "$OUT/br-lan_vnstat_h.png"
vnstati -d -i "$IFACE" -o "$OUT/br-lan_vnstat_d.png"
vnstati -m -i "$IFACE" -o "$OUT/br-lan_vnstat_m.png"
vnstati -y -i "$IFACE" -o "$OUT/br-lan_vnstat_y.png"
vnstati -t -i "$IFACE" -o "$OUT/br-lan_vnstat_t.png"

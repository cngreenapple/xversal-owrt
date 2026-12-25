#!/bin/sh

exec > /root/setup.log 2>&1

# pkg_installed <name>: works on both opkg (<=24.10) and apk (25.12+)
pkg_installed() {
  if command -v apk >/dev/null 2>&1; then
    apk info -e "$1" >/dev/null 2>&1
  else
    opkg list-installed 2>/dev/null | grep -q "^$1 "
  fi
}

# dont remove!
echo "Installed Time: $(date '+%A, %d %B %Y %T')"
echo "###############################################"
echo "Processor: $(ubus call system board | grep '\"system\"' | sed 's/ \+/ /g' | awk -F'\"' '{print $4}')"
echo "Device Model: $(ubus call system board | grep '\"model\"' | sed 's/ \+/ /g' | awk -F'\"' '{print $4}')"
echo "Device Board: $(ubus call system board | grep '\"board_name\"' | sed 's/ \+/ /g' | awk -F'\"' '{print $4}')"
sed -i "s#_('Firmware Version'),(L.isObject(boardinfo.release)?boardinfo.release.description+' / ':'')+(luciversion||''),#_('Firmware Version'),(L.isObject(boardinfo.release)?boardinfo.release.description+' GitHub Actions [Ouc3kNF6]':''),#g" /www/luci-static/resources/view/status/include/10_system.js
if grep -q "ImmortalWrt" /etc/openwrt_release; then
  sed -i "s/\(DISTRIB_DESCRIPTION='ImmortalWrt [0-9]*\.[0-9]*\.[0-9]*\).*'/\1'/g" /etc/openwrt_release
  echo Branch version: "$(grep 'DISTRIB_DESCRIPTION=' /etc/openwrt_release | awk -F"'" '{print $2}')"
elif grep -q "OpenWrt" /etc/openwrt_release; then
  sed -i "s/\(DISTRIB_DESCRIPTION='OpenWrt [0-9]*\.[0-9]*\.[0-9]*\).*'/\1'/g" /etc/openwrt_release
  echo Branch version: "$(grep 'DISTRIB_DESCRIPTION=' /etc/openwrt_release | awk -F"'" '{print $2}')"
fi
echo "Tunnel Installed: $( (command -v apk >/dev/null 2>&1 && apk info 2>/dev/null || opkg list-installed 2>/dev/null) | grep -e luci-app-openclash -e luci-app-nikki -e luci-app-passwall | awk '{print $1}' | tr '\n' ' ')"
echo "###############################################"

# Set login root password
(echo "root"; sleep 1; echo "root") | passwd > /dev/null

# Set hostname and Timezone to Asia/Jakarta
echo "Setup NTP Server and Time Zone to Asia/Jakarta"
uci set system.@system[0].hostname='OpenWRT'
uci set system.@system[0].timezone='WIB-7'
uci set system.@system[0].zonename='Asia/Jakarta'
uci -q delete system.ntp.server
uci add_list system.ntp.server="pool.ntp.org"
uci add_list system.ntp.server="id.pool.ntp.org"
uci add_list system.ntp.server="time.google.com"
uci commit system

# configure wan interface
chmod +x /usr/lib/ModemManager/connection.d/10-report-down 2>/dev/null
echo "Setup WAN and LAN Interface"
uci set network.lan.ipaddr="192.168.1.1"

# Detect if a cellular modem (USB-PPP / QMI / MBIM) is present.
# Only force wan=modemmanager when one is found; otherwise leave the
# distribution default (eth1 / dhcp) so LAN never loses its IP.
modem_present="0"
if command -v mmcli >/dev/null 2>&1 && mmcli -L 2>/dev/null | grep -qE '/org/freedesktop/ModemManager[0-9]+/Modem/[0-9]+'; then
    modem_present="1"
elif lsusb 2>/dev/null | grep -qiE 'Qualcomm|Huawei|ZTE|Sierra|MEIG|Fibocom|Quectel|Netprisma'; then
    modem_present="1"
fi
if [ "$modem_present" = "1" ]; then
    echo "Cellular modem detected — configuring wan=modemmanager"
    uci set network.wan=interface
    uci set network.wan.proto='modemmanager'
    uci set network.wan.apn='internet'
    uci set network.wan.auth='none'
    uci set network.wan.iptype='ipv4'
    uci -q delete network.wan.device
else
    echo "No cellular modem — keeping default wan (eth1 dhcp)"
    uci -q delete network.wan
fi

# Add secondary modem interfaces only when the physical devices exist
for i in 1 2; do
    if [ -d "/sys/class/net/eth$i" ]; then
        uci set network.modem_$i=interface
        uci set network.modem_$i.proto='dhcp'
        uci set network.modem_$i.device="eth$i"
    fi
done

# Default LAN to eth0 (bridge) for every board; the stock 99-default_network
# already creates the lan=eth0 interface, we just make sure the ipaddr is set
uci set network.lan.proto='static'
uci set network.lan.ipaddr='192.168.1.1'
uci set network.lan.netmask='255.255.255.0'
# If lan has no device/ifname (fresh config or unusual board), bind the first
# available ethernet port so the interface can actually come up.
if [ -z "$(uci -q get network.lan.device)" ] && [ -z "$(uci -q get network.lan.ifname)" ]; then
    lan_dev=""
    for d in eth0 eth1 end0; do
        [ -d "/sys/class/net/$d" ] && { lan_dev="$d"; break; }
    done
    [ -n "$lan_dev" ] && { echo "Binding lan to $lan_dev"; uci set network.lan.device="$lan_dev"; }
fi
uci commit network

# firewall zone: add modem_a / modem_b only if they were created
fw_net='wan'
[ -n "$(uci show network.modem_a 2>/dev/null)" ] && fw_net="$fw_net modem_a"
[ -n "$(uci show network.modem_b 2>/dev/null)" ] && fw_net="$fw_net modem_b"
if uci -q get firewall.@zone[1] >/dev/null; then
    uci set firewall.@zone[1].network="$fw_net"
    uci commit firewall
fi

# Reload network and ensure LAN gets its IP
echo "Applying network configuration..."
network reload 2>/dev/null || true
sleep 2
if ! uci -q get network.lan.ipaddr >/dev/null; then
    echo "LAN ipaddr missing, re-applying..."
    uci set network.lan.proto='static'
    uci set network.lan.ipaddr='192.168.1.1'
    uci set network.lan.netmask='255.255.255.0'
    uci commit network
    network reload 2>/dev/null || true
fi
if [ -z "$(ip -4 addr show 192.168.1.1 2>/dev/null | grep 192.168.1.1)" ]; then
    echo "192.168.1.1 not on any interface, forcing ifup on lan..."
    ifup lan 2>/dev/null || true
    sleep 1
fi
echo "LAN IP: $(ip -4 addr show 2>/dev/null | grep -oE '192\.168\.1\.1/[0-9]+' | head -1 || echo 'NOT ASSIGNED')"

# configure ipv6 (only if dhcp.lan exists — armsr/x86 default has it, some targets may not)
if uci -q get dhcp.lan >/dev/null; then
  uci -q delete dhcp.lan.dhcpv6
  uci -q delete dhcp.lan.ra
  uci -q delete dhcp.lan.ndp
  uci commit dhcp
fi

# configure WLAN
if uci -q get wireless.@wifi-device[0] >/dev/null; then
echo "Setup Wireless if available"
uci set wireless.@wifi-device[0].disabled='0'
uci set wireless.@wifi-iface[0].disabled='0'
uci set wireless.@wifi-iface[0].encryption='psk2'
uci set wireless.@wifi-iface[0].key='openwrt2024'
uci set wireless.@wifi-device[0].country='ID'
if grep -q "Raspberry Pi 4\|Raspberry Pi 3" /proc/cpuinfo; then
  uci set wireless.@wifi-iface[0].ssid='OpenWRT_5GHz'
  uci set wireless.@wifi-device[0].channel='149'
  uci set wireless.radio0.htmode='HT40'
  uci set wireless.radio0.band='5g'
else
  uci set wireless.@wifi-iface[0].ssid='OpenWRT'
  uci set wireless.@wifi-device[0].channel='1'
  uci set wireless.@wifi-device[0].band='2g'
fi
uci commit wireless
wifi reload && wifi up
else
echo "No wireless config present, skipping WLAN setup."
fi
if iw dev | grep -q Interface; then
  if grep -q "Raspberry Pi 4\|Raspberry Pi 3" /proc/cpuinfo; then
    if ! grep -q "wifi up" /etc/rc.local; then
      sed -i '/exit 0/i # remove if you dont use wireless' /etc/rc.local
      sed -i '/exit 0/i sleep 10 && wifi up' /etc/rc.local
    fi
    if ! grep -q "wifi up" /etc/crontabs/root; then
      echo "# remove if you dont use wireless" >> /etc/crontabs/root
      echo "0 */12 * * * wifi down && sleep 5 && wifi up" >> /etc/crontabs/root
      service cron restart
    fi
  fi
else
  echo "No wireless device detected."
fi

# custom repo and Disable opkg signature check
echo "Setup custom repo using MyOPKG Repo"
# ponytail: 25.12 uses apk; third-party feeds (lrdrdn/kiddin9) still ship .ipk, which apk cannot use.
# Skip custom repo on 25.12 to avoid a broken feed. Add apk repos only when a .adb feed is validated.
if grep -qE '^VERSION_ID="25' /etc/os-release; then
  echo "OpenWrt 25.12+ (apk): skipping custom .ipk repo, unsupported by apk."
elif grep -qE '^VERSION_ID="21' /etc/os-release; then
  sed -i 's/option check_signature/# option check_signature/g' /etc/opkg.conf
  echo "src/gz custom_generic https://raw.githubusercontent.com/lrdrdn/my-opkg-repo/21.02/generic" >> /etc/opkg/customfeeds.conf
  echo "src/gz custom_arch https://raw.githubusercontent.com/lrdrdn/my-opkg-repo/21.02/$(grep "OPENWRT_ARCH" /etc/os-release | awk -F '"' '{print $2}')" >> /etc/opkg/customfeeds.conf
else
  sed -i 's/option check_signature/# option check_signature/g' /etc/opkg.conf
  echo "src/gz custom_generic https://raw.githubusercontent.com/lrdrdn/my-opkg-repo/main/generic" >> /etc/opkg/customfeeds.conf
  echo "src/gz custom_arch https://raw.githubusercontent.com/lrdrdn/my-opkg-repo/main/$(grep "OPENWRT_ARCH" /etc/os-release | awk -F '"' '{print $2}')" >> /etc/opkg/customfeeds.conf
fi

# setting firewall for samba4
echo "Setup SAMBA4 firewall"
uci -q delete firewall.samba_nsds_nt
uci set firewall.samba_nsds_nt="rule"
uci set firewall.samba_nsds_nt.name="NoTrack-Samba/NS/DS"
uci set firewall.samba_nsds_nt.src="lan"
uci set firewall.samba_nsds_nt.dest="lan"
uci set firewall.samba_nsds_nt.dest_port="137-138"
uci set firewall.samba_nsds_nt.proto="udp"
uci set firewall.samba_nsds_nt.target="NOTRACK"
uci -q delete firewall.samba_ss_nt
uci set firewall.samba_ss_nt="rule"
uci set firewall.samba_ss_nt.name="NoTrack-Samba/SS"
uci set firewall.samba_ss_nt.src="lan"
uci set firewall.samba_ss_nt.dest="lan"
uci set firewall.samba_ss_nt.dest_port="139"
uci set firewall.samba_ss_nt.proto="tcp"
uci set firewall.samba_ss_nt.target="NOTRACK"
uci -q delete firewall.samba_smb_nt
uci set firewall.samba_smb_nt="rule"
uci set firewall.samba_smb_nt.name="NoTrack-Samba/SMB"
uci set firewall.samba_smb_nt.src="lan"
uci set firewall.samba_smb_nt.dest="lan"
uci set firewall.samba_smb_nt.dest_port="445"
uci set firewall.samba_smb_nt.proto="tcp"
uci set firewall.samba_smb_nt.target="NOTRACK"
uci commit firewall

# set argon as default theme.
# Argon is vendored into files/ (v2.3.2 lua templates + css/js/icon/fonts), so it
# works on 25.12 where the package is unavailable. Only enable when the footer
# template exists, otherwise LuCI crashes with
# "Failed to load template 'themes/argon/footer'".
echo "Setup Default Theme"
if [ -f /usr/lib/lua/luci/view/themes/argon/footer.htm ]; then
  uci set luci.themes.Argon='/luci-static/argon'
  uci set luci.main.mediaurlbase='/luci-static/argon'
  uci commit luci
  echo "Argon theme set as default."
else
  echo "Argon theme unavailable, resetting to default theme."
  uci -q delete luci.main.mediaurlbase
  uci commit luci
fi
chmod +x /usr/libexec/argon/online_wallpaper 2>/dev/null

echo "Setup misc settings"
# remove login password required when accessing terminal
uci set ttyd.@ttyd[0].command='/bin/bash --login'
uci commit ttyd

# remove huawei me909s usb-modeswitch
sed -i -e '/12d1:15c1/,+5d' /etc/usb-mode.json

# remove dw5821e usb-modeswitch
sed -i -e '/413c:81d7/,+5d' /etc/usb-mode.json

# Disable /etc/config/xmm-modem
uci set xmm-modem.@xmm-modem[0].enable='0'
uci commit

# setup nlbwmon database dir
uci set nlbwmon.@nlbwmon[0].database_directory='/etc/nlbwmon'
uci set nlbwmon.@nlbwmon[0].commit_interval='3h'
uci set nlbwmon.@nlbwmon[0].refresh_interval='60s'
uci commit nlbwmon
bash /etc/init.d/nlbwmon restart

# setup auto vnstat database backup
sed -i 's/;DatabaseDir "\/var\/lib\/vnstat"/DatabaseDir "\/etc\/vnstat"/' /etc/vnstat.conf
mkdir -p /etc/vnstat
chmod +x /etc/init.d/vnstat_backup
bash /etc/init.d/vnstat_backup enable
chmod +x /www/vnstati/vnstati.sh

# vnstat: track the real LAN interface (br-lan on bridged boards, eth0/end0 otherwise)
vn_iface=""
for i in br-lan eth0 end0 eth1; do
  [ -d "/sys/class/net/$i" ] && { vn_iface="$i"; break; }
done
if [ -n "$vn_iface" ]; then
  uci -q delete vnstat.@vnstat[0].interface
  uci add_list vnstat.@vnstat[0].interface="$vn_iface"
  uci commit vnstat
  [ -x /etc/init.d/vnstat ] && /etc/init.d/vnstat enable && /etc/init.d/vnstat restart
  /www/vnstati/vnstati.sh >/dev/null 2>&1
fi

# netdata (netmon page iframe target)
[ -x /etc/init.d/netdata ] && /etc/init.d/netdata enable && /etc/init.d/netdata restart

# tinyfm: apk postinst may not unpack the web root; do it here as a safety net
if [ -f /www/tinyfm/index.tgz ]; then
  mkdir -p /www/tinyfm
  tar -C /www/tinyfm -xzf /www/tinyfm/index.tgz
  rm -f /www/tinyfm/index.tgz
fi
[ -d /www/tinyfm ] && [ ! -e /www/tinyfm/rootfs ] && ln -s / /www/tinyfm/rootfs
[ -d /www/tinyfm ] && [ ! -e /www/tinyfm/openclash ] && ln -s /etc/openclash /www/tinyfm/openclash
# raise php upload limits for the file manager
if [ -f /etc/php.ini ]; then
  sed -Ei "s|^(memory_limit) *=.*$|\1 = 16M|; s|^(post_max_size) *=.*$|\1 = 5G|; s|^(upload_max_filesize) *=.*$|\1 = 2G|; s|^(max_file_uploads) *=.*$|\1 = 200|" /etc/php.ini
fi

# adjusting app catagory
sed -i 's/services/nas/g' /usr/lib/lua/luci/controller/aria2.lua 2>/dev/null || sed -i 's/services/nas/g' /usr/share/luci/menu.d/luci-app-aria2.json
sed -i 's/services/nas/g' /usr/share/luci/menu.d/luci-app-samba4.json
sed -i 's/services/nas/g' /usr/share/luci/menu.d/luci-app-hd-idle.json
sed -i 's/services/modem/g' /usr/share/luci/menu.d/luci-app-lite-watchdog.json

# setup misc settings
sed -i 's/\[ -f \/etc\/banner \] && cat \/etc\/banner/#&/' /etc/profile
sed -i 's/\[ -n "$FAILSAFE" \] && cat \/etc\/banner.failsafe/& || \/usr\/bin\/neofetch/' /etc/profile
chmod +x /root/fix-tinyfm.sh && bash /root/fix-tinyfm.sh
chmod +x /root/install2.sh && bash /root/install2.sh
chmod +x /sbin/sync_time.sh
chmod +x /sbin/free.sh
chmod +x /usr/bin/neofetch
chmod +x /usr/bin/clock
chmod +x /usr/bin/openclash.sh
chmod +x /usr/bin/cek_sms.sh
chmod +x /usr/bin/mount_hdd


# configurating openclash
if pkg_installed luci-app-openclash; then
  echo "Openclash Detected!"
  echo "Start Patch YACD and Openclash Core"
  if [ -d "/usr/share/openclash/ui/yacd.new" ]; then
    echo "Configuring YACD..."
    if mv /usr/share/openclash/ui/yacd /usr/share/openclash/ui/yacd.old; then
      mv /usr/share/openclash/ui/yacd.new /usr/share/openclash/ui/yacd
    fi
  fi
  echo "Configuring Core..."
  chmod +x /etc/openclash/core/clash
  chmod +x /etc/openclash/core/clash_tun
  chmod +x /etc/openclash/core/clash_meta
  chmod +x /usr/bin/patchoc.sh
  echo "Patching Openclash Overview"
  bash /usr/bin/patchoc.sh
  sed -i '/exit 0/i #/usr/bin/patchoc.sh' /etc/rc.local
  echo "YACD and Core setup complete!"
else
  echo "No Openclash Detected."
  uci delete internet-detector.Openclash
  uci commit internet-detector
  service internet-detector restart
fi

# configurating nikki
if pkg_installed luci-app-nikki; then
  chmod +x /etc/nikki/run/core/mihomo 2>/dev/null
fi

# configurating qtun (zivpn client)
if pkg_installed luci-app-qtun; then
  echo "qtun (zivpn) detected, ensuring service enabled"
  /etc/init.d/luci-app-qtun enable 2>/dev/null || true
fi

# adding new line for enable i2c oled display
if grep -q "Raspberry Pi 4\|Raspberry Pi 3" /proc/cpuinfo; then
  echo -e "\ndtparam=i2c1=on\ndtparam=spi=on\ndtparam=i2s=on" >> /boot/config.txt
fi

if [ -f /etc/profile.d/30-sysinfo.sh ]; then
    mv /etc/profile.d/30-sysinfo.sh /etc/profile.d/30-sysinfo.sh.bak
    echo "File 30-sysinfo.sh telah diganti menjadi 30-sysinfo.sh.bak."
else
    echo "File 30-sysinfo.sh tidak ditemukan."
fi


# enable adguardhome
chmod +x /usr/bin/adguardhome
#bash /usr/bin/adguardhome enable_agh

echo "All first boot setup complete!"

exit 0

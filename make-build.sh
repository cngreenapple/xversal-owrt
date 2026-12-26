#!/bin/bash

# Profile info
make info

# Main configuration name
PROFILE=""
PACKAGES=""

# Modem and UsbLAN Driver
PACKAGES+=" kmod-usb-net-rtl8150 kmod-usb-net-rtl8152 kmod-usb-net-asix kmod-usb-net-asix-ax88179"
PACKAGES+=" kmod-mii kmod-usb-net kmod-usb-wdm kmod-usb-net-qmi-wwan uqmi luci-proto-qmi \
kmod-usb-net-cdc-ether kmod-usb-serial-option kmod-usb-serial kmod-usb-serial-wwan qmi-utils kmod-nvme \
kmod-usb-serial-qualcomm kmod-usb-acm kmod-usb-net-cdc-ncm kmod-usb-net-cdc-mbim umbim \
modemmanager luci-proto-modemmanager libmbim libqmi usbutils luci-proto-mbim luci-proto-ncm \
kmod-usb-net-huawei-cdc-ncm kmod-usb-net-cdc-ether kmod-usb-net-rndis kmod-usb-net-sierrawireless kmod-usb-ohci kmod-usb-serial-sierrawireless \
kmod-usb-uhci kmod-usb2 kmod-usb-ehci kmod-usb-net-ipheth usbmuxd libusbmuxd-utils libimobiledevice-utils usb-modeswitch kmod-nls-utf8 mbim-utils xmm-modem \
kmod-phy-broadcom kmod-phylib-broadcom kmod-tg3"

# Modem Tools
# PACKAGES+=" modeminfo luci-app-modeminfo atinout modemband luci-app-modemband luci-app-mmconfig sms-tool luci-app-sms-tool-js luci-app-lite-watchdog luci-app-3ginfo-lite picocom minicom"

# Tunnel option
OPENCLASH_FW3="coreutils-nohup bash iptables dnsmasq-full curl ca-certificates ipset ip-full iptables-mod-tproxy iptables-mod-extra libcap libcap-bin ruby ruby-yaml kmod-tun unzip luci-compat luci luci-base luci-app-openclash"
OPENCLASH_FW4="coreutils-nohup bash dnsmasq-full curl ca-certificates ipset ip-full libcap libcap-bin ruby ruby-yaml kmod-tun kmod-inet-diag unzip kmod-nft-tproxy luci-compat luci luci-base luci-app-openclash"
NIKKI="nikki luci-app-nikki mihomo-meta yq kmod-inet-diag kmod-nft-socket kmod-nft-tproxy kmod-tun kmod-dummy ca-bundle curl ip-full"
PASSWALL="chinadns-ng resolveip dns2socks dns2tcp ipt2socks microsocks tcping xray-core xray-plugin luci-app-passwall"
QTUN="luci-app-qtun"
FUSIONTUNX="fusiontunx luci-app-fusiontunx"
CLASHOO="clashoo luci-app-clashoo"
PASSWALLSSH="passwall-ssh"
NEKO="luci-app-neko"
OC_SET="$([ "$(echo "$BRANCH" | cut -d'.' -f1)" == "21" ] && echo "$OPENCLASH_FW3" || echo "$OPENCLASH_FW4")"
if [ "$2" == "openclash" ]; then
    PACKAGES+=" $OC_SET"
elif [ "$2" == "nikki" ]; then
    PACKAGES+=" $NIKKI"
elif [ "$2" == "passwall" ]; then
    PACKAGES+=" $PASSWALL"
elif [ "$2" == "qtun" ]; then
    PACKAGES+=" $QTUN"
elif [ "$2" == "fusiontunx" ]; then
    PACKAGES+=" $FUSIONTUNX"
elif [ "$2" == "clashoo" ]; then
    PACKAGES+=" $CLASHOO"
elif [ "$2" == "passwallssh" ]; then
    PACKAGES+=" $PASSWALLSSH"
elif [ "$2" == "neko" ]; then
    PACKAGES+=" $NEKO"
elif [ "$2" == "nikki-openclash" ]; then
    PACKAGES+=" $OC_SET $NIKKI"
elif [ "$2" == "openclash-passwall" ]; then
    PACKAGES+=" $OC_SET $PASSWALL"
elif [ "$2" == "nikki-passwall" ]; then
    PACKAGES+=" $NIKKI $PASSWALL"
elif [ "$2" == "openclash-passwall-nikki" ]; then
    PACKAGES+=" $OC_SET $NIKKI $PASSWALL"
elif [ "$2" == "openclash-qtun" ]; then
    PACKAGES+=" $OC_SET $QTUN"
elif [ "$2" == "nikki-qtun" ]; then
    PACKAGES+=" $NIKKI $QTUN"
elif [ "$2" == "openclash-fusiontunx" ]; then
    PACKAGES+=" $OC_SET $FUSIONTUNX"
elif [ "$2" == "nikki-fusiontunx" ]; then
    PACKAGES+=" $NIKKI $FUSIONTUNX"
elif [ "$2" == "clashoo-passwall" ]; then
    PACKAGES+=" $CLASHOO $PASSWALL"
elif [ "$2" == "openclash-clashoo" ]; then
    PACKAGES+=" $OC_SET $CLASHOO"
elif [ "$2" == "openclash-passwallssh" ]; then
    PACKAGES+=" $OC_SET $PASSWALLSSH"
elif [ "$2" == "nikki-passwallssh" ]; then
    PACKAGES+=" $NIKKI $PASSWALLSSH"
fi

# 
# PACKAGES+=" mihomo luci-app-mihomo"
# PACKAGES+=" nikki luci-app-nikki yq"
# luci-app-passwall2
# Adguardhome
# PACKAGES+=" luci-app-adguardhome ca-certificates ca-bundle tar unzip bind-tools"

# Tailscale
PACKAGES+=" tailscale luci-app-tailscale"

# NAS and Hard disk tools
PACKAGES+=" luci-app-diskman luci-app-disks-info kmod-usb-storage kmod-usb-storage-uas ntfs-3g"
# PACKAGES+=" samba4-server luci-app-samba4 aria2 ariang luci-app-aria2 luci-app-tinyfm"

# Docker
# PACKAGES+=" docker docker-compose dockerd luci-app-dockerman"

# Bandwidth And Network Monitoring
PACKAGES+=" internet-detector luci-app-internet-detector internet-detector-mod-modem-restart"
# PACKAGES+=" nlbwmon luci-app-nlbwmon"
# luci-app-vnstat2

# Modem tools
PACKAGES+=" luci-app-lite-watchdog luci-app-5gmodem"

# Speedtest
PACKAGES+=" ookla-speedtest"
# PACKAGES+=" librespeed-go python3-speedtest-cli iperf3 luci-app-netspeedtest"

# Base64 Encode Decode
# PACKAGES+=" luci-app-base64"

# Extra LuCI apps
PACKAGES+=" luci-app-ttl luci-app-ipinfo luci-app-eqosplus luci-app-poweroffdevice"

# Extra themes
PACKAGES+=" luci-theme-luxe luci-theme-footstrap"

# eqosplus deps (nftables provided by nftables-json/nojson)
PACKAGES+=" tc-tiny bc"

# Argon Theme
# The theme itself is vendored into files/ (v2.3.2 lua templates + css/js/icon/fonts)
# and luci-app-argon-config v0.9 lua CBI is vendored too, so both upstream packages
# are excluded below. luci-compat provides the Lua CBI/controller runtime they need,
# luci-lib-ipkg provides luci.model.ipkg (used by argon-config.lua).
PACKAGES+=" luci-compat luci-lib-ipkg"

# Alpha Theme
PACKAGES+=" luci-theme-alpha luci-app-alpha-config"

# Rakitan Manager
# PACKAGES+=" python3 python3-pip luci-app-rakitanmanager"

# Dashboard
# PACKAGES+=" quickstart luci-app-quickstart"

# PHP8
PACKAGES+=" libc php8 php8-cgi php8-fastcgi php8-fpm php8-mod-session php8-mod-ctype php8-mod-fileinfo php8-mod-zip php8-mod-iconv php8-mod-mbstring coreutils-stat zoneinfo-asia"

# Misc and some custom .ipk files
misc=""
if [ "${RELEASE_BRANCH%:*}" == "openwrt" ]; then
    misc+=" luci-app-temp-status luci-app-cpu-status-mini"
elif [ "${RELEASE_BRANCH%:*}" == "immortalwrt" ]; then
    misc+=" "
fi

if [ "$(echo "$BRANCH" | cut -d'.' -f1)" == "21" ]; then
    misc+=" iptables-mod-ipopt"
else
    misc+=" "
fi

if [ "$1" == "rpi-4" ]; then
    misc+=" kmod-i2c-bcm2835 i2c-tools kmod-i2c-core kmod-i2c-gpio luci-app-oled"
elif [ "$ARCH_2" == "x86_64" ]; then
    misc+=" kmod-iwlwifi iw-full pciutils"
fi

if [ "$TYPE" == "AMLOGIC" ]; then
    PACKAGES+=" luci-app-amlogic ath9k-htc-firmware btrfs-progs hostapd hostapd-utils kmod-ath kmod-ath9k kmod-ath9k-common kmod-ath9k-htc kmod-cfg80211 kmod-crypto-acompress kmod-crypto-crc32c kmod-crypto-hash kmod-fs-btrfs kmod-mac80211 wireless-tools wpa-cli wpa-supplicant"
    EXCLUDED+=" -procd-ujail"
fi

PACKAGES+=" $misc zram-swap adb parted losetup resize2fs luci luci-ssl block-mount luci-app-poweroff luci-app-log-viewer luci-app-ramfree htop bash curl wget-ssl tar unzip unrar gzip jq luci-app-ttyd nano httping screen openssh-sftp-server luci-app-tinyfm netdata vnstat2 vnstati2 luci-app-vnstat2"

# QModem (AT command tools for 5G/LTE modems) — armv6/armv7/386 unsupported
if [ "$ARCH_1" != "armv6" ] && [ "$ARCH_1" != "armv7" ] && [ "$ARCH_1" != "386" ]; then
    PACKAGES+=" ubus-at-daemon sms-tool_q ndisc6 quectel-CM-5G-M qmodem tom_modem sms-forwarder-next luci-app-qmodem-next"
fi

# ATC (AT command protocol) — fm350 only on 23.05/24.10
PACKAGES+=" luci-proto-atc atc-fib-l8x0_gl"
if [ "$(echo "$BRANCH" | cut -d'.' -f1)" == "23" ] || [ "$(echo "$BRANCH" | cut -d'.' -f1)" == "24" ]; then
    PACKAGES+=" atc-fib-fm350_gl"
fi

# Exclude package (must use - before packages name)
EXCLUDED=""
if [ "${RELEASE_BRANCH%:*}" == "openwrt" ]; then
    EXCLUDED+=" -dnsmasq"
elif [ "${RELEASE_BRANCH%:*}" == "immortalwrt" ]; then
    EXCLUDED+=" -dnsmasq -automount -libustream-openssl -default-settings-chn -luci-i18n-base-zh-cn"
    if [ "$ARCH_2" == "x86_64" ]; then
      EXCLUDED+=" -kmod-usb-net-rtl8152-vendor"
    fi
fi

# Argon theme is vendored into files/ (v2.3.2 lua templates + css/js/icon/fonts),
# so the upstream package is excluded on every branch: v3.x ships ucode .ut
# templates that would conflict with the vendored lua .htm templates.
EXCLUDED+=" -luci-theme-argon -luci-app-argon-config"

# 21.02 ships php7 only; luci-app-tinyfm requires php8
if [ "$(echo "$BRANCH" | cut -d'.' -f1)" == "21" ]; then
    EXCLUDED+=" -luci-app-tinyfm"
    # 21.02 feed lacks luci-lua-runtime / nftables / sms-tool / comgt / tailscale luci app
    EXCLUDED+=" -luci-app-ttl -luci-app-eqosplus -luci-app-5gmodem -luci-app-diskman -luci-app-disks-info"
    EXCLUDED+=" -internet-detector -luci-app-internet-detector -internet-detector-mod-modem-restart"
    EXCLUDED+=" -luci-app-tailscale -luci-app-lite-watchdog -luci-app-ipinfo -luci-app-poweroffdevice"
    EXCLUDED+=" -luci-theme-luxe -luci-theme-footstrap -ookla-speedtest"
    EXCLUDED+=" -luci-proto-atc -atc-fib-l8x0_gl -atc-fib-fm350_gl"
    EXCLUDED+=" -ubus-at-daemon -sms-tool_q -ndisc6 -quectel-CM-5G-M -qmodem -tom_modem -sms-forwarder-next -luci-app-qmodem-next"
fi

# OpenWrt 25.12+ uses apk; exclude packages with no apk source in 25.12 feeds
if [ "$(echo "$BRANCH" | cut -d'.' -f1)" == "25" ]; then
    # common to both bases: no apk package available
    EXCLUDED+=" -uqmi -umbim -xmm-modem -luci-app-poweroff -luci-app-log-viewer -luci-app-temp-status -luci-app-cpu-status-mini -chinadns-ng -dns2socks -dns2tcp -ipt2socks -tcping -xray-plugin"
    # ipk-only third-party feeds (fantastic-packages 24.10)
    EXCLUDED+=" -luci-app-diskman -luci-app-disks-info -internet-detector -luci-app-internet-detector -internet-detector-mod-modem-restart"
    # ookla-speedtest apk from kwrt-packages is unreadable by apk-tools 3.0.5
    # ("package mentioned in index not found"); no ookla apk in official 25.12 feeds
    EXCLUDED+=" -ookla-speedtest"
    # asvow luci-app-tailscale apk overwrites etc/config/tailscale owned by the
    # official tailscale package; 25.12 feeds ship luci-app-tailscale-community instead
    EXCLUDED+=" -luci-app-tailscale"
    PACKAGES+=" luci-app-tailscale-community"
    if [ "${RELEASE_BRANCH%:*}" == "openwrt" ]; then
        # openwrt 25.12 official feed lacks these (immortalwrt 25.12 has them)
        EXCLUDED+=" -luci-app-ramfree -luci-app-oled"
    fi
fi

# Custom Files
FILES="files"

# Disable service
DISABLED_SERVICES="AdGuardHome"

# Start build firmware
make image PROFILE="$1" PACKAGES="$PACKAGES $EXCLUDED" FILES="$FILES" DISABLED_SERVICES="$DISABLED_SERVICES"

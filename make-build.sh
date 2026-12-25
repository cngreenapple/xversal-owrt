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
if [ "$2" == "openclash" ]; then
    PACKAGES+=" $([ "$(echo "$BRANCH" | cut -d'.' -f1)" == "21" ] && echo "$OPENCLASH_FW3" || echo "$OPENCLASH_FW4")"
elif [ "$2" == "nikki" ]; then
    PACKAGES+=" $NIKKI"
elif [ "$2" == "passwall" ]; then
    PACKAGES+=" $PASSWALL"
elif [ "$2" == "nikki-openclash" ]; then
    PACKAGES+=" $([ "$(echo "$BRANCH" | cut -d'.' -f1)" == "21" ] && echo "$OPENCLASH_FW3" || echo "$OPENCLASH_FW4") $NIKKI"
elif [ "$2" == "openclash-passwall" ]; then
    PACKAGES+=" $([ "$(echo "$BRANCH" | cut -d'.' -f1)" == "21" ] && echo "$OPENCLASH_FW3" || echo "$OPENCLASH_FW4") $PASSWALL"
elif [ "$2" == "nikki-passwall" ]; then
    PACKAGES+=" $NIKKI $PASSWALL"
elif [ "$2" == "openclash-passwall-nikki" ]; then
    PACKAGES+=" $([ "$(echo "$BRANCH" | cut -d'.' -f1)" == "21" ] && echo "$OPENCLASH_FW3" || echo "$OPENCLASH_FW4") $NIKKI $PASSWALL"
fi

# 
# PACKAGES+=" mihomo luci-app-mihomo"
# PACKAGES+=" nikki luci-app-nikki yq"
# luci-app-passwall2
# Adguardhome
# PACKAGES+=" luci-app-adguardhome ca-certificates ca-bundle tar unzip bind-tools"
# PACKAGES+=" tailscale luci-app-tailscale"

# NAS and Hard disk tools
# PACKAGES+=" luci-app-diskman luci-app-hd-idle luci-app-disks-info smartmontools kmod-usb-storage kmod-usb-storage-uas ntfs-3g"
# PACKAGES+=" samba4-server luci-app-samba4 aria2 ariang luci-app-aria2 luci-app-tinyfm"

# Docker
# PACKAGES+=" docker docker-compose dockerd luci-app-dockerman"

# Bandwidth And Network Monitoring
# PACKAGES+=" internet-detector luci-app-internet-detector internet-detector-mod-modem-restart nlbwmon luci-app-nlbwmon vnstat2 vnstati2 luci-app-netmonitor"
# luci-app-vnstat2

# Speedtest
# PACKAGES+=" librespeed-go python3-speedtest-cli iperf3 luci-app-netspeedtest"

# Base64 Encode Decode
# PACKAGES+=" luci-app-base64"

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

PACKAGES+=" $misc zram-swap adb parted losetup resize2fs luci luci-ssl block-mount luci-app-poweroff luci-app-log-viewer luci-app-ramfree htop bash curl wget-ssl tar unzip unrar gzip jq luci-app-ttyd nano httping screen openssh-sftp-server luci-app-qtun luci-app-tinyfm netdata vnstat2 vnstati2 luci-app-vnstat2"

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
fi

# OpenWrt 25.12+ uses apk; exclude packages with no apk source in 25.12 feeds
if [ "$(echo "$BRANCH" | cut -d'.' -f1)" == "25" ]; then
    # common to both bases: no apk package available
    EXCLUDED+=" -uqmi -umbim -xmm-modem -luci-app-poweroff -luci-app-log-viewer -luci-app-temp-status -luci-app-cpu-status-mini -chinadns-ng -dns2socks -dns2tcp -ipt2socks -tcping -xray-plugin -luci-app-qtun"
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

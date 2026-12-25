#!/bin/bash
# This script for custom download the latest packages version from snapshots/stable repo's url and github releases.
# Put file name and url base.

# OpenWrt 25.12+ uses apk (.apk); 24.10 and older use opkg (.ipk).
# Package sources below are split into files1_ipk / files1_apk accordingly.
CURMAJOR="$(echo "$BRANCH" | cut -d'.' -f1)"
if [ "$CURMAJOR" == "25" ]; then PKG_EXT="apk"; else PKG_EXT="ipk"; fi

# Download packages from official snapshots, stable repo's urls and custom repo's.
{
files1_ipk=(
    "luci-proto-modemmanager|https://downloads.openwrt.org/releases/$(echo "$BRANCH" | cut -d'.' -f1-2)/packages/$ARCH_3/luci"
    "luci-proto-mbim|https://downloads.openwrt.org/releases/$(echo "$BRANCH" | cut -d'.' -f1-2)/packages/$ARCH_3/luci"
    "modemmanager|https://downloads.openwrt.org/releases/$(echo "$BRANCH" | cut -d'.' -f1-2)/packages/$ARCH_3/packages"
    "libmbim|https://downloads.openwrt.org/releases/$(echo "$BRANCH" | cut -d'.' -f1-2)/packages/$ARCH_3/packages"
    "libqmi|https://downloads.openwrt.org/releases/$(echo "$BRANCH" | cut -d'.' -f1-2)/packages/$ARCH_3/packages"
    "dns2tcp|https://downloads.immortalwrt.org/releases/24.10.7/packages/$ARCH_3/packages"
    "luci-app-ramfree|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
    "nikki|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
    "luci-app-nikki|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
    "luci-app-argon-config|https://downloads.immortalwrt.org/releases/packages-24.10/$ARCH_3/luci"
    "luci-theme-argon|https://downloads.immortalwrt.org/releases/packages-24.10/$ARCH_3/luci"
    "sms-tool|https://downloads.openwrt.org/releases/$(echo "$BRANCH" | cut -d'.' -f1-2)/packages/$ARCH_3/packages"
    "luci-app-diskman|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "luci-app-disks-info|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "internet-detector|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/packages"
    "luci-app-internet-detector|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "internet-detector-mod-modem-restart|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/packages"
    "luci-app-netspeedtest|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "luci-app-temp-status|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "luci-app-cpu-status-mini|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "luci-app-log-viewer|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "python3-speedtest-cli|https://downloads.openwrt.org/releases/packages-$(echo "$BRANCH" | cut -d'.' -f1-2)/$ARCH_3/packages"
    "librespeed-go|https://downloads.openwrt.org/releases/packages-$(echo "$BRANCH" | cut -d'.' -f1-2)/$ARCH_3/packages"
)

# 25.12+ apk sources: third-party feeds (kiddin9/lrdrdn/fantastic) ship .ipk only, so nothing to
# download here. Packages available as .apk come from official 25.12 feeds (handled by the builder)
# and GitHub releases (handled in files2 below). Keep this array empty unless an .apk feed is added.
files1_apk=(
)

if [ "$PKG_EXT" == "apk" ]; then
    files1=("${files1_apk[@]}")
else
    files1=("${files1_ipk[@]}")
fi

echo "###########################################################"
echo "Downloading packages from official repo's and custom repo's"
echo "###########################################################"
echo "#"
for entry in "${files1[@]}"; do
    IFS="|" read -r filename1 base_url <<< "$entry"
    echo "Processing file: $filename1"
    file_urls=$(curl -sL "$base_url" | grep -oE "${filename1}[_-][0-9a-zA-Z\._~-]*\.${PKG_EXT}" | sort -V | tail -n 1)
    for file_url in $file_urls; do
        if [ ! -z "$file_url" ]; then
            echo "Downloading $file_url"
            echo "from $base_url/$file_url"
            curl -Lo "packages/$file_url" "$base_url/$file_url"
            echo "Packages [$filename1] downloaded successfully!."
            echo "#"
            break
        else
            echo "Failed to retrieve packages [$filename1] because it's different from $base_url/$file_url. Retrying before exit..."
        fi
    done
done
}

# Download custom packages from github release api urls
# Inisialisasi array files2 tergantung pada tipe build
if [ "$TYPE" == "AMLOGIC" ]; then
    echo "Adding [luci-app-amlogic] from builder script type."
    files2+=("luci-app-amlogic|https://api.github.com/repos/ophub/luci-app-amlogic/releases/latest")
fi

if [ "$PKG_EXT" == "apk" ]; then
    # 25.12+ apk: only repos that publish .apk assets
    files2+=(
        "luci-app-tinyfm|https://api.github.com/repos/Maizil41/luci-app-tinyfm/releases/latest"
        "luci-app-sms-tool-js|https://api.github.com/repos/4IceG/luci-app-sms-tool-js/releases/latest"
        "luci-app-3ginfo-lite|https://api.github.com/repos/4IceG/luci-app-3ginfo-lite/releases/latest"
        "luci-app-modemband|https://api.github.com/repos/4IceG/luci-app-modemband/releases/latest"
        "modemband|https://api.github.com/repos/4IceG/luci-app-modemband/releases/latest"
        "luci-app-lite-watchdog|https://api.github.com/repos/4IceG/luci-app-lite-watchdog/releases/latest"
        "luci-theme-alpha|https://api.github.com/repos/derisamedia/luci-theme-alpha/releases/latest"
        "luci-app-alpha-config|https://api.github.com/repos/derisamedia/luci-theme-alpha/releases/latest"
        "luci-app-qtun|https://api.github.com/repos/QcomWrt/luci-app-qtun/releases/latest"
    )
else
    # 24.10 and older ipk
    files2+=(
        "luci-app-adguardhome|https://api.github.com/repos/kongfl888/luci-app-adguardhome/releases/latest"
        "luci-app-tinyfm|https://api.github.com/repos/Maizil41/luci-app-tinyfm/releases/latest"
        "luci-app-sms-tool-js|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
        "luci-app-modemband|https://api.github.com/repos/4IceG/luci-app-modemband/releases/latest"
        "modemband|https://api.github.com/repos/4IceG/luci-app-modemband/releases/latest"
        "luci-app-lite-watchdog|https://api.github.com/repos/4IceG/luci-app-lite-watchdog/releases/latest"
        "luci-app-3ginfo-lite|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
        "luci-app-netmonitor|https://api.github.com/repos/rtaserver/rta-packages/releases"
        "luci-app-base64|https://api.github.com/repos/rtaserver/rta-packages/releases"
        "luci-theme-alpha|https://api.github.com/repos/derisamedia/luci-theme-alpha/releases/latest"
        "luci-app-alpha-config|https://api.github.com/repos/derisamedia/luci-theme-alpha/releases/latest"
        "luci-app-rakitanmanager|https://api.github.com/repos/rtaserver/RakitanManager/releases/latest"
        "luci-app-qtun|https://api.github.com/repos/QcomWrt/luci-app-qtun/releases/latest"
    )
fi

echo "###########################################################"
echo "Downloading packages from all sources (GitHub & Repos)"
echo "###########################################################"
echo "#"

mkdir -p packages

for entry in "${files2[@]}"; do
    IFS="|" read -r filename2 base_url <<< "$entry"
    echo "Processing file: $filename2"

    if [[ "$base_url" == *"api.github.com"* ]]; then
        # Source: GitHub API (match both .ipk and .apk, prefer apk on 25.12+)
        # GITHUB_TOKEN avoids the unauthenticated 60 req/hour rate limit
        # qtun ships per-arch assets, so filter by $ARCH_3 to avoid picking the wrong arch
        arch_filter=""
        [ "$filename2" == "luci-app-qtun" ] && arch_filter="_${ARCH_3}"
        file_url=$(curl -s ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$base_url" | grep "browser_download_url" | grep -oE "https.*/${filename2}[_-][0-9a-zA-Z\._~-]*${arch_filter}\.${PKG_EXT}" | sort -V | tail -n 1)
        if [ -z "$file_url" ] && [ "$PKG_EXT" == "apk" ]; then
            file_url=$(curl -s ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$base_url" | grep "browser_download_url" | grep -oE "https.*/${filename2}[_-][0-9a-zA-Z\._~-]*${arch_filter}\.ipk" | sort -V | tail -n 1)
        fi
    else
        # Source: Official/custom repo
        latest_file=$(curl -sL "$base_url" | grep -oE "${filename2}[_-][0-9a-zA-Z\._~-]*\.${PKG_EXT}" | sort -V | tail -n 1)
        file_url="${base_url%/}/$latest_file"
    fi

    if [ -n "$file_url" ]; then
        echo "Downloading $(basename "$file_url")"
        echo "from $file_url"
        curl -Lo "packages/$(basename "$file_url")" "$file_url"
        echo "Packages [$filename2] downloaded successfully!."
        echo "#"
    else
        echo "Failed to retrieve package [$filename2]. Skipping..."
    fi
done

#################################################################################################################################

# for testing download url before commiting
# remove comment# then copy to your terminal for testing it
# format for offical repo: "PACKAGE-NAME|https://downloads.openwrt.org/snapshots/packages/$ARCH_3/packages"
# format for github release: "PACKAGE-NAME|https://api.github.com/repos/GITHUBUSER/REPO-NAME/releases"

# official and custom repo
#{
#BRANCH="23.05.3"
#ARCH_3="x86_64"
#files1=(
#    "sms-tool|https://downloads.openwrt.org/snapshots/packages/$ARCH_3/packages"
#)
#for entry in "${files2[@]}"; do
#   IFS="|" read -r filename1 base_url <<< "$entry"
#   file_urls=$(curl -sL "$base_url" | grep -oE "${filename1}_[0-9a-zA-Z\._~-]*\.ipk" | sort -V | tail -n 1)
#   echo "file name: $filename1"
#   echo "remote file name: $file_urls"
#   echo "download url: $base_url/$file_urls"
#done
#}

# github release
#{
#BRANCH="23.05.3"
#ARCH_3="x86_64"
#files2=(
#    "luci-app-sms-tool-js|https://api.github.com/repos/4IceG/luci-app-sms-tool-js/releases"
#)
#for entry in "${files2[@]}"; do
#   IFS="|" read -r filename2 base_url <<< "$entry"
#   file_urls=$(curl -s "$base_url" | grep "browser_download_url" | grep -oE "https.*/${filename2}_[_0-9a-zA-Z\._~-]*\.ipk" | sort -V | tail -n 1)
#   echo "file name: $filename2"
#   echo "remote file name: $(basename "$file_urls")"
#   echo "download url: $file_urls"
#done
#}

#!/bin/bash
# This script for custom download the latest packages version from snapshots/stable repo's url and github releases.
# Put file name and url base.

# OpenWrt 25.12+ uses apk (.apk); 24.10 and older use opkg (.ipk).
# Package sources below are split into files1_ipk / files1_apk accordingly.
CURMAJOR="$(echo "$BRANCH" | cut -d'.' -f1)"
CURVER="$(echo "$BRANCH" | cut -d'.' -f1-2)"
if [ "$CURMAJOR" == "25" ]; then PKG_EXT="apk"; else PKG_EXT="ipk"; fi

# OpenWrt feed index lives at releases/packages-$CURVER/ (NOT releases/$CURVER/packages/
# which 404s — that path only carries .tar.xz / images). Snapshots use snapshots/packages/.
if [ "$BRANCH" == "snapshots" ]; then
    FEED="https://downloads.${RELEASE_BRANCH%:*}.org/snapshots/packages"
else
    FEED="https://downloads.${RELEASE_BRANCH%:*}.org/releases/packages-$CURVER"
fi

# Download packages from official snapshots, stable repo's urls and custom repo's.
{
files1_ipk=(
    "luci-proto-modemmanager|$FEED/$ARCH_3/luci"
    "luci-proto-mbim|$FEED/$ARCH_3/luci"
    "modemmanager|$FEED/$ARCH_3/packages"
    "libmbim|$FEED/$ARCH_3/packages"
    "libqmi|$FEED/$ARCH_3/packages"
    "dns2tcp|https://downloads.immortalwrt.org/releases/24.10.7/packages/$ARCH_3/packages"
    "luci-app-ramfree|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
    "nikki|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
    "luci-app-nikki|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
    "luci-app-argon-config|https://downloads.immortalwrt.org/releases/packages-24.10/$ARCH_3/luci"
    "luci-theme-argon|https://downloads.immortalwrt.org/releases/packages-24.10/$ARCH_3/luci"
    "sms-tool|$FEED/$ARCH_3/packages"
    "luci-app-diskman|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "luci-app-disks-info|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "internet-detector|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/packages"
    "luci-app-internet-detector|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "internet-detector-mod-modem-restart|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/packages"
    "luci-app-netspeedtest|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "luci-app-temp-status|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "luci-app-cpu-status-mini|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "luci-app-log-viewer|https://fantastic-packages.github.io/packages/releases/24.10/packages/$ARCH_3/luci"
    "python3-speedtest-cli|$FEED/$ARCH_3/packages"
    "librespeed-go|$FEED/$ARCH_3/packages"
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
    file_url=$(curl -sL --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors "$base_url" | grep -oE "${filename1}[_-][0-9a-zA-Z\._~-]*\.${PKG_EXT}" | sort -V | tail -n 1)
    if [ -n "$file_url" ]; then
        echo "Downloading $file_url"
        echo "from $base_url/$file_url"
        curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$file_url" "$base_url/$file_url"
        echo "Packages [$filename1] downloaded successfully!."
        echo "#"
    else
        echo "Failed to retrieve package [$filename1] from $base_url"
    fi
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
        "luci-app-ttl|https://api.github.com/repos/de-quenx/custom-x/releases/latest"
        "luci-app-ipinfo|https://api.github.com/repos/de-quenx/luci-app-ipinfo/releases/latest"
        "luci-app-eqosplus|https://api.github.com/repos/sirpdboy/luci-app-eqosplus/releases/latest"
        "luci-app-poweroffdevice|https://api.github.com/repos/de-quenx/luci-app-poweroffdevice/releases/latest"
        "luci-app-5gmodem|https://api.github.com/repos/fildunsky/luci-app-5gmodem/releases/latest"
        "luci-theme-luxe|https://api.github.com/repos/de-quenx/luci-theme-luxe/releases/latest"
        "luci-theme-footstrap|https://api.github.com/repos/VizzleTF/luci-theme-footstrap/releases/latest"
    )
else
    # 24.10 and older ipk
    files2+=(
        "luci-app-adguardhome|https://api.github.com/repos/kongfl888/luci-app-adguardhome/releases/latest"
        "luci-app-tinyfm|https://api.github.com/repos/Maizil41/luci-app-tinyfm/releases/latest"
        "luci-app-sms-tool-js|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
        "luci-app-modemband|https://api.github.com/repos/4IceG/luci-app-modemband/releases/latest"
        "modemband|https://api.github.com/repos/4IceG/luci-app-modemband/releases/latest"
        "luci-app-lite-watchdog|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
        "luci-app-3ginfo-lite|https://dl.openwrt.ai/releases/25.12/packages/$ARCH_3/kiddin9"
        "luci-app-base64|https://api.github.com/repos/rtaserver/rta-packages/releases"
        "luci-theme-alpha|https://api.github.com/repos/derisamedia/luci-theme-alpha/releases/latest"
        "luci-app-alpha-config|https://api.github.com/repos/derisamedia/luci-theme-alpha/releases/latest"
        "luci-app-tailscale|https://api.github.com/repos/asvow/luci-app-tailscale/releases/latest"
        "luci-app-ttl|https://api.github.com/repos/de-quenx/custom-x/releases/latest"
        "luci-app-ipinfo|https://api.github.com/repos/de-quenx/luci-app-ipinfo/releases/latest"
        "luci-app-eqosplus|https://api.github.com/repos/sirpdboy/luci-app-eqosplus/releases/latest"
        "luci-app-poweroffdevice|https://api.github.com/repos/de-quenx/luci-app-poweroffdevice/releases/latest"
        "luci-app-5gmodem|https://api.github.com/repos/fildunsky/luci-app-5gmodem/releases/latest"
        "luci-theme-luxe|https://api.github.com/repos/de-quenx/luci-theme-luxe/releases/latest"
        "luci-theme-footstrap|https://api.github.com/repos/VizzleTF/luci-theme-footstrap/releases/latest"
        "ookla-speedtest|https://api.github.com/repos/de-quenx/kwrt-packages/releases/latest"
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
        # per-package asset name patterns (arch / branch specific assets)
        case "$filename2" in
            ookla-speedtest)
                pattern="${filename2}[_-][0-9a-zA-Z\._~-]*_${ARCH_3}\.${PKG_EXT}" ;;
            luci-app-5gmodem)
                # exclude the "-lite" variant (sorts after the full one)
                pattern="${filename2}[_-][0-9][0-9a-zA-Z\._~-]*\.${PKG_EXT}" ;;
            luci-theme-luxe)
                if [ "$PKG_EXT" == "apk" ]; then
                    pattern="${filename2}-[0-9a-zA-Z\._~-]*\.apk"
                else
                    pattern="${filename2}_[0-9a-zA-Z\._~-]*_${CURVER}_all\.ipk"
                fi ;;
            *)
                pattern="${filename2}[_-][0-9a-zA-Z\._~-]*\.${PKG_EXT}" ;;
        esac
        file_url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$base_url" | grep "browser_download_url" | grep -oE "https.*/${pattern}" | sort -V | tail -n 1)
        if [ -z "$file_url" ] && [ "$PKG_EXT" == "apk" ]; then
            file_url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$base_url" | grep "browser_download_url" | grep -oE "https.*/${filename2}[_-][0-9a-zA-Z\._~-]*\.ipk" | sort -V | tail -n 1)
        fi
    else
        # Source: Official/custom repo
        latest_file=$(curl -sL --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors "$base_url" | grep -oE "${filename2}[_-][0-9a-zA-Z\._~-]*\.${PKG_EXT}" | sort -V | tail -n 1)
        if [ -n "$latest_file" ]; then
            file_url="${base_url%/}/$latest_file"
        else
            file_url=""
        fi
    fi

    if [ -n "$file_url" ]; then
        echo "Downloading $(basename "$file_url")"
        echo "from $file_url"
        curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$(basename "$file_url")" "$file_url"
        echo "Packages [$filename2] downloaded successfully!."
        echo "#"
    else
        echo "Failed to retrieve package [$filename2]. Skipping..."
    fi
done

# QModem (AT command tools) — armv6/armv7/386 unsupported
if [ "$ARCH_1" != "armv6" ] && [ "$ARCH_1" != "armv7" ] && [ "$ARCH_1" != "386" ]; then
    arch_fmt="${ARCH_3//_/-}"
    [ "$arch_fmt" == "aarch64-generic" ] && arch_fmt="aarch64-generic-armv8"
    case "$CURVER" in
        25.12) qmodem_ext="apk"; qmodem_suf="V25" ;;
        24.10) qmodem_ext="ipk"; qmodem_suf="V24" ;;
        23.05) qmodem_ext="ipk"; qmodem_suf="V23" ;;
        *) qmodem_ext=""; qmodem_suf="" ;;
    esac
    if [ -n "$qmodem_ext" ]; then
        qmodem_url="https://raw.githubusercontent.com/syntax-xidz/contenx/main/xmodem/QModem-${arch_fmt}_${qmodem_ext}_${qmodem_suf}.zip"
        echo "Downloading QModem: $qmodem_url"
        if curl -fsSL -o qmodem.zip "$qmodem_url"; then
            unzip -q -o qmodem.zip -d packages/ && echo "QModem packages extracted"
        else
            echo "Warning: QModem not available for ${arch_fmt} ${CURVER}"
        fi
        rm -f qmodem.zip
    fi
fi

# ATC (AT command protocol) packages from de-quenx/openwrt contents API
atc_fetch() {
    local dir="$1" name="$2"
    local api="https://api.github.com/repos/de-quenx/openwrt/contents/atc"
    [ -n "$dir" ] && api="$api/$dir"
    local url
    url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$api" \
        | grep -oE '"download_url": *"[^"]*"' | sed 's/.*"\(https[^"]*\)"/\1/' \
        | grep -E "\.${PKG_EXT}$" | head -n 1)
    if [ -n "$url" ]; then
        echo "Downloading $(basename "$url")"
        curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$(basename "$url")" "$url"
    else
        echo "Warning: ATC package [$name] not found for ${PKG_EXT}"
    fi
}
atc_fetch "" "luci-proto-atc"
atc_fetch "fib-l8x0_gl" "atc-fib-l8x0_gl"
if [ "$CURVER" == "23.05" ] || [ "$CURVER" == "24.10" ]; then
    atc_fetch "fib-fm350_gl" "atc-fib-fm350_gl"
fi

# Verify every requested package actually landed in packages/
echo "###########################################################"
echo "Verifying downloaded packages"
echo "###########################################################"
# packages intentionally excluded on 21.02 (see make-build.sh EXCLUDED) — not expected to download
skip_verify=""
if [ "$CURMAJOR" == "21" ]; then
    skip_verify="luci-app-ttl luci-app-eqosplus luci-app-5gmodem luci-app-diskman luci-app-disks-info"
    skip_verify="$skip_verify internet-detector luci-app-internet-detector internet-detector-mod-modem-restart"
    skip_verify="$skip_verify luci-app-tailscale luci-app-lite-watchdog luci-app-ipinfo luci-app-poweroffdevice"
    skip_verify="$skip_verify luci-theme-luxe luci-theme-footstrap ookla-speedtest"
fi
if [ "$CURMAJOR" == "25" ]; then
    # excluded on 25.12 (see make-build.sh EXCLUDED): no usable apk source
    skip_verify="$skip_verify ookla-speedtest luci-app-tailscale"
fi
missing_pkgs=()
for entry in "${files1[@]}" "${files2[@]}"; do
    IFS="|" read -r pkg_name _ <<< "$entry"
    case " $skip_verify " in *" $pkg_name "*) continue ;; esac
    if ! ls packages/${pkg_name}[_-]*.${PKG_EXT} >/dev/null 2>&1 && ! ls packages/${pkg_name}[_-]*.ipk >/dev/null 2>&1; then
        missing_pkgs+=("$pkg_name")
    fi
done
if [ ${#missing_pkgs[@]} -gt 0 ]; then
    for m in "${missing_pkgs[@]}"; do
        echo "WARN: Missing package: $m"
    done
    echo "ERROR: ${#missing_pkgs[@]} package(s) failed to download"
    exit 1
fi
echo "All packages verified."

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
#   file_urls=$(curl -sL --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors "$base_url" | grep -oE "${filename1}_[0-9a-zA-Z\._~-]*\.ipk" | sort -V | tail -n 1)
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

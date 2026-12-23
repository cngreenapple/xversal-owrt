#!/bin/bash

# ponytail: CURVER derived from BRANCH; upgrade to full apk support only when all tunnel cores ship .apk
CURVER="$(echo "$BRANCH" | cut -d'.' -f1-2)"
CURMAJOR="$(echo "$BRANCH" | cut -d'.' -f1)"
# 25.12+ OpenWrt uses apk; 24.10 and below use ipk
if [ "$CURMAJOR" == "25" ]; then PKG_EXT="apk"; else PKG_EXT="ipk"; fi

gh_asset() {
    # $1 repo, $2 asset name prefix, $3 preferred ext
    local repo="$1" prefix="$2" ext="${3:-$PKG_EXT}"
    curl -s ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "https://api.github.com/repos/$repo/releases/latest" \
        | grep -oE '"browser_download_url": *"[^"]*"' \
        | sed 's/"browser_download_url": *//' \
        | sed 's/"//g' \
        | grep -F "$prefix" \
        | grep -E "\.${ext}(\$|-)" \
        | head -n 1
}

# openclash
openclash_file_down="$(gh_asset vernesong/OpenClash luci-app-openclash)"

# nikki (per-arch tarball: contains nikki, luci-app-nikki and mihomo-meta as ipk/apk)
# only 24.10+ branches publish assets (older branches have no fw4 support)
if [ "$BRANCH" == "snapshots" ]; then
    nikki_branch_tag="SNAPSHOT"
else
    nikki_branch_tag="openwrt-$CURVER"
fi
nikki_file="nikki_${ARCH_3}-${nikki_branch_tag}.tar.gz"
nikki_file_down="$(curl -s ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "https://api.github.com/repos/nikkinikki-org/OpenWrt-nikki/releases" | grep -oE "https://[^\"]*/download/[^\"]*/${nikki_file}" | head -n 1)"
if [ -z "$nikki_file_down" ]; then
    echo "Warning: nikki asset [$nikki_file] not found; skipping nikki on $BRANCH"
fi

dl_nikki() {
    echo "Downloading Nikki packages"
    if [ -z "$nikki_file_down" ]; then
        return 0
    fi
    wget "$nikki_file_down" -nv -O nikki.tar.gz || { echo "Failed to download nikki"; return 1; }
    tar -xzf nikki.tar.gz -C packages --wildcards \
        './nikki-*.${PKG_EXT}' \
        './luci-app-nikki-*.${PKG_EXT}' \
        './mihomo-meta-*.${PKG_EXT}' 2>/dev/null \
        || tar -xzf nikki.tar.gz -C packages 2>/dev/null
    rm -f nikki.tar.gz packages/index.json packages/packages.adb packages/Packages packages/Packages.gz packages/Packages.sig packages/Packages.manifest packages/Packages.bom.cdx.json
}

# passwall (25.12+ ships .apk; 24.10 and below ship .ipk)
# NOTE: 25.12 asset name is "25.12%2B_luci-app-passwall-...apk" (+ is URL-encoded), so match on
# the plain "luci-app-passwall" prefix and let the extension filter pick the right one.
if [ "$CURMAJOR" == "25" ]; then
    passwall_file="luci-app-passwall"
else
    passwall_file="23.05-24.10_luci-app-passwall"
fi
passwall_file_down="$(gh_asset Openwrt-Passwall/openwrt-passwall "$passwall_file")"

# passwall companion packages feed (sourceforge, per-branch)
passwall_base="https://master.dl.sourceforge.net/project/openwrt-passwall-build/releases/packages-$CURVER/$ARCH_3"
passwall_pkgs=(chinadns-ng dns2tcp dns2socks ipt2socks microsocks tcping xray-plugin)

# resolve exact versioned filenames from the sourceforge index (apk names use -version, ipk use _version)
resolve_passwall_pkgs() {
    local idx url name
    idx=$(curl -sL "https://sourceforge.net/projects/openwrt-passwall-build/files/releases/packages-$CURVER/$ARCH_3/passwall_packages/")
    passwall_ipk_packages=()
    for name in "${passwall_pkgs[@]}"; do
        if [ "$PKG_EXT" == "apk" ]; then
            url=$(echo "$idx" | grep -oE "$name-[0-9][^\"<]*\.apk" | sort -V | tail -n 1)
        else
            url=$(echo "$idx" | grep -oE "$name_[0-9][^\"<]*\.ipk" | sort -V | tail -n 1)
        fi
        if [ -n "$url" ]; then
            passwall_ipk_packages+=("$passwall_base/passwall_packages/$url")
        else
            echo "Warning: passwall package [$name] not found in $CURVER feed"
        fi
    done
}

# 25.12: luci-app-passwall must come from the same sourceforge build as its companion packages,
# otherwise apk rejects it ("package mentioned in index not found" / version mismatch).
resolve_passwall_luci() {
    local idx url
    idx=$(curl -sL "https://sourceforge.net/projects/openwrt-passwall-build/files/releases/packages-$CURVER/$ARCH_3/passwall_luci/")
    if [ "$PKG_EXT" == "apk" ]; then
        url=$(echo "$idx" | grep -oE "luci-app-passwall-[0-9][^\"<]*\.apk" | sort -V | tail -n 1)
    else
        url=$(echo "$idx" | grep -oE "luci-app-passwall_[0-9][^\"<]*\.ipk" | sort -V | tail -n 1)
    fi
    if [ -n "$url" ]; then
        passwall_file_down="$passwall_base/passwall_luci/$url"
    fi
}

dl_passwall() {
    echo "Downloading Passwall packages ($PKG_EXT)"
    if [ "$CURMAJOR" == "25" ]; then
        resolve_passwall_luci
    fi
    if [ -n "$passwall_file_down" ]; then
        wget "$passwall_file_down" -nv -P packages
        # 25.12 asset is "25.12%2B_luci-app-passwall-<ver>.apk"; apk index expects the plain
        # "luci-app-passwall-<ver>.apk" filename, so strip the URL-encoded branch prefix.
        local f
        for f in packages/*%2B_*.apk; do
            [ -e "$f" ] || continue
            mv "$f" "packages/${f##*%2B_}"
        done
    else
        echo "Failed to resolve passwall luci-app asset; using 24.10 fallback"
        wget "https://github.com/Openwrt-Passwall/openwrt-passwall/releases/download/26.4.3-1/23.05-24.10_luci-app-passwall_26.4.3-r1_all.ipk" -nv -P packages
    fi
    resolve_passwall_pkgs
    local p
    for p in "${passwall_ipk_packages[@]}"; do
        wget "$p" -nv -P packages || echo "Skipping missing passwall package: $(basename "$p")"
    done
}

if [ "$1" == "openclash" ]; then
    echo "Downloading Openclash packages"
    wget "${openclash_file_down}" -nv -P packages
elif [ "$1" == "nikki" ]; then
    dl_nikki
elif [ "$1" == "passwall" ]; then
    dl_passwall
    rm -f files/usr/bin/patchoc.sh
elif [ "$1" == "nikki-openclash" ]; then
    echo "Installing Nikki and Openclash"
    dl_nikki
    wget "${openclash_file_down}" -nv -P packages
elif [ "$1" == "openclash-passwall" ]; then
    echo "Installing Openclash and Passwall"
    wget "${openclash_file_down}" -nv -P packages
    dl_passwall
elif [ "$1" == "nikki-passwall" ]; then
    echo "Installing Nikki and Passwall"
    dl_nikki
    dl_passwall
elif [ "$1" == "openclash-passwall-nikki" ]; then
    echo "Installing Openclash, Nikki and Passwall"
    wget "${openclash_file_down}" -nv -P packages
    dl_nikki
    dl_passwall
fi

if [ "$?" -ne 0 ]; then
    echo "Error: Download or extraction failed."
    exit 1
fi
echo "Download complete."

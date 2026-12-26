#!/bin/bash

# ponytail: CURVER derived from BRANCH; upgrade to full apk support only when all tunnel cores ship .apk
CURVER="$(echo "$BRANCH" | cut -d'.' -f1-2)"
CURMAJOR="$(echo "$BRANCH" | cut -d'.' -f1)"
# 25.12+ OpenWrt uses apk; 24.10 and below use ipk
if [ "$CURMAJOR" == "25" ]; then PKG_EXT="apk"; else PKG_EXT="ipk"; fi

gh_asset() {
    # $1 repo, $2 asset name prefix, $3 preferred ext
    local repo="$1" prefix="$2" ext="${3:-$PKG_EXT}"
    curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "https://api.github.com/repos/$repo/releases/latest" \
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
nikki_file_down="$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "https://api.github.com/repos/nikkinikki-org/OpenWrt-nikki/releases" | grep -oE "https://[^\"]*/download/[^\"]*/${nikki_file}" | head -n 1)"
if [ -z "$nikki_file_down" ]; then
    echo "Warning: nikki asset [$nikki_file] not found; skipping nikki on $BRANCH"
fi

dl_nikki() {
    echo "Downloading Nikki packages"
    if [ -z "$nikki_file_down" ]; then
        return 0
    fi
    wget --timeout=60 --tries=3 "$nikki_file_down" -nv -O nikki.tar.gz || { echo "Failed to download nikki"; return 1; }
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
    idx=$(curl -sL --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors "https://sourceforge.net/projects/openwrt-passwall-build/files/releases/packages-$CURVER/$ARCH_3/passwall_packages/")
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
    idx=$(curl -sL --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors "https://sourceforge.net/projects/openwrt-passwall-build/files/releases/packages-$CURVER/$ARCH_3/passwall_luci/")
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
        wget --timeout=60 --tries=3 "$passwall_file_down" -nv -P packages
        # 25.12 asset is "25.12%2B_luci-app-passwall-<ver>.apk"; apk index expects the plain
        # "luci-app-passwall-<ver>.apk" filename, so strip the URL-encoded branch prefix.
        local f
        for f in packages/*%2B_*.apk; do
            [ -e "$f" ] || continue
            mv "$f" "packages/${f##*%2B_}"
        done
    else
        echo "Failed to resolve passwall luci-app asset; using 24.10 fallback"
        wget --timeout=60 --tries=3 "https://github.com/Openwrt-Passwall/openwrt-passwall/releases/download/26.4.3-1/23.05-24.10_luci-app-passwall_26.4.3-r1_all.ipk" -nv -P packages
    fi
    resolve_passwall_pkgs
    local p
    for p in "${passwall_ipk_packages[@]}"; do
        wget --timeout=60 --tries=3 "$p" -nv -P packages || echo "Skipping missing passwall package: $(basename "$p")"
    done
}

if [ "$1" == "openclash" ]; then
    echo "Downloading Openclash packages"
    wget --timeout=60 --tries=3 "${openclash_file_down}" -nv -P packages
elif [ "$1" == "nikki" ]; then
    dl_nikki
elif [ "$1" == "passwall" ]; then
    dl_passwall
    rm -f files/usr/bin/patchoc.sh
elif [ "$1" == "nikki-openclash" ]; then
    echo "Installing Nikki and Openclash"
    dl_nikki
    wget --timeout=60 --tries=3 "${openclash_file_down}" -nv -P packages
elif [ "$1" == "openclash-passwall" ]; then
    echo "Installing Openclash and Passwall"
    wget --timeout=60 --tries=3 "${openclash_file_down}" -nv -P packages
    dl_passwall
elif [ "$1" == "nikki-passwall" ]; then
    echo "Installing Nikki and Passwall"
    dl_nikki
    dl_passwall
elif [ "$1" == "openclash-passwall-nikki" ]; then
    echo "Installing Openclash, Nikki and Passwall"
    wget --timeout=60 --tries=3 "${openclash_file_down}" -nv -P packages
    dl_nikki
    dl_passwall
fi

# --- extra tunnel apps (qtun / fusiontunx / clashoo / passwallssh / neko) ---

# qtun: per-arch assets, name "luci-app-qtun_<ver>_<arch>.<ext>"
dl_qtun() {
    echo "Downloading qtun packages"
    local url
    url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "https://api.github.com/repos/de-quenx/luci-app-qtun/releases/latest" \
        | grep -oE "https://[^\"]*luci-app-qtun[_-][0-9a-zA-Z\._~-]*_${ARCH_3}\.${PKG_EXT}" | sort -V | tail -n 1)
    if [ -z "$url" ]; then
        echo "Warning: qtun asset not found for ${ARCH_3} ${PKG_EXT}"
        return 0
    fi
    local name
    name=$(basename "$url" | sed -E "s/_${ARCH_3}//")
    if [ "$PKG_EXT" == "apk" ]; then
        name="${name//_/-}"
        if [[ "$name" =~ -([0-9]+)\.apk$ ]]; then
            name="${name/-${BASH_REMATCH[1]}.apk/-r${BASH_REMATCH[1]}.apk}"
        elif [[ ! "$name" =~ -r[0-9]+\.apk$ ]]; then
            name="${name/.apk/-r1.apk}"
        fi
    else
        [[ ! "$name" =~ -[0-9]+\.ipk$ ]] && name="${name/.ipk/-1.ipk}"
    fi
    echo "Downloading $name"
    curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$name" "$url"
}

# fusiontunx: luci app + per-arch core
dl_fusiontunx() {
    echo "Downloading FusionTunX packages"
    local api="https://api.github.com/repos/bobbyunknown/FusionTunX/releases"
    local ft_prefix="fusiontunx_"
    [ "$PKG_EXT" == "apk" ] && ft_prefix="fusiontunx-"
    local luci_url core_url
    luci_url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$api" \
        | grep -oE "https://[^\"]*luci-app-fusiontunx[_-][0-9a-zA-Z\._~-]*\.${PKG_EXT}" | sort -V | tail -n 1)
    core_url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$api" \
        | grep -oE "https://[^\"]*${ft_prefix}[^\"]*${ARCH_3}[^\"]*\.${PKG_EXT}" | sort -V | tail -n 1)
    if [ -z "$luci_url" ] || [ -z "$core_url" ]; then
        echo "Warning: FusionTunX assets not found for ${ARCH_3} ${PKG_EXT}"
        return 0
    fi
    local luci_name core_name
    luci_name=$(basename "$luci_url" | sed -E 's/^[0-9\.\+\-_]+luci-app/luci-app/')
    core_name=$(basename "$core_url")
    # apk core asset has no version in its name; apk index needs one, so reuse the luci version
    if [ "$PKG_EXT" == "apk" ]; then
        core_name="${luci_name/luci-app-/}"
    fi
    echo "Downloading $luci_name"
    curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$luci_name" "$luci_url"
    echo "Downloading $core_name"
    curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$core_name" "$core_url"
}

# clashoo: luci app + per-arch core
dl_clashoo() {
    echo "Downloading Clashoo packages"
    local api="https://api.github.com/repos/kenzok8/openwrt-clashoo/releases/latest"
    local co_prefix="clashoo_"
    [ "$PKG_EXT" == "apk" ] && co_prefix="clashoo-"
    local luci_url core_url
    luci_url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$api" \
        | grep -oE "https://[^\"]*luci-app-clashoo[^\"]*(${ARCH_3}|all)\.${PKG_EXT}" | sort -V | tail -n 1)
    core_url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$api" \
        | grep -oE "https://[^\"]*${co_prefix}[^\"]*${ARCH_3}\.${PKG_EXT}" | grep -vi "luci-app" | sort -V | tail -n 1)
    if [ -z "$luci_url" ] || [ -z "$core_url" ]; then
        echo "Warning: Clashoo assets not found for ${ARCH_3} ${PKG_EXT}"
        return 0
    fi
    local luci_name core_name
    luci_name=$(basename "$luci_url" | sed -E 's/^[0-9\.\+\-_]+luci-app/luci-app/')
    if [ "$PKG_EXT" == "apk" ]; then
        luci_name="${luci_name/-${ARCH_3}/}"
    fi
    core_name=$(basename "$core_url")
    if [ "$PKG_EXT" == "apk" ]; then
        core_name="${core_name/-${ARCH_3}/}"
    else
        core_name="${core_name/_${ARCH_3}/}"
    fi
    core_name=$(echo "$core_name" | sed -E 's/([0-9]{4}\.[0-9]{2}\.[0-9]{2})\.([a-z0-9]+)/\1~\2/')
    echo "Downloading $luci_name"
    curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$luci_name" "$luci_url"
    echo "Downloading $core_name"
    curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$core_name" "$core_url"
    chmod 755 files/etc/clashoo/Country.mmdb files/etc/clashoo/geoip.dat files/etc/clashoo/geosite.dat 2>/dev/null
}

# passwallssh: per-OS-major + per-arch assets
dl_passwallssh() {
    echo "Downloading Passwall-SSH packages"
    local ver_major="${CURVER%%.*}"
    [ "$CURVER" == "23.05" ] && ver_major="24"
    local api="https://api.github.com/repos/de-quenx/Passwall-SSH/releases/latest"
    local url
    url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$api" \
        | grep -oE "https://[^\"]*passwall-ssh_${ver_major}_[0-9\.]+_${ARCH_3}\.${PKG_EXT}" | sort -V | tail -n 1)
    if [ -z "$url" ]; then
        url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$api" \
            | grep -oE "https://[^\"]*passwall-ssh_[0-9]+_[0-9\.]+_${ARCH_3}\.${PKG_EXT}" | sort -V | tail -n 1)
    fi
    if [ -z "$url" ]; then
        echo "Warning: Passwall-SSH asset not found for ${ARCH_3} ${PKG_EXT}"
        return 0
    fi
    local raw_name name
    raw_name=$(basename "$url")
    if [[ "$raw_name" =~ passwall-ssh_[0-9]+_([0-9\.]+)_${ARCH_3}\.(${PKG_EXT})$ ]]; then
        local version="${BASH_REMATCH[1]}"
        if [ "$PKG_EXT" == "apk" ]; then
            name="passwall-ssh-${version}-r1.apk"
        else
            name="passwall-ssh-${version}-1.ipk"
        fi
    else
        name=$(echo "$raw_name" | sed -E "s/_[0-9]+_/-/" | sed -E "s/_${ARCH_3}//")
        if [ "$PKG_EXT" == "apk" ]; then
            name="${name//_/-}"
            [[ ! "$name" =~ -r[0-9]+\.apk$ ]] && name="${name/.apk/-r1.apk}"
        else
            [[ ! "$name" =~ -[0-9]+\.ipk$ ]] && name="${name/.ipk/-1.ipk}"
        fi
    fi
    echo "Downloading $name"
    curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$name" "$url"
}

# neko: ipk only (no apk source) — skipped on 25.12
dl_neko() {
    if [ "$PKG_EXT" == "apk" ]; then
        echo "Warning: neko has no apk source; skipping on $BRANCH"
        return 0
    fi
    echo "Downloading neko packages"
    local api="https://api.github.com/repos/nosignals/openwrt-neko/releases"
    local luci_url core_url
    luci_url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$api" \
        | grep -oE "https://[^\"]*luci-app-neko[_-][0-9a-zA-Z\._~-]*\.ipk" | sort -V | tail -n 1)
    core_url=$(curl -s --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "$api" \
        | grep -oE "https://[^\"]*(mihomo|sing-box)[_-][0-9a-zA-Z\._~-]*_${ARCH_3}\.ipk" | sort -V | tail -n 1)
    if [ -z "$luci_url" ]; then
        echo "Warning: neko asset not found"
        return 0
    fi
    echo "Downloading $(basename "$luci_url")"
    curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$(basename "$luci_url")" "$luci_url"
    if [ -n "$core_url" ]; then
        echo "Downloading $(basename "$core_url")"
        curl -L --connect-timeout 15 --max-time 120 --retry 3 --retry-delay 2 --retry-all-errors -o "packages/$(basename "$core_url")" "$core_url"
    fi
}

case "$1" in
    qtun) dl_qtun ;;
    fusiontunx) dl_fusiontunx ;;
    clashoo) dl_clashoo ;;
    passwallssh) dl_passwallssh ;;
    neko) dl_neko ;;
    openclash-qtun) wget --timeout=60 --tries=3 "${openclash_file_down}" -nv -P packages; dl_qtun ;;
    nikki-qtun) dl_nikki; dl_qtun ;;
    openclash-fusiontunx) wget --timeout=60 --tries=3 "${openclash_file_down}" -nv -P packages; dl_fusiontunx ;;
    nikki-fusiontunx) dl_nikki; dl_fusiontunx ;;
    clashoo-passwall) dl_clashoo; dl_passwall ;;
    openclash-clashoo) wget --timeout=60 --tries=3 "${openclash_file_down}" -nv -P packages; dl_clashoo ;;
    openclash-passwallssh) wget --timeout=60 --tries=3 "${openclash_file_down}" -nv -P packages; dl_passwallssh ;;
    nikki-passwallssh) dl_nikki; dl_passwallssh ;;
esac

# Verify the tunnel's packages actually landed in packages/
verify_tunnel_pkg() {
    local name="$1"
    if ! ls packages/${name}[_-]*.${PKG_EXT} >/dev/null 2>&1 && ! ls packages/${name}[_-]*.ipk >/dev/null 2>&1; then
        echo "WARN: Missing tunnel package: $name"
        return 1
    fi
    return 0
}
tunnel_missing=0
[[ "$1" == *openclash* ]] && { verify_tunnel_pkg luci-app-openclash || tunnel_missing=1; }
[[ "$1" == *nikki* ]] && { verify_tunnel_pkg luci-app-nikki || tunnel_missing=1; }
[[ "$1" == *passwallssh* ]] && { verify_tunnel_pkg passwall-ssh || tunnel_missing=1; }
[[ "$1" == *passwall* && "$1" != *passwallssh* ]] && { verify_tunnel_pkg luci-app-passwall || tunnel_missing=1; }
[[ "$1" == *qtun* ]] && { verify_tunnel_pkg luci-app-qtun || tunnel_missing=1; }
[[ "$1" == *fusiontunx* ]] && { verify_tunnel_pkg luci-app-fusiontunx || tunnel_missing=1; }
[[ "$1" == *clashoo* ]] && { verify_tunnel_pkg luci-app-clashoo || tunnel_missing=1; }
[[ "$1" == "neko" && "$PKG_EXT" == "ipk" ]] && { verify_tunnel_pkg luci-app-neko || tunnel_missing=1; }
if [ "$tunnel_missing" -ne 0 ]; then
    echo "ERROR: tunnel [$1] package verification failed"
    exit 1
fi

if [ "$?" -ne 0 ]; then
    echo "Error: Download or extraction failed."
    exit 1
fi
echo "Download complete."

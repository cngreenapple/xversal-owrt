#!/bin/bash

echo "Current Path: $PWD"

echo "Start YACD Download !"

yacd_dir="${1:-files/usr/share/openclash/ui}"
yacd="https://github.com/taamarin/yacd-meta/archive/gh-pages.zip"
mkdir -p $yacd_dir
if wget --no-check-certificate -nv $yacd -O $yacd_dir/yacd.zip; then
   unzip -qq $yacd_dir/yacd.zip -d $yacd_dir && rm $yacd_dir/yacd.zip
   if mv $yacd_dir/yacd-meta-gh-pages $yacd_dir/yacd.new; then 
     echo "YACD Dashboard download successfully."
   fi
else
   echo "Failed to download YACD Dashboard"
fi

echo "Start Clash Core Download !"
#core download url
core_dir="${2:-files/etc/openclash/core}"
ARCH_1="${3:-$ARCH_1}"
# OpenClash core branch: meta (clash_meta) + smart (clash_tun); legacy dev/premium removed
clash="https://github.com/vernesong/OpenClash/raw/core/master/meta/clash-linux-$ARCH_1.tar.gz"
clash_tun="https://github.com/vernesong/OpenClash/raw/core/master/smart/clash-linux-$ARCH_1.tar.gz"
meta_api="https://api.github.com/repos/MetaCubeX/mihomo/releases/latest"
if [[ "${4:-$ARCH_2}" == "x86_64" ]]; then
  meta_file="mihomo-linux-$ARCH_1-compatible"
else
  meta_file="mihomo-linux-$ARCH_1"
fi
clash_meta="$(curl -s ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} ${meta_api} | grep "browser_download_url" | grep -oE "https.*${meta_file}-v[0-9]+\.[0-9]+\.[0-9]+\.gz" | head -n 1)"

mkdir -p $core_dir
echo "Downloading clash.tar.gz..."
if wget --no-check-certificate -nv -O $core_dir/clash.tar.gz $clash; then
   tar -zxf $core_dir/clash.tar.gz -C $core_dir && rm $core_dir/clash.tar.gz
   echo "clash.tar.gz downloaded and extracted successfully."
else
   echo "Failed to download clash.tar.gz."
fi
   
echo "Downloading clash_meta.gz..."
if wget --no-check-certificate -nv -O $core_dir/clash_meta.gz $clash_meta; then
   gzip -d $core_dir/clash_meta.gz
   echo "clash_meta.gz downloaded successfully."
else
   echo "Failed to download clash_meta.gz."
fi
   
echo "Downloading clash_tun.gz..."
if wget --no-check-certificate -nv -O $core_dir/clash_tun.gz $clash_tun; then
   gzip -d $core_dir/clash_tun.gz
   echo "clash_tun.gz downloaded successfully."
else
   echo "Failed to download clash_tun.gz."
fi

ls -l $core_dir
echo "All Core Downloaded succesfully"

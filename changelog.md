# What's New!

**Changelog** (23-12-2026):
- **workflows consolidated**: 4 build workflows merged into 2 — `build.yml` (x86-64, Raspberry Pi 3B/4B, NanoPi-R2S/R5S) and `build-tvbox.yml` (Amlogic / Rockchip / Allwinner TV boxes),
- `build-tvbox.yml`: `board` input accepts platform keywords (`all`, `amlogic`, `rockchip`, `allwinner`) or a single SoC (s905x, s905x3, s922x, rk3588, rk3568, h6, h618, ... 27 options); platform keywords auto-enable deep init + simulated disk + `/builder` symlink,
- removed `raw` mode (vanilla sanity build) — no longer needed,
- **neko replaced with nikki**: `tunnel_app.sh` downloads the per-arch nikki tarball (`nikki_<arch>-openwrt-<branch>.tar.gz`, `-SNAPSHOT` for snapshots) and extracts `nikki`, `luci-app-nikki`, `mihomo-meta` (auto `.ipk`/`.apk` per branch); `scripts/neko_core.sh` removed (nikki ships its own mihomo-meta),
- tunnel options renamed: `neko` -> `nikki`, `neko-openclash` -> `nikki-openclash`, `neko-passwall` -> `nikki-passwall`, `openclash-passwall-neko` -> `openclash-passwall-nikki`,
- `make-build.sh`: `NIKKI` package set (`nikki luci-app-nikki mihomo-meta yq kmod-inet-diag kmod-nft-socket kmod-nft-tproxy kmod-tun kmod-dummy ca-bundle curl ip-full`),
- **fix LAN/WAN IP not assigned**: `99-init-settings.sh` no longer forces `wan=modemmanager` with a hardcoded RPi PCI path; modem is detected dynamically (`mmcli -L` / `lsusb`), `lan` is forced to `static 192.168.1.1/24` and auto-binds the first available ethernet port when `lan.device` is empty, then `network reload` + `ifup lan` fallback with a `LAN IP:` log line,
- guard `firewall.@zone[1]`, `dhcp.lan` and `wireless.@wifi-device[0]` so boards without wifi/dhcp sections do not error,
- **add `luci-app-qtun`** (zivpn client) from `QcomWrt/luci-app-qtun` releases, arch-filtered (`_${ARCH_3}`) since assets are per-arch; excluded on 25.12 until an apk feed is available,
- `99-init-settings.sh`: enable `luci-app-qtun` service when installed.

**Changelog** (22-12-2026):
- add OpenWrt 25.12.x and ImmortalWrt 25.12.x branch options (apk-based),
- bump default branch to openwrt:24.10.8 / immortalwrt:24.10.7,
- refresh branch lists: drop stale 23.05.3/23.05.4/24.10.0/25.12.0-rc1, add 23.05.7/24.10.8/25.12.7,
- full apk migration for 25.12: `external-package-urls.sh` and `tunnel_app.sh` now pick `.apk` vs `.ipk` per branch,
- `make-build.sh`: exclude packages with no apk source on 25.12 (uqmi/umbim/xmm-modem/poweroff/log-viewer/temp-status/cpu-status-mini/chinadns-ng/dns2socks/dns2tcp/ipt2socks/tcping/xray-plugin; openwrt-only: ramfree/oled/argon),
- `tunnel_app.sh`: resolve passwall companion packages from sourceforge per-branch feed (apk/ipk aware),
- fix OpenClash core download: `dev`/`premium` -> `meta`/`smart` (clash_meta + clash_tun),
- fix `tunnel_app.sh`: define `CURVER`, `passwall_ipk_packages`, `passwall_file`,
- fix `external-package-urls.sh`: dead `dl.openwrt.ai/releases/24.10` -> `25.12`, arch-aware fantastic-packages URLs,
- fix `generate-amlogic.yml`: undefined `$tags` -> `$BRANCH`,
- fix `misc.sh`: malformed `[ ... ]` test for rpi-4 oled,
- fix `agh-core.sh` / `neko_core.sh`: map `armv8` -> `arm64` for upstream asset names,
- make `99-init-settings.sh` package-manager agnostic (opkg + apk) and skip custom .ipk repo on 25.12,
- update README firmware details.

**Changelog** (05-05-2024):
- add new tunnel option; neko-openclash,
- add new script cek_sms.sh for modem rakitan,
- update several packages,
- add and replace some packagas,
- replace some packages source,
- fix and tweak some script,
- update and fix bug on builder script,
- some adjustment and tweak on  builder script.

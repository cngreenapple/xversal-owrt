# What's New!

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

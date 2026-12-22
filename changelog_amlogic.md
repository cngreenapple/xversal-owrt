# What's New!

**Changelog** (22-12-2026):
- add OpenWrt 25.12.x and ImmortalWrt 25.12.x branch options (apk-based),
- bump default branch to openwrt:24.10.8 / immortalwrt:24.10.7,
- refresh branch lists: drop stale 23.05.5/24.10.0/25.12.0-rc1, add 23.05.7/24.10.8/25.12.7,
- full apk migration for 25.12: `external-package-urls.sh` and `tunnel_app.sh` pick `.apk` vs `.ipk` per branch,
- `make-build.sh`: exclude packages with no apk source on 25.12,
- fix undefined `$tags` in external package grep -> `$BRANCH`,
- fix OpenClash core download: `dev`/`premium` -> `meta`/`smart`,
- fix `tunnel_app.sh` undefined vars + passwall sourceforge feed resolution,
- fix `external-package-urls.sh` dead `dl.openwrt.ai/releases/24.10` -> `25.12`,
- fix `agh-core.sh` / `neko_core.sh` armv8 -> arm64 asset mapping,
- make `99-init-settings.sh` package-manager agnostic (opkg + apk).

**Changelog** (05-05-2024):
- add and replace some packagas,
- replace some packages source,
- fix and tweak some script,
- update and fix bug on builder script,
- some adjustment and tweak on  builder script.

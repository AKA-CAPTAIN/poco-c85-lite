# poco c85 lite

adb debloat scripts for my poco c85 (redmi 15c, codename dew) on hyperos.
no root needed. nothing is deleted for real: packages are removed for user 0
only, and every step is reversible with `scripts/restore.sh`.

## v2.0

v1 was two flat scripts. v2 splits everything into three tiers you can pick
from, keeps a protect list of what must never be touched, and logs every
action so restore always knows what to bring back.

| tier | script | removes | phone after |
|------|--------|---------|-------------|
| 1 light | `scripts/02-light.sh` | 48 packages: xiaomi ads/telemetry/store, tiktok, facebook manager, factory test tools, youtube music, android auto, wellbeing, ad services | fully usable, just cleaner |
| 2 medium | `scripts/03-medium.sh` | 20 packages: gmail, maps, youtube, photos, drive, meet, wallet, search/assistant, messages, tts, setup wizard | still usable (calls, sms, store, play services intact) |
| 3 extreme | `scripts/04-extreme.sh` | 18 packages: play services, play store, dialer, contacts, gallery, file manager, sms app, xiaomi cloud | a shell. many apps stop working. wipe-only |

run them in order and stop wherever you like. each tier assumes the one
before it, but they are independent scripts.

## requirements

- usb debugging enabled, phone connected and authorized (`adb devices` shows `device`)
- adb installed: `android-tools` on arch, platform-tools on windows
- bash

## quick start

```bash
git clone https://github.com/AKA-CAPTAIN/poco-c85-lite
cd poco-c85-lite
bash scripts/01-check.sh      # what is on the phone now
bash scripts/02-light.sh      # tier 1
bash scripts/03-medium.sh     # tier 2 (optional)
bash scripts/04-extreme.sh    # tier 3 (danger zone, asks for 'yes')
bash scripts/05-tweaks.sh     # animations off, caches trimmed (optional)
```

bring everything back:

```bash
bash scripts/restore.sh       # all tiers
bash scripts/restore.sh light # or one tier only
```

## how it works

`pm uninstall --user 0 <pkg>` removes the package for the current user only.
the system partition keeps the original apk, which is why
`cmd package install-existing <pkg>` restores it instantly, with its data.

`lists/protect.txt` documents the packages the scripts deliberately leave
alone: systemui, launcher, settings, keyboard, telephony, webview, permission
controller, security center. removing those is how you brick a phone.

## results on my device

measured on the same phone before/after tier 1+2+3:

- packages: 367 -> 283
- running tasks: 820 -> 769
- ram used: 5.65 gb -> 5.2 gb (8 gb device)

## warnings

- tier 3 removes play services and the dialer. calls, store, and most apps die.
  do not run it unless you can wipe the phone.
- xiaomi account / find-device can complicate things if the phone is signed in.
  sign out first if you plan to go extreme.
- tested on my own poco c85 on hyperos 3 (android 16). may not fit other xiaomi models.
- never mix this with flashing tools. it only touches user-space packages.

## license

MIT

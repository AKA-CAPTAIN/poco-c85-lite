# poco c85 lite

scripts that remove ads, tracking and preinstalled apps from my poco c85 (hyperos). no root needed, and everything can be undone.

## run (this)

```bash
adb devices
bash scripts/debloat.sh
```

the first line must show your phone as `device`. if it says `unauthorized`, accept the popup on the phone (and enable usb debugging first).
the second line removes the packages. run `bash scripts/debloat2.sh` for the second pass.
to bring everything back, run `bash scripts/restore.sh`.
you need adb on the computer: android-tools on arch, platform-tools on windows.

## what it does

- removes packages for your user only, never the core system
- leaves your files and your apps' data untouched
- tested on my own poco c85. it may not fit every xiaomi phone, so read the list before running it

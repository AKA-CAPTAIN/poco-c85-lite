# POCO C85 Lite

My POCO C85 felt heavy out of the box: ads inside system apps, telemetry
services running all the time, preinstalled apps I never asked for. So I
went through it with ADB and removed what could be removed without root.
These are the scripts I used.

**Tested on my own POCO C85** (HyperOS 3, Android 16). I honestly don't
know if this fits every Xiaomi phone or every HyperOS version - check
the package names against your device before running it.

## What it does

- Removes packages **for user 0 only** (your user): ad and analytics
  services, Xiaomi store and content apps, Google and Facebook preloads.
- Leaves the core alone: launcher, settings, dialer, SMS, Play services,
  webview, system providers.
- No root, no bootloader unlock, no custom ROM.
- Your files and your apps' data are not touched.
- Everything is reversible: `scripts/restore.sh` brings all removed
  packages back.

## Requirements

- A computer with `adb` (Windows, or any Linux distro)
- A USB cable
- The phone, of course

## Step by step

### 1. Prepare the phone

1. Settings -> About phone -> tap **OS version** seven times. Developer
   options are now enabled.
2. Settings -> Additional settings -> **Developer options** -> turn on
   **USB debugging**.
3. Connect the phone to the computer and tap **Allow** on the popup
   ("Always allow from this computer" is handy).

### 2. Install adb on the computer

**Windows**: download *SDK Platform-Tools* from the Android developer
site, extract the zip, open PowerShell in that folder.

**Linux (Arch, CachyOS, Manjaro...)**:

```bash
sudo pacman -S android-tools android-udev
```

**Linux (Debian, Ubuntu, Mint...)**:

```bash
sudo apt install adb
```

### 3. Check that the phone is seen

```bash
adb devices
```

You want a line ending with `device`. If it says `unauthorized`, accept
the popup on the phone again. If the list is empty, try another cable
or enable the USB debugging toggle again.

### 4. Run the cleanup

```bash
bash scripts/debloat.sh
bash scripts/debloat2.sh
```

The first script prints what it removes or skips, and writes a log in
`backup/actions.log` on your machine. The second one is a short extra
pass with more Google/Xiaomi packages.

### 5. (Optional) check how it looks

Open a few apps: launcher, settings, phone, messages, Play Store. If
something you use disappeared, restore it (next step) or reinstall it
from the Play Store.

### 6. Undo anything

```bash
bash scripts/restore.sh
```

This reinstalls every package the scripts removed. Nothing was deleted
from the system partition, so this works even after a reboot.

## What can't be done without root

- freezing system packages for all users
- changing global settings (animation scales and so on) - HyperOS
  blocks the shell from writing them
- ad blocking at the hosts level, deep service control

For those you need an unlocked bootloader, and on HyperOS that is a long
story (and unlocking wipes the phone and can break banking apps). ADB
debloating gets you most of the practical benefit without any of that.

## If something goes wrong

Reboot into the system, connect the cable and run `scripts/restore.sh`.
Worst case, a factory reset from recovery brings everything back - but I
never needed it, and I removed 60+ packages.

## Please note

- Only run this on a phone that you own.
- Read the scripts before running them. They are short on purpose.
- If you're not comfortable with a terminal, ask a tech-savvy friend to
  do it, or paste the scripts to any AI/forum for review first.

## License

MIT - Copyright (c) 2026 [AKA-CAPTAIN](https://github.com/AKA-CAPTAIN)

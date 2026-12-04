# Horizon AOSP Emulator & Headless Android 11 Setup

This project contains patches, configuration templates, native hook stubs, and automation scripts to build a custom AOSP Android Emulator environment tailored for Horizon / Minecraft PE with raw mouse capture and near-instant launch times.

## Architecture Overview

```
Host (Windows)                                        Guest (Android 11 x86_64)
+------------------------------------+                +------------------------------------+
| EmulatorQtWindow                   |                | Horizon / libminecraftpe.so        |
| - BlankCursor + QCursor::setPos    |                | - Hook ClientInstance::grabMouse   |
| - QUdpSocket (127.0.0.1:29999)     |<--- UDP 1 byte-| - Send 0x01 / 0x00 to 10.0.2.2:29999|
| - Raw relative deltas (dx, dy)     |   (seamless)   |                                    |
+------------------------------------+                +------------------------------------+
| QEMU Virtio-9p (local fsdev)       |<=== virtio ===>| Mount /mnt/horizon_host (msize=512k)|
| Host folder: C:\Horizon\...        |                | Bind-mounts into /data/media/0/... |
+------------------------------------+                +------------------------------------+
```

## Directory Structure

```
horizon-emulator/
├── patches/
│	├── emulator-qt-window.patch   # Mouse grab, cursor centering, UDP command receiver
│	├── tool-window.patch          # Suppresses side emulator toolbar
│	└── user-events-qemu.patch     # Enforces relative mouse event routing (EV_REL)
├── android/
│	├── avd/
│	│	└── config.ini.template    # Trackball, no touchscreen, GPU Angle Indirect
│	├── init/
│	│	├── horizon_mount.rc       # Init service definition
│	│	└── horizon_init.sh        # Virtio-9p mount and namespace propagation script
│	└── hooks/
│		├── HorizonMouseGrabHook.cpp # Native C++ hook for libminecraftpe.so
│		└── HorizonPointerBridge.java # Android View pointer capture bridge
├── scripts/
│	├── 01_create_avd.ps1          # SDK install and AVD creation
│	├── 02_provision_system.ps1    # Root remount, Kiosk setup, APK install, init script push
│	├── 03_create_snapshot.ps1     # Snapshot creation for 2-second launches
│	└── run_emulator.ps1           # Production launcher with 9p share and snapshot
└── apks/                          # Storage for Horizon and optional WebView APKs
```

## Part 1: Emulator Source Patches (`external/qemu`)

Apply the patches in the AOSP `platform/external/qemu` repository:

1. `patches/emulator-qt-window.patch`:
   - Adds `mMouseGrabbed` tracking and `QUdpSocket` listening on `127.0.0.1:29999`.
   - Re-centers the cursor with `QCursor::setPos(center)` on mouse move.
   - Generates relative motion events without absolute touch scaling.
2. `patches/tool-window.patch`:
   - Suppresses `ToolWindow::show()` so the emulator frame and side buttons never show up.
3. `patches/user-events-qemu.patch`:
   - Ensures that when relative coordinates are present, events pass through `user_event_mouse()` (translating to `kbd_mouse_event` with `EV_REL`) rather than absolute multi-touch generic paths.

## Part 2: Headless Android 11 Provisioning

1. Run `scripts/01_create_avd.ps1` to pull the system image and initialize `horizon_client`.
2. Place `Horizon.apk` (and optionally `WebView_arm64.apk` / `WebView.apk`) into `apks/`.
3. In `Horizon.apk`'s AndroidManifest.xml, ensure the main activity includes:
   ```xml
   <category android:name="android.intent.category.HOME" />
   <category android:name="android.intent.category.DEFAULT" />
   ```
4. Run `scripts/02_provision_system.ps1` to boot with `-writable-system`, disable stock launchers (`launcher3`, `nexuslauncher`), enable full immersive mode, disable lockscreen, and install `horizon_init.sh`.
5. Once verified, run `scripts/03_create_snapshot.ps1` to store the clean state into `clean_ready`.
6. Run `scripts/run_emulator.ps1` for regular launches. The system restores in 1.5–2 seconds.

## High-Performance Virtio-9p Storage

The shared folder is mounted with `msize=524288` (512 KB), which eliminates packet overhead on large mod assets:
```sh
mount -t 9p -o trans=virtio,version=9p2000.L,nosuid,nodev,rw,msize=524288 horizon_share /mnt/horizon_host
```
The script uses `nsenter -t 1 -m` to bind mount `/mnt/horizon_host` into all storage isolation mount namespaces (`default`, `read`, `write`, and `/data/media/0`).

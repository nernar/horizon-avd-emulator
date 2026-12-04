# PowerShell script to provision the Android image (root remount, kiosk mode, 9p init scripts, APKs)
param(
	[string]$AvdName = "horizon_client",
	[string]$ApkDir = "$PSScriptRoot\..\apks",
	[string]$SdkRoot = "D:\SDK\Android"
)

$EmulatorExe = "emulator.exe"
$AdbExe = "adb.exe"

if (Test-Path "$SdkRoot\emulator\emulator.exe") {
	$EmulatorExe = "$SdkRoot\emulator\emulator.exe"
}
if (Test-Path "$SdkRoot\platform-tools\adb.exe") {
	$AdbExe = "$SdkRoot\platform-tools\adb.exe"
}

function Wait-For-Android-Ready {
	param([string]$AdbPath)
	Write-Host "Waiting for ADB device transport..."
	& $AdbPath wait-for-device

	Write-Host "Waiting for device state to become online..."
	while ($true) {
		$state = (& $AdbPath get-state 2>&1).ToString().Trim()
		if ($state -eq "device") {
			break
		}
		Start-Sleep -Seconds 2
	}

	Write-Host "Waiting for Android system boot (sys.boot_completed = 1)..."
	while ($true) {
		$boot = (& $AdbPath shell getprop sys.boot_completed 2>&1).ToString().Trim()
		if ($boot -eq "1") {
			Write-Host "Android system is fully booted and ready!"
			break
		}
		Start-Sleep -Seconds 2
	}
}

$AvdDir = "$env:USERPROFILE\.android\avd\$AvdName.avd"
if (Test-Path $AvdDir) {
	Get-ChildItem -Path $AvdDir -Filter "*.lock" | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "1. Starting emulator '$AvdName' in writable mode..."
$EmulatorProc = Start-Process -FilePath $EmulatorExe -ArgumentList "-avd", $AvdName, "-writable-system", "-feature", "-Vulkan", "-gpu", "host", "-no-snapshot-load", "-wipe-data" -PassThru

Wait-For-Android-Ready -AdbPath $AdbExe

Write-Host "2. Remounting /system partition as writable..."
& $AdbExe root
Start-Sleep -Seconds 2
$RemountOut = (& $AdbExe remount 2>&1).ToString()
Write-Host $RemountOut

if ($RemountOut -match "reboot your device") {
	Write-Host "Rebooting device to apply overlayfs..."
	& $AdbExe reboot
	Start-Sleep -Seconds 5
	Wait-For-Android-Ready -AdbPath $AdbExe
	& $AdbExe root
	Start-Sleep -Seconds 2
	& $AdbExe remount
}

Write-Host "3. Installing APKs from $ApkDir..."
if (Test-Path $ApkDir) {
	Get-ChildItem -Path $ApkDir -Filter "*.apk" | ForEach-Object {
		Write-Host "Installing $($_.Name)..."
		& $AdbExe install -r -d $_.FullName
	}
}

Write-Host "4. Configuring Kiosk / Fullscreen mode..."
& $AdbExe shell "pm disable-user --user 0 com.google.android.apps.nexuslauncher"
& $AdbExe shell "pm disable-user --user 0 com.android.launcher3"
& $AdbExe shell "settings put global policy_control immersive.full=*"
& $AdbExe shell "locksettings set-disabled true"
& $AdbExe shell "settings put system screen_off_timeout 2147483647"

Write-Host "5. Uploading virtio-9p mount service and init script..."
$MountRc = Join-Path $PSScriptRoot "..\android\init\horizon_mount.rc"
$MountSh = Join-Path $PSScriptRoot "..\android\init\horizon_init.sh"

& $AdbExe push $MountRc /system/etc/init/horizon_mount.rc
& $AdbExe push $MountSh /system/bin/horizon_init.sh
& $AdbExe shell "chmod 755 /system/bin/horizon_init.sh"
& $AdbExe shell "chmod 644 /system/etc/init/horizon_mount.rc"

Write-Host "Provisioning completed. Verify that Horizon starts automatically and test 9p mount."

# PowerShell script to create the clean ready snapshot for 2-second fast launches
param(
	[string]$SnapshotName = "clean_ready",
	[string]$SdkRoot = "D:\SDK\Android"
)

$AdbExe = "adb.exe"
if (Test-Path "$SdkRoot\platform-tools\adb.exe") {
	$AdbExe = "$SdkRoot\platform-tools\adb.exe"
}

Write-Host "Ensuring ADB device is running and responsive..."
& $AdbExe wait-for-device

Write-Host "Triggering snapshot save: '$SnapshotName'..."
& $AdbExe emu avd snapshot save $SnapshotName

Write-Host "Snapshot '$SnapshotName' saved successfully."
Write-Host "You can now terminate this emulator instance and launch with run_emulator.ps1."

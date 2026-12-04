# PowerShell script to launch the client emulator with fast snapshot and 9p mount
param(
	[string]$AvdName = "horizon_client",
	[string]$HostSharePath = "C:\Horizon\games_horizon",
	[string]$SnapshotName = "clean_ready",
	[int]$Cores = 4,
	[int]$MemoryMb = 4096,
	[string]$SdkRoot = "D:\SDK\Android",
	[switch]$ColdBoot
)

$EmulatorExe = "emulator.exe"
if (Test-Path "$SdkRoot\emulator\emulator.exe") {
	$EmulatorExe = "$SdkRoot\emulator\emulator.exe"
}

if (-not (Test-Path $HostSharePath)) {
	New-Item -ItemType Directory -Path $HostSharePath -Force | Out-Null
}

$Arguments = @(
	"-avd", $AvdName,
	"-ports", "5580,5581",
	"-gpu", "host",
	"-feature", "-Vulkan,GLESDynamicVersion,VirtioInput,-VirtioMouse,VirtioTablet",
	"-dns-server", "8.8.8.8,1.1.1.1",
	"-writable-system",
	"-no-snapshot",
	"-accel", "on",
	"-cores", $Cores.ToString(),
	"-memory", $MemoryMb.ToString()
)

$Arguments += @(
	"-qemu",
	"-fsdev", "local,id=hdev,path=$HostSharePath,security_model=none",
	"-device", "virtio-9p-pci,fsdev=hdev,mount_tag=horizon_share"
)

Write-Host "Launching emulator '$AvdName' on ports 5580,5581 with host GPU and tablet input..."
& $EmulatorExe $Arguments

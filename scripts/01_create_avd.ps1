# PowerShell script to prepare the Android SDK system image and initialize the AVD
param(
	[string]$AvdName = "horizon_client",
	[string]$SdkRoot = $env:ANDROID_HOME
)

if ([string]::IsNullOrWhiteSpace($SdkRoot) -and [string]::IsNullOrWhiteSpace($env:ANDROID_SDK_ROOT)) {
	if (Test-Path "D:\SDK\Android") {
		$SdkRoot = "D:\SDK\Android"
	} else {
		Write-Host "ANDROID_HOME or ANDROID_SDK_ROOT is not set. Looking in default local app data..."
		$SdkRoot = "$env:LOCALAPPDATA\Android\Sdk"
	}
}

if (-not (Test-Path "$SdkRoot\cmdline-tools")) {
	Write-Warning "Android SDK cmdline-tools not found at: $SdkRoot"
}

$SdkManager = Get-ChildItem -Path "$SdkRoot\cmdline-tools" -Filter "sdkmanager.bat" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
$AvdManager = Get-ChildItem -Path "$SdkRoot\cmdline-tools" -Filter "avdmanager.bat" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

if (-not (Test-Path "$SdkRoot\system-images\android-30\google_apis\x86_64")) {
	Write-Host "1. Installing required SDK components (API 30 Google APIs x86_64)..."
	if ($SdkManager) {
		$yesInput = ("y`n" * 10)
		$yesInput | & $SdkManager.FullName --sdk_root=$SdkRoot "emulator" "platform-tools" "system-images;android-30;google_apis;x86_64"
	} else {
		Write-Warning "sdkmanager.bat not found. Please install components manually if needed."
	}
} else {
	Write-Host "1. System image API 30 is already installed in $SdkRoot."
}

Write-Host "2. Creating AVD '$AvdName'..."
if ($AvdManager) {
	cmd.exe /c "echo no| `"$($AvdManager.FullName)`" create avd -n $AvdName -k `"system-images;android-30;google_apis;x86_64`" --force"
}

$AvdDir = "$env:USERPROFILE\.android\avd\$AvdName.avd"
if (Test-Path $AvdDir) {
	Write-Host "3. Applying custom config.ini to $AvdDir..."
	$TemplatePath = Join-Path $PSScriptRoot "..\android\avd\config.ini.template"
	if (Test-Path $TemplatePath) {
		Get-Content $TemplatePath | Out-File -FilePath "$AvdDir\config.ini" -Append -Encoding utf8
		Write-Host "Patched config.ini successfully."
	}
}

$HostSharePath = "C:\Horizon\games_horizon"
if (-not (Test-Path $HostSharePath)) {
	Write-Host "Creating shared host folder: $HostSharePath"
	New-Item -ItemType Directory -Path $HostSharePath -Force | Out-Null
}

Write-Host "AVD initialization completed."

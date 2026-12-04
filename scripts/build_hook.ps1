# PowerShell script to compile the native mouse grab hook using the local Android NDK
param(
	[string]$NdkRoot = "D:\SDK\Android\ndk\21.4.7075529",
	[string]$OutputDir = "$PSScriptRoot\..\android\build_hook"
)

$ClangBinDir = "$NdkRoot\toolchains\llvm\prebuilt\windows-x86_64\bin"
$Arm64Clang = "$ClangBinDir\aarch64-linux-android30-clang++.cmd"
$X86Clang = "$ClangBinDir\x86_64-linux-android30-clang++.cmd"

if (-not (Test-Path $Arm64Clang)) {
	Write-Error "NDK Clang compiler not found at: $Arm64Clang"
	exit 1
}

$SourceFile = Join-Path $PSScriptRoot "..\android\hooks\HorizonMouseGrabHook.cpp"

New-Item -ItemType Directory -Path "$OutputDir\arm64-v8a" -Force | Out-Null
New-Item -ItemType Directory -Path "$OutputDir\x86_64" -Force | Out-Null

Write-Host "Compiling HorizonMouseGrabHook for arm64-v8a..."
& $Arm64Clang -shared -fPIC -O3 $SourceFile -o "$OutputDir\arm64-v8a\libhorizon_grab.so" -llog

Write-Host "Compiling HorizonMouseGrabHook for x86_64..."
& $X86Clang -shared -fPIC -O3 $SourceFile -o "$OutputDir\x86_64\libhorizon_grab.so" -llog

Write-Host "Hook libraries built successfully in $OutputDir."

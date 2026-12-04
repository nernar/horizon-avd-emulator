# Clean reboot, provision, launch and snapshot script
$Sdk = "D:\SDK\Android"
$Adb = "$Sdk\platform-tools\adb.exe"
$Emulator = "$Sdk\emulator\emulator.exe"
$AvdDir = "$env:USERPROFILE\.android\avd\horizon_client.avd"

Write-Host "1. Остановка зависших процессов эмулятора..."
Stop-Process -Name "qemu-system-x86_64", "emulator", "crashpad_handler" -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

Write-Host "2. Удаление поврежденных дельта-файлов qcow2 и блокировок..."
Get-ChildItem -Path $AvdDir -Filter "*.lock" | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
Get-ChildItem -Path $AvdDir -Filter "*.qcow2" | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "3. Чистый запуск эмулятора (-wipe-data) на порту 5580..."
$EmuArgs = @(
	"-avd", "horizon_client",
	"-port", "5580",
	"-gpu", "host",
	"-feature", "-Vulkan",
	"-feature", "GLESDynamicVersion",
	"-feature", "VirtioInput",
	"-feature", "VirtioMouse",
	"-feature", "-VirtioTablet",
	"-dns-server", "8.8.8.8,1.1.1.1",
	"-writable-system",
	"-accel", "on",
	"-cores", "4",
	"-memory", "4096",
	"-no-snapshot",
	"-wipe-data"
)
Start-Process -FilePath $Emulator -ArgumentList $EmuArgs

Write-Host "4. Ожидание завершения чистой загрузки Android (статус device в ADB)..."
$targetDevice = "emulator-5580"
$bootCount = 0
while ($true) {
	$devs = (& $Adb devices) -join "`n"
	if ($devs -match "emulator-5580\s+device") {
		$boot = (& $Adb -s $targetDevice shell getprop sys.boot_completed 2>&1).ToString().Trim()
		if ($boot -eq "1") {
			Write-Host "`nAndroid успешно загрузился и вышел в сеть!"
			break
		}
	}
	Start-Sleep -Seconds 3
	$bootCount++
	if ($bootCount % 5 -eq 0) {
		Write-Host "Идет чистая инициализация системы... ($($bootCount * 3) сек)"
	}
}

Write-Host "5. Установка APK Horizon..."
$Apk = "C:\Users\RislaeD\Documents\Tests\horizon-emulator\apks\horizon.apk"
& $Adb -s $targetDevice install -r -d $Apk

Write-Host "6. Настройка полноэкранного режима киоска..."
& $Adb -s $targetDevice shell "settings put global policy_control immersive.full=*"
& $Adb -s $targetDevice shell "locksettings set-disabled true"
& $Adb -s $targetDevice shell "settings put system screen_off_timeout 2147483647"

Write-Host "7. Подготовка суперпользователя и перемонтирование /system..."
& $Adb -s $targetDevice root
Start-Sleep -Seconds 2
$remount = (& $Adb -s $targetDevice remount 2>&1).ToString()
Write-Host $remount

if ($remount -match "reboot") {
	Write-Host "Перезагрузка для активации overlayfs на Android 11..."
	& $Adb -s $targetDevice reboot
	Start-Sleep -Seconds 5
	while ($true) {
		$devs = (& $Adb devices) -join "`n"
		if ($devs -match "emulator-5580\s+device") { break }
		Start-Sleep -Seconds 2
	}
	& $Adb -s $targetDevice root
	Start-Sleep -Seconds 2
	& $Adb -s $targetDevice remount
}

Write-Host "8. Копирование скриптов монтирования virtio-9p..."
$MountRc = "C:\Users\RislaeD\Documents\Tests\horizon-emulator\android\init\horizon_mount.rc"
$MountSh = "C:\Users\RislaeD\Documents\Tests\horizon-emulator\android\init\horizon_init.sh"
& $Adb -s $targetDevice push $MountRc /system/etc/init/horizon_mount.rc
& $Adb -s $targetDevice push $MountSh /system/bin/horizon_init.sh
& $Adb -s $targetDevice shell "chmod 755 /system/bin/horizon_init.sh"
& $Adb -s $targetDevice shell "chmod 644 /system/etc/init/horizon_mount.rc"

Write-Host "9. Запуск активности Horizon..."
& $Adb -s $targetDevice shell am start -n com.zheka.horizon64/com.zhekasmirnov.horizon.activity.main.StartupWrapperActivity

Write-Host "`n========================================================"
Write-Host "Horizon запущен на экране эмулятора!"
Write-Host "Проверьте захват курсора мыши (клик в окно, Ctrl+M для освобождения)."
Write-Host "После загрузки главного меню Horizon нажмите ENTER в этой консоли,"
Write-Host "чтобы сохранить моментальный снимок 'clean_ready'!"
Write-Host "========================================================`n"

Read-Host "Нажмите ENTER для сохранения моментального снимка clean_ready..."

Write-Host "Сохранение моментального снимка clean_ready..."
& $Adb -s $targetDevice emu avd snapshot save clean_ready
Write-Host "`nУспешно! Снимок clean_ready зафиксирован."
Write-Host "Теперь этот эмулятор можно закрыть. Для дальнейшей игры запускайте run_emulator.ps1 (загрузка за 1.5–2 секунды)."

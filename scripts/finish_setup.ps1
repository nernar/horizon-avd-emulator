$Adb = "D:\SDK\Android\platform-tools\adb.exe"
$targetDevice = "emulator-5580"
$Apk = "C:\Users\RislaeD\Documents\Tests\horizon-emulator\apks\horizon.apk"

Write-Host "1. Проверка полной готовности Android (sys.boot_completed)..."
while ($true) {
	$boot = (& $Adb -s $targetDevice shell getprop sys.boot_completed 2>&1).ToString().Trim()
	if ($boot -eq "1") {
		Write-Host "Система полностью готова к установке приложений!"
		break
	}
	Start-Sleep -Seconds 2
}

Write-Host "2. Установка APK Horizon..."
& $Adb -s $targetDevice install -r -d $Apk

Write-Host "3. Настройка полноэкранного режима киоска..."
& $Adb -s $targetDevice shell "settings put global policy_control immersive.full=*"
& $Adb -s $targetDevice shell "locksettings set-disabled true"
& $Adb -s $targetDevice shell "settings put system screen_off_timeout 2147483647"

Write-Host "4. Отключение стандартного лаунчера для киоск-режима..."
& $Adb -s $targetDevice shell "pm disable-user --user 0 com.google.android.apps.nexuslauncher"

Write-Host "5. Запуск игры Horizon (com.zheka.horizon64)..."
& $Adb -s $targetDevice shell am start -n com.zheka.horizon64/com.zhekasmirnov.horizon.activity.main.StartupWrapperActivity

Write-Host "`n========================================================"
Write-Host "Horizon запущен на экране эмулятора!"
Write-Host "Кликните в окно эмулятора для проверки захвата курсора (Ctrl+M - отпустить)."
Write-Host "После того как игра загрузится в главное меню, нажмите ENTER в этой консоли,"
Write-Host "чтобы сохранить моментальный снимок 'clean_ready'!"
Write-Host "========================================================`n"

Read-Host "Нажмите ENTER для сохранения моментального снимка clean_ready..."

Write-Host "Сохранение моментального снимка clean_ready..."
& $Adb -s $targetDevice emu avd snapshot save clean_ready
Write-Host "`nУспешно! Снимок clean_ready зафиксирован."
Write-Host "Теперь этот эмулятор можно закрыть. Для дальнейшей игры запускайте run_emulator.ps1 (старт за 1.5–2 секунды)."

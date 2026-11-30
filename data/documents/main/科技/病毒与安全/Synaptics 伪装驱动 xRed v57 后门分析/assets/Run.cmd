@echo off
setlocal
cd /d "%~dp0"
echo ============================================
echo  XRed / Synaptics 专杀  (默认只扫描)
echo  加 -Clean 参数执行清除
echo ============================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0XRedCleaner.ps1" %*
set RC=%ERRORLEVEL%
echo.
echo ExitCode=%RC%   (0=未发现/已处理, 1=发现可疑)
pause
endlocal
exit /b %RC%

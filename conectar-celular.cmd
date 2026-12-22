@echo off
rem Enciende el backend y enlaza el celular por USB.
rem Hay que ejecutarlo de nuevo cada vez que se reconecta el cable.
cd /d "%~dp0"
set "ADB=C:\Android\Sdk\platform-tools\adb.exe"
docker compose up -d --wait db backend || goto error
echo Esperando el celular: conectalo y desbloquealo...
"%ADB%" wait-for-usb-device || goto error
"%ADB%" reverse tcp:8090 tcp:8090 || goto error
echo.
echo LISTO: ya puedes pulsar Sincronizar en la app.
pause
exit /b 0
:error
echo.
echo ERROR: revisa que Docker Desktop este abierto y el celular autorizado.
pause
exit /b 1

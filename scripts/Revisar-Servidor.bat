@echo off
rem Clic derecho sobre este archivo y "Ejecutar como administrador".
rem Solo lee la configuracion y abre un informe. No cambia nada.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Revisar-Servidor.ps1"
pause

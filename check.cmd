@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\run.ps1" -Check %*
if "%~1"=="" pause

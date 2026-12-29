@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\new.ps1" %*
if "%~1"=="" pause

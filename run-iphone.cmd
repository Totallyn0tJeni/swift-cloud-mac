@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\run.ps1" -Phone %*
if "%~1"=="" pause

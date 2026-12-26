@echo off
chcp 65001 >nul
title Yayin Paneli yardimcisi
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0yardimci.ps1"
pause

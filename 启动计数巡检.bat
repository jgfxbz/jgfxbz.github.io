@echo off
chcp 65001 >nul
title 网站计数巡检（间隔8-12分钟，关窗口即停止）
cd /d "D:\wokbuddy\2026-12-13-12-06-54\orig-site"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "D:\wokbuddy\2026-12-13-12-06-54\orig-site\count-loop.ps1"
pause

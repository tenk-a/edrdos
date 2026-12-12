@echo off
rem build.bat: Enhanced DR-DOS and the FM-11 disk images on Windows, see build.ps1 (wmake, jwasm, nasm, g++, git in PATH)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1" %*

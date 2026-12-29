@echo off
chcp 65001 >nul
start "" "%~dp0Godot\Godot_v4.8-stable_win64.exe" --path "%~dp0game" --editor

@echo off
cd /d "%~dp0godot"
rem Yeni gorsel/fontlari ice aktar (ilk acilista birkac saniye surer)
"C:\Users\kmc13\Downloads\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64.exe" --headless --path . --import
start "" "C:\Users\kmc13\Downloads\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64.exe" --path .

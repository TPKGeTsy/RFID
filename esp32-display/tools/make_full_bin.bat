@echo off
REM Builds the firmware and merges bootloader + partition table + app into ONE
REM file (full.bin) for the one-time USB flash to the OTA-capable layout.
REM Run from the esp32-display folder:  tools\make_full_bin.bat
REM Then flash full.bin at address 0x0, e.g. in Chrome:
REM   https://espressif.github.io/esptool-js/  -> Connect -> address 0x0 -> full.bin -> Program
REM After that one flash, every later update is just firmware.bin uploaded
REM on the Pi web page (tab "ESP32 update").

set PIO=%USERPROFILE%\.platformio
set BUILD=.pio\build\ttgo-t-display

call pio run || goto fail
"%PIO%\penv\Scripts\python.exe" "%PIO%\packages\tool-esptoolpy\esptool.py" --chip esp32 merge_bin -o full.bin ^
  0x1000 %BUILD%\bootloader.bin ^
  0x8000 %BUILD%\partitions.bin ^
  0xe000 "%PIO%\packages\framework-arduinoespressif32\tools\partitions\boot_app0.bin" ^
  0x10000 %BUILD%\firmware.bin || goto fail
copy /y %BUILD%\firmware.bin firmware.bin >nul
echo.
echo full.bin     = one-time USB flash at 0x0 (changes the partition table)
echo firmware.bin = later updates from the Pi web page
pause
exit /b 0
:fail
echo BUILD/MERGE FAILED
pause
exit /b 1

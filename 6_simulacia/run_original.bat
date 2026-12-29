@echo off
rem Simulates the board with the original Pravetz 8M ROM. The ROM is not part of the repository.
rem Usage: run_original.bat [path to ROM8M.bin]   (default: ..\5_firmware\ROM8M.bin)
cd /d "%~dp0"
set "ROM=%~f1"
if "%~1"=="" set "ROM=..\5_firmware\ROM8M.bin"
where iverilog >nul 2>&1 || set "PATH=C:\iverilog\bin;%PATH%"
python gen_v.py || goto fail
python orig_hex.py "%ROM%" || goto fail
iverilog -g2012 -DORIG -o pravetz_orig.vvp sim/ALU.v sim/board.v sim/cpu.v sim/tb.v sim/ttl.v || goto fail
vvp pravetz_orig.vvp +MS=1500
pause
exit /b 0
:fail
pause
exit /b 1

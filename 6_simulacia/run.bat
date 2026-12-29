@echo off
cd /d "%~dp0"
where iverilog >nul 2>&1 || set "PATH=C:\iverilog\bin;%PATH%"
python gen_v.py || (pause & exit /b 1)
iverilog -g2012 -o pravetz.vvp sim/ALU.v sim/board.v sim/cpu.v sim/tb.v sim/ttl.v
vvp pravetz.vvp +MS=1500
pause

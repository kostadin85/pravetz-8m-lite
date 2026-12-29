@echo off
cd /d "%~dp0"
python gen_v.py || (pause & exit /b 1)
iverilog -g2012 -o pravetz.vvp sim/ALU.v sim/board.v sim/cpu.v sim/tb.v sim/ttl.v
vvp pravetz.vvp +MS=1500
pause

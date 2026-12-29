#!/bin/sh
set -e
cd "$(dirname "$0")"
python3 gen_v.py
iverilog -g2012 -o pravetz.vvp sim/*.v
vvp pravetz.vvp +MS=${1:-1500}

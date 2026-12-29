#!/usr/bin/env python3
"""Сглобява 16K образ за U58 от дъмп на Правец 8M (12K, $D000-$FFFF) и проверява CRC32.
   python3 make_eprom.py "Pravetz 8M ROM.bin" u58_27128.bin
CRC стойностите са от набора prav8m в MAME (apple2.cpp)."""
import sys, zlib
CRC = [("D0", 0x6f05f949), ("D8", 0x654b6f7b), ("E0", 0x2b8d9a89),
       ("E8", 0x5719871a), ("F0", 0xe26d9d35), ("F8", 0x5bab0a46)]
src, dst = sys.argv[1], sys.argv[2]
d = open(src, "rb").read()
if len(d) == 0x4000: d = d[0x1000:]
if len(d) != 0x3000: sys.exit(f"Очаквам 12K или 16K, а файлът е {len(d)} байта")
for i, (n, c) in enumerate(CRC):
    got = zlib.crc32(d[i*0x800:(i+1)*0x800])
    print(f"${n}00  CRC {got:08x}  {'съвпада с MAME' if got == c else f'различен от MAME ({c:08x})'}")
rst = d[0x2ffc] | d[0x2ffd] << 8
print(f"RESET вектор: ${rst:04X}")
if rst < 0xD000: sys.exit("RESET векторът не сочи в ROM: редът на блоковете вероятно е грешен")
open(dst, "wb").write(b"\xff" * 0x1000 + d)
print("Записан", dst)

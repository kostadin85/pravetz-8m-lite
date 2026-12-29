"""ROM8M.bin (dump of the original 8M ROM) -> sim/rom_orig.hex for run_original.bat"""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__))
tmp = os.path.join(here, "sim", "u58_orig.bin")
make = os.path.join(here, "..", "5_firmware", "make_eprom.py")
if subprocess.call([sys.executable, "-X", "utf8", make, sys.argv[1], tmp]): sys.exit(1)
with open(tmp, "rb") as f: data = f.read()
with open(os.path.join(here, "sim", "rom_orig.hex"), "w") as f: f.write("\n".join("%02x" % b for b in data))
os.remove(tmp)

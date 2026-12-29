set -e
ca65 $1 -o /tmp/diag.o diag.s && ld65 -C diag.cfg -o /tmp/diag.bin /tmp/diag.o
python3 - "$2" "$3" <<'P'
import sys
d=bytearray(open('/tmp/diag.bin','rb').read());assert len(d)==0x3000
d[0x2ff0]=0;d[0x2ff0]=(-sum(d))&255
open(sys.argv[1],'wb').write(b'\xff'*0x1000+d)
if len(sys.argv)>2 and sys.argv[2]: open(sys.argv[2],'w').write('\n'.join('%02x'%b for b in b'\xff'*0x1000+d))
P

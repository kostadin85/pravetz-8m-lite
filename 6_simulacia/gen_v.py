import sys;sys.path.insert(0,'.')
from design import C,NETS,V,G
import re
v=lambda n:{'+5V':"vcc",'GND':"gnd"}.get(n,'n_'+re.sub(r'\W','_',n.replace('-','M')))
MOD={'SRAM512K':'SRAM','6502':'CPU','27128':'EPROM','2764':'EPROM','OSC14':'OSC14'}
OUTS=open('sim/ttl.v').read()
ports={m:set(re.findall(r'\bp(\d+)\b',b)) for m,b in re.findall(r'module (\w+)\((.*?)\);',OUTS,re.S)}
o=['`timescale 1ns/1ps','module board(input POR,FLASH,PT0,PT1,input [6:0] KB,input KBS,output VIDEO,SYNC,BLANK);','supply1 vcc;supply0 gnd;']
for n in NETS:
    if n not in(V,G): o.append(f'wire {v(n)};')
o+=['assign n_POR=POR,n_FLASH=FLASH,n_PDLO0=PT0,n_PDLO1=PT1,n_KBSTROBE=KBS,n_CASIN=1\'b0;','assign n_RESET_n=POR?1\'b0:1\'bz;','assign {n_KB6,n_KB5,n_KB4,n_KB3,n_KB2,n_KB1,n_KB0}=KB;','assign n_PB0=0,n_PB1=1,n_PB2=0;','assign VIDEO=n_VIDEO,SYNC=n_SYNC,BLANK=n_BLANK;']
for n in 'NMI_n DMA_n IRQ_n RDY RESET_n INH_n CG_A11 CG_A12'.split(): o.append(f'pullup(n_{n});')
for r,c in C.items():
    t=c['type']; m=MOD.get(t) or ('T'+t[4:] if t.startswith('74LS') else None)
    if not m: continue
    par={'27128':'#(.F("sim/rom.hex"),.N(16384))','2764':'#(.F("sim/char.hex"),.N(8192))'}.get(t,'')
    o.append(f'{m} {par} {r}('+','.join(f'.p{p}({v(n)})' for p,n in c['pins'].items() if n and p in ports[m])+');')
    miss=[p for p,n in c['pins'].items() if n and p not in ports[m] and n not in(V,G,'SO_n','VPB','BE')]
    assert not miss,(r,miss)
# multi-driver check on data bus
o.append('endmodule');open('sim/board.v','w').write('\n'.join(o))

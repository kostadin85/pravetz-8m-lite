"""Pravetz 8M Lite v0.1 (512K SRAM, Saturn 128K banks, ATX, standard parts): single source of truth for the netlist.
Base logic: Apple II+ Rev7 / Rev0 KiCad captures (BitPreserve, CC BY 4.0)."""
C={}   # ref -> dict(type,val,pins{str:net},sheet)
def chip(ref,typ,pins,sheet,val=None):
    assert ref not in C,ref
    C[ref]=dict(type=typ,val=val or typ,pins={str(k):v for k,v in pins.items()},sheet=sheet)
V='+5V';G='GND'
PWR={14:{7:G,14:V},16:{8:G,16:V},20:{10:G,20:V}}
def ls(ref,typ,n,pins,sheet):
    p=dict(PWR[n]);
    for k,v in pins.items(): p[k]=v
    chip(ref,'74LS'+typ,p,sheet)
def seq(pins,nets):
    nets=nets.split() if isinstance(nets,str) else nets
    assert len(pins)==len(nets),(pins,nets); return dict(zip(pins,nets))
A=[f'A{i}' for i in range(16)];D=[f'D{i}' for i in range(8)]
CA=[f'CA{i}' for i in range(16)];CD=[f'CD{i}' for i in range(8)]
RA=[f'RA{i}' for i in range(8)];RDO=[f'RDO{i}' for i in range(8)];LD=[f'LD{i}' for i in range(8)]

# gate packages: list of (out, in...) per unit
def g2(ref,typ,gates,sheet,nor=False):
    pos=[(1,2,3),(4,5,6),(9,10,8),(12,13,11)] if not nor else [(2,3,1),(5,6,4),(8,9,10),(11,12,13)]
    p={}
    for (a,b,y),g in zip(pos,gates):
        if g is None: p[a]=G;p[b]=G
        else: p[y],p[a],p[b]=g
    ls(ref,typ,14,p,sheet)

# ---------- 1 CLOCK / TIMING ----------
S='1_Clock'
chip('X1','OSC14',{1:'',7:G,8:'CLK14M',14:V},S,'14.31818MHz')
ls('U1','175',16,{1:V,2:'CR0',3:'COLOR_REF',4:'CR_D',5:'PH_D',6:'PHI1',7:'PHI0',9:'CLK14M',10:'PH_D',12:'PH_DD',13:'CLK7M_n',14:'CLK7M_n',15:'CLK7M'},S)
ls('U2','195',16,{1:V,2:G,3:G,4:'AX',5:'LONG_n',6:'AX',7:'RAS_n',9:'Q3',10:'CLK14M',11:'Q3_n',12:'Q3',13:'CAS_n',14:'AX',15:'RAS_n'},S)
ls('U3','153',16,{1:V,2:'PHI0',3:G,4:G,5:G,6:G,7:'',9:'PH_DD',10:'PH_D',11:'Q3_n',12:'PH_D',13:'Q3',14:'AX',15:G},S)
ls('U4','161',16,{1:V,2:'LDPS_n',3:G,4:G,5:G,6:G,7:V,9:'HPE_n',10:V,11:'H3',12:'H2',13:'H1',14:'H0',15:'HC1'},S)
ls('U5','161',16,{1:V,2:'LDPS_n',3:G,4:G,5:V,6:'VA',7:'HC1',9:'HPE_n',10:'HC1',11:'VA',12:'HPE_n',13:'H5',14:'H4',15:'HC2'},S)
ls('U6','161',16,{1:V,2:'LDPS_n',3:G,4:G,5:'HC2',6:G,7:'HC2',9:'VPE_n',10:'HC2',11:'V1',12:'V0',13:'VC',14:'VB',15:'HC3'},S)
ls('U7','161',16,{1:V,2:'LDPS_n',3:G,4:'HC3',5:'HC3',6:G,7:'HC3',9:'VPE_n',10:'HC3',11:'V5',12:'V4',13:'V3',14:'V2',15:'VTC'},S)
g2('U8','86',[('CR_D','CLK7M','CR0'),('TEXTV','INV_Q','TXSR'),('LCX','A0','A1'),('RAMOE_n','RAMWE_n',V)],S)
ls('U9','20',14,{1:'HPE',2:'CR0',4:'LDEN',5:'PHI0',6:'LONG_n', 9:'A1415',10:'LCRSEL_n',12:'KBD_n',13:V,8:'RAMRD'},S)
ls('U10','04',14,{1:'PAGE2',2:'PAGE1',3:'HPE_n',4:'HPE',5:'H5',6:'H5_n',9:'VTC',8:'VPE_n',11:'LCX',10:'LCXN',13:'DMA_n',12:'ABEN_n'},S)
g2('U11','02',[('LDEN','CAS_n','AX'),('INVS','FLA','LD7'),('GR0','MIXV','TEXT'),('LORES_n','LORES','LORES')],S,True)
g2('U12','02',[('VN','VC','V0'),('VNN','VN','VN'),('VS2','V2','VNN'),('HHN','H4','H5')],S,True)
g2('U13','02',[('VS1','V5','HHN'),('GR2_n','GR2','GR2'),('LORES','HIRESS','GR2_n'),('A2_n','A2','A2')],S,True)
ls('U14','51',14,{2:'H4',3:'H3',4:'H5',5:'H5',6:'HBL', 1:'VS1',12:'VS2',13:'VBL',9:'HBL',10:'H3',11:'H3',8:'SYNC'},S)
ls('U15','11',14,{9:'CLK7M_n',10:'PHI0',11:'LDEN',8:'LD194',3:'V2',4:'V4',5:'MIXED',6:'MIXV',1:G,2:G,13:G},S)

# ---------- 2 CPU ----------
S='2_CPU'
p={1:'VPB',21:G,8:V,2:'RDY',3:'CPHI1',4:'IRQ_n',6:'NMI_n',37:'CPHI0',38:'SO_n',40:'RESET_n',34:'CRW',5:'',7:'',35:'',36:'BE',39:''}
for i in range(12): p[9+i]=CA[i]
for i in range(4): p[22+i]=CA[12+i]
for i in range(8): p[33-i]=CD[i]
chip('U20','6502',p,S,'6502 / CM630 / W65C02S')
def buf(ref,pairs):
    q={1:'ABEN_n',15:'ABEN_n'}
    for (a,y),pr in zip([(2,3),(4,5),(6,7),(10,9),(12,11),(14,13)],pairs):
        q[a],q[y]=pr if pr else (G,'')
    ls(ref,'367',16,q,S)
P=[(CA[i],A[i]) for i in range(16)]
buf('U21',[P[9],P[8],P[7],P[5],P[6],None])
buf('U22',[P[12],P[1],P[4],P[10],P[11],P[15]])
buf('U23',[P[13],('CRW','RW'),P[2],P[3],P[0],P[14]])
q={1:'DBDIR',19:G}
for i in range(8): q[2+i]=D[i];q[18-i]=CD[i]
ls('U24','245',20,q,S)
g2('U25','08',[('CPHI0','DMA_n','PHI0'),('A1415','A14','A15'),('LCSEL','A1415','A1213'),('NOWR','A1415','LCWSEL_n')],S)
g2('U26','32',[('A1213','A12','A13'),('RWP','RW','PHI1'),('RAMWE_n','RWP','NOWR'),('DBDIR','RW','CPHI1')],S)
g2('U27','32',[('BLANK','VBL','HBL'),('RAMWP_n','RAMWE_n','CAS_n'),('LCCLK','DEVSEL0_n','A2'),('BKCLK','DEVSEL0_n','A2_n')],S)

# ---------- 3 DECODE + 16K LANGUAGE CARD ----------
S='3_Decode'
def d138(ref,abc,e1,e2,e3,outs):
    q=seq([1,2,3],abc);q.update({4:e1,5:e2,6:e3});q.update(seq([15,14,13,12,11,10,9,7],outs)); ls(ref,'138',16,q,S)
d138('U30',['A11','A12','A13'],'PHI1','PHI1','A1415',['C0C7_n','IOSTB_n']+['']*6)
d138('U31',['A8','A9','A10'],'C0C7_n','C0C7_n',V,['C0XX_n']+[f'IOSEL{i}_n' for i in range(1,8)])
d138('U32',['A4','A5','A6'],'C0XX_n','PHI1','A7',[f'DEVSEL{i}_n' for i in range(8)])
d138('U33',['A4','A5','A6'],'A7','C0XX_n','PHI0',['KBD_n','CLRSTB_n','CASOUT_n','SPKR_n','GPSTB_n','SOFTSW_n','C06X_n','C07X_n'])
ls('U34','259',16,{1:'A1',2:'A2',3:'A3',4:'TEXT',5:'MIXED',6:'PAGE2',7:'HIRESS',9:'AN0',10:'AN1',11:'AN2',12:'AN3',13:'A0',14:'SOFTSW_n',15:V},S)
# language card state: Q1=BANK1 Q2=LCRD Q3=PRE Q4=LCWE ; clocked by the trailing edge of DEVSEL0
ls('U35','175',16,{1:'RESET_n',9:'LCCLK',4:'A3',2:'BANK1',3:'',5:'LCXN',7:'LCRD',6:'LCRD_n',12:'PRE_D',10:'PRE',11:'',13:'LCWE_D',15:'LCWE',14:'LCWE_n'},S)
g2('U36','00',[('LCRSEL_n','LCSEL','LCRD'),('LCWSEL_n','LCSEL','LCWE'),('PRERD_n','PRE','RW'),('WEN','LCWE_n','PRERD_n')],S)
g2('U37','00',[('LDPS_n','PHI0','LDEN'),('RAMSEL_n','RW','RAMRD'),('RD_n','RW',V),('A13_n','A13',V)],S)
g2('U38','08',[('A12M','A12','BANKM_n'),('LCWE_D','A0','WEN'),('PRE_D','A0','RW'),('STBR_n','CLRSTB_n','RESET_n')],S)
ls('U39','20',14,{1:'LCSEL',2:'LCRD_n',4:'INH_n',5:'PHI0',6:'ROMCE_n',9:'A1415',10:'A13_n',12:'BANK1',13:V,8:'BANKM_n'},S)

# Saturn-style bank register: $C084-$C087 = banks 0-3, $C08C-$C08F = banks 4-7
ls('U86','175',16,{1:'RESET_n',9:'BKCLK',4:'A0',2:'BK0',3:'',5:'A1',7:'BK1',6:'',12:'A3',10:'BK2',11:'',13:G,15:'',14:''},S)
g2('U87','08',[('HICPU','A1415','PHI0'),('MA16','BK0','HICPU'),('MA17','BK1','HICPU'),('MA18','BK2','HICPU')],S)
# ---------- 4 RAM ----------
S='4_RAM'
va=['H0','H1','H2','SUM0','SUM1','SUM2','SUM3','V0','V1','V2','VA10','VA11','VA12','VA13','VA14',G]
ca=A[:12]+['A12M']+A[13:]
MA=[f'MA{i}' for i in range(16)]
for k in range(4):   # PHI0=0 video, PHI0=1 CPU
    n=[4*k+m for m in range(4)];q={1:'PHI0',15:G}
    for (a,b_,y),m in zip([(2,3,4),(5,6,7),(11,10,9),(14,13,12)],n): q[a]=va[m];q[b_]=ca[m];q[y]=MA[m]
    ls(f'U{40+k}','157',16,q,S)
ls('U44','283',16,{4:'SUM0',5:'H3',6:V,1:'SUM1',3:'H4',2:'V4',13:'SUM2',14:'V3',15:'H5_n',10:'SUM3',12:'H5_n',11:'V4',7:'V3',9:''},S)
ls('U45','257',16,{1:'HIRES',2:'PAGE1',3:'VA',4:'VA10',5:'PAGE2',6:'VB',7:'VA11',9:'VA13',10:'PAGE1',11:G,12:'VA12',13:'VC',14:'HBL',15:G},S)
q=seq([12,11,10,9,8,7,6,5,27,26,23,25,4,28,3,31],MA);q.update(seq([13,14,15,17,18,19,20,21],RDO));q.update({1:'MA18',2:'MA16',16:G,22:G,24:'RAMOE_n',29:'RAMWP_n',30:'MA17',32:V})
chip('U50','SRAM512K',q,S,'AS6C4008-55PCN')
q={1:'RAMWE_n',19:'RAMWE_n'}
for i,(a,y) in enumerate([(2,18),(4,16),(6,14),(8,12),(11,9),(13,7),(15,5),(17,3)]): q[a]=D[i];q[y]=RDO[i]
ls('U51','244',20,q,S)
# ---------- 5 ROM ----------
S='5_ROM'
q=seq([10,9,8,7,6,5,4,3,25,24,21,23,2,26],A[:14]);q.update(seq([11,12,13,15,16,17,18,19],D));q.update({1:V,27:V,28:V,14:G,20:'ROMCE_n',22:'RD_n'})
chip('U58','27128',q,S,'27128/27256/27512/28C256')
q=seq([10,9,8,7,6,5,4,3,25,24,21,23,2],['VA','VB','VC']+LD+['CG_A11','CG_A12'])
q.update(seq([11,12,13,15,16,17,18,19],['CG0','CG1','CG2','CG3','CG4','CG5','CG6','CG7']));q.update({1:V,27:V,28:V,14:G,20:G,22:G,26:''})
chip('U59','2764',q,S,'2764 / 28C64 chargen')
chip('JP4','HDR2',{1:'CG_A12',2:G},S,'CG BANK')
chip('R31','R',{1:V,2:'CG_A11'},S,'1k');chip('R32','R',{1:V,2:'CG_A12'},S,'1k')
# ---------- 6 VIDEO ----------
S='6_Video'
ls('U60','174',16,{1:V,2:'GR1',3:'GR0',4:'RDO2',5:'LD2',6:'RDO3',7:'LD3',9:'RAS_n',10:'LD0',11:'RDO0',12:'LD1',13:'RDO1',14:G,15:''},S)
ls('U61','174',16,{1:V,2:'GR2',3:'GR1D',4:'RDO6',5:'LD6',6:'RDO7',7:'LD7',9:'RAS_n',10:'LD4',11:'RDO4',12:'LD5',13:'RDO5',14:'GR1',15:'GR1D'},S)
ls('U62','257',16,{1:'KBD_n',2:'KB2',3:'LD2',4:'D2',5:'KB3',6:'LD3',7:'D3',9:'D0',10:'LD0',11:'KB0',12:'D1',13:'LD1',14:'KB1',15:'RAMSEL_n'},S)
ls('U63','257',16,{1:'KBD_n',2:'KB6',3:'LD6',4:'D6',5:'KBSTB',6:'LD7',7:'D7',9:'D4',10:'LD4',11:'KB4',12:'D5',13:'LD5',14:'KB5',15:'RAMSEL_n'},S)
ls('U64','166',16,{1:'INV_Q',2:'INVS',3:'CG0',4:'CG1',5:'CG2',6:'CLK7M',7:'CLK14M',9:V,10:'CG3',11:'CG4',12:'CG5',13:'TXSR',14:'CG6',15:'LDPS_n'},S)
ls('U65','194',16,{1:V,2:V,3:'LD0',4:'LD1',5:'LD2',6:'LD3',7:'GSER',9:'LD194',10:'GSH',11:'CLK14M',12:'',13:'GDOT2',14:'',15:'GDOT0'},S)
ls('U66','194',16,{1:V,2:V,3:'LD4',4:'LD5',5:'LD6',6:'LD7',7:'GHI0',9:'LD194',10:'GSH',11:'CLK14M',12:'',13:'GHI2',14:'',15:'GHI0'},S)
ls('U67','194',16,{1:V,2:V,3:'SELP0',4:'SELP1',5:'BLANK',6:'INVS',7:V,9:'LD194',10:'LD194',11:'CLK14M',12:'INV_Q',13:'BLANK_Q',14:'VSEL0',15:'VSEL1'},S)
ls('U68','257',16,{1:'LORES_n',2:'GDOT0',3:'GHI0',4:'GSER',5:'VC',6:'GR1',7:'SELP0',9:'GSH',10:'CLK7M_n',11:V,12:'SELP1',13:'LD7',14:'H0',15:G},S)
ls('U69','151',16,{1:'GDOTD',2:'GDOT0',3:'TEXTV',4:'TEXTV',5:'VMUX',6:'',7:'BLANK_Q',9:'LORES',10:'VSEL1',11:'VSEL0',12:'GHI2',13:'GHI0',14:'GDOT2',15:'GDOT0'},S)
ls('U70','74',14,{1:V,2:'VMUX',3:'CLK14M',4:V,5:'VIDEO',6:'',13:V,12:'GDOT0',11:'CLK14M',10:V,9:'GDOTD',8:''},S)
g2('U71','08',[('HIRES','HIRESS','GR2'),('VA14','HIRES','PAGE2'),('VBL','V3','V4'),('FLA','CG7','FLASH')],S)
R=lambda r,a,b,v,s:chip(r,'R',{1:a,2:b},s,v)
K=lambda r,a,b,v,s:chip(r,'C',{1:a,2:b},s,v)
R('R1','VIDEO','VSUM','1k5',S);R('R2','SYNC','VSUM','2k',S);R('R3','VSUM',G,'2k7',S);R('R4',V,'VQC','10',S)
chip('Q1','NPN',{1:'VQE',2:'VSUM',3:'VQC'},S,'2N3904')
chip('RV1','POT',{1:'VQE',2:'VWIP',3:G},S,'200');R('R5','VWIP','VOUT','27',S)
chip('J1','HDR2',{1:'VOUT',2:G},S,'VIDEO')
# ---------- 7 IO ----------
S='7_IO'
ls('U80','251',16,{1:'PB2',2:'PB1',3:'PB0',4:'CASIN',5:'D7',6:'',7:'C06X_n',9:'A2',10:'A1',11:'A0',12:G,13:G,14:'PDLO1',15:'PDLO0'},S)
ls('U81','74',14,{1:V,2:'SPKF',3:'SPKR_n',4:V,5:'SPKQ',6:'SPKF',13:V,12:'CASF',11:'CASOUT_n',10:V,9:'CASQ',8:'CASF'},S)
ls('U82','74',14,{13:'STBR_n',12:V,11:'KBSTROBE',10:V,9:'KBSTB',8:'',1:V,2:G,3:G,4:V,5:'',6:''},S)
# 556: flash oscillator + power-on reset ; 556: paddles
chip('U83','NE556',{1:'FL_DIS',2:'FL_CAP',3:'CV1',4:V,5:'FLASH',6:'FL_CAP',7:G,8:'POR_CAP',9:'POR',10:V,11:'CV2',12:'POR_CAP',13:'',14:V},S)
R('R10',V,'FL_DIS','12k',S);R('R11','FL_DIS','FL_CAP','3M3',S);K('C80','FL_CAP',G,'100n',S)
R('R12',V,'POR_CAP','2M2',S);K('C81','POR_CAP',G,'100n',S);R('R13','POR','PORB','1k',S)
chip('Q2','NPN',{1:G,2:'PORB',3:'RESET_n'},S,'2N3904')
K('C82','CV1',G,'10n',S);K('C83','CV2',G,'10n',S)
chip('U84','NE556',{1:'PT0',2:'PT0',3:'CV3',4:V,5:'PDLO0',6:'C07X_n',7:G,8:'C07X_n',9:'PDLO1',10:V,11:'CV4',12:'PT1',13:'PT1',14:V},S)
R('R14','PDL0','PT0','100',S);R('R15','PDL1','PT1','100',S);K('C84','PT0',G,'18n',S);K('C85','PT1',G,'18n',S);K('C86','CV3',G,'10n',S);K('C87','CV4',G,'10n',S)
chip('J2','DIP16S',{1:V,2:'PB0',3:'PB1',4:'PB2',5:'GPSTB_n',6:'PDL0',7:'',8:G,9:'',10:'PDL1',11:'',12:'AN3',13:'AN2',14:'AN1',15:'AN0',16:''},S,'JOYSTICK')
chip('J3','DIP16S',{1:V,2:'KBSTROBE',3:'RESET_n',4:'',5:'KB5',6:'KB4',7:'KB6',8:G,9:'CG_A11',10:'KB2',11:'KB3',12:'KB0',13:'KB1',14:'',15:'',16:''},S,'KEYBOARD 8M')
chip('U85','UA741',{1:'',2:'OPM',3:'OPP',4:'-5V',5:'',6:'OPO',7:V,8:''},S,'uA741')
K('C88','CASJ','CASC','100n',S);R('R16','CASC','OPM','12k',S);R('R17','OPM',G,'12k',S);R('R18','OPP',G,'1k',S);R('R19','OPO','OPP','1M',S);R('R20','OPO','CASIN','12k',S)
R('R21','CASQ','CASO','12k',S);R('R22','CASO',G,'100',S)
chip('J4','HDR4',{1:'CASJ',2:G,3:'CASO',4:G},S,'CASSETTE')
K('C89','SPKQ','SPKC','100n',S);R('R23','SPKC','SPKB','47k',S);chip('D1','DIODE',{1:'SPKB',2:G},S,'1N4148')
chip('Q3','NPN',{1:G,2:'SPKB',3:'SPKD'},S,'MPSA13');R('R24','SPKD','SPKO','27',S);K('C90','SPKO',G,'100n',S)
chip('J5','HDR2',{1:'SPKO',2:V},S,'SPEAKER');chip('J6','HDR2',{1:'RESET_n',2:G},S,'RESET SW')
# ---------- 8 SLOT + POWER ----------
S='8_Slot_Power'
q={1:'IOSEL_n'}
for i in range(16): q[2+i]=A[i]
q.update({18:'RW',19:'SYNC',20:'IOSTB_n',21:'RDY',22:'DMA_n',23:'',24:'',25:V,26:G,27:'DMAIN',28:'INTIN',29:'NMI_n',30:'IRQ_n',31:'RESET_n',32:'INH_n',33:'-12V',34:'-5V',35:'COLOR_REF',36:'CLK7M',37:'Q3',38:'PHI1',39:'',40:'PHI0',41:'DEVSEL_n',50:'+12V'})
for i in range(8): q[49-i]=D[i]
chip('J7','SLOT50',q,S,'SLOT (1-7)')
chip('JP1','HDR2x7',{**{2*i-1:f'IOSEL{i}_n' for i in range(1,8)},**{2*i:'IOSEL_n' for i in range(1,8)}},S,'IOSEL 1..7')
chip('JP2','HDR2x7',{**{2*i-1:f'DEVSEL{i}_n' for i in range(1,8)},**{2*i:'DEVSEL_n' for i in range(1,8)}},S,'DEVSEL 1..7')
chip('RN1','SIP9',{1:V,2:'NMI_n',3:'DMA_n',4:'IRQ_n',5:'RDY',6:'RESET_n',7:'INH_n',8:'DMAIN',9:'INTIN'},S,'8x1k')
R('R30',V,'SO_n','4k7','2_CPU');R('R33',V,'BE','4k7','2_CPU');chip('JP5','HDR2',{1:'VPB',2:G},'2_CPU','NMOS 6502')
chip('J8','PWR5',{1:'+12V',2:'-5V',3:'-12V',4:G,5:V},S,'POWER')
chip('J9','ATX24',{1:'',2:'',3:G,4:V,5:G,6:V,7:G,8:'',9:'',10:'+12V',11:'+12V',12:'',13:'',14:'-12V',15:G,16:'PS_ON_n',17:G,18:G,19:G,20:'',21:V,22:V,23:V,24:G},S,'ATX 24')
chip('J10','HDR2',{1:'PS_ON_n',2:G},S,'ATX ON switch')
chip('Q4','REG79',{1:G,2:'-12V',3:'M5REG'},S,'79L05')
chip('JP6','HDR2',{1:'M5REG',2:'-5V'},S,'-5V from 79L05')
K('C96','-12V',G,'330n',S);K('C97','M5REG',G,'1u',S)
for i,(r) in enumerate([V,V,'+12V']): chip(f'C{91+i}','CP',{1:r,2:G},S,'47u')
chip('C94','CP',{1:G,2:'-12V'},S,'47u');chip('C95','CP',{1:G,2:'-5V'},S,'47u')
ics=[r for r in C if r[0]=='U' or r=='X1']
DEC={}
for i,r in enumerate(ics):
    c=f'C{i+1}';DEC[c]=r;K(c,V,G,'100n',S)
n=len(ics)
for r in ['+12V','-12V','-5V','-5V']:
    n+=1;K(f'C{n}',r,G,'100n',S)
assert n<80,n
NETS={}
for r,c in C.items():
    for p,nn in c['pins'].items():
        if nn: NETS.setdefault(nn,[]).append((r,p))
if __name__=='__main__':
    print(len(C),'parts',len(NETS),'nets',len(ics),'ICs')
    for k,v in NETS.items():
        if len(v)<2: print('SINGLE',k,v)

; Diagnostic EPROM for the Pravetz 8M-mini board. Original code, no Apple/Pravetz firmware inside.
        .setcpu "6502"
        .ifndef STEP
STEP    = 1
        .endif
PTR=$00
SEED=$02
ENDP=$03
ERR=$04
SCR=$06
MSGP=$08
PGS=$0A
BKERR=$0C
RUN=$0800
KBD=$C000
STB=$C010
SPK=$C030
        .segment "CODE"
reset:  sei
        cld
        ldx #$FF
        txs
        bit $C051
        bit $C054
        bit $C056
        bit $C052
        bit $C082
        bit STB
        ldx #0
        lda #$A0
cls:    sta $0400,x
        sta $0500,x
        sta $0600,x
        sta $0700,x
        inx
        bne cls
; zero page + stack, no stack use yet
        ldx #0
zp1:    txa
        sta $00,x
        eor #$FF
        sta $0100,x
        inx
        bne zp1
zp2:    txa
        cmp $00,x
        bne zpbad
        eor #$FF
        cmp $0100,x
        bne zpbad
        inx
        bne zp2
        beq zpok
zpbad:  lda #$3F            ; inverse ? in the corner, beep forever
        sta $0400
zb:     bit SPK
        ldx #0
zd:     dex
        bne zd
        beq zb
zpok:   ldx #<(m_title)
        lda #>(m_title)
        jsr print
        ldx #<(m_cyr)
        lda #>(m_cyr)
        jsr print
        ldx #<(m_zp)
        lda #>(m_zp)
        jsr print
        jsr okmsg
        .ifndef QUICK
; main RAM
        ldx #<(m_ram)
        lda #>(m_ram)
        jsr print
        lda #$08
        ldy #$C0
        jsr ramtest
        jsr result
; ROM checksum
        ldx #<(m_rom)
        lda #>(m_rom)
        jsr print
        lda #0
        sta PTR
        lda #$D0
        sta PTR+1
        ldy #0
        ldx #0
        stx ERR
        lda #0
        clc
        .if STEP=1
ck:     adc (PTR),y
        clc
        iny
        bne ck
        inc PTR+1
        ldx PTR+1
        bne ck
        .endif
        sta ERR
        jsr result
; language card test runs from RAM
        ldx #0
cp:     lda lcimg,x
        sta RUN,x
        lda lcimg+$100,x
        sta RUN+$100,x
        inx
        bne cp
        ldx #<(m_lc)
        lda #>(m_lc)
        jsr print
        lda #0
        sta BKERR
        jsr RUN
        jsr result
        ldx #<(m_bk)
        lda #>(m_bk)
        jsr print
        lda BKERR
        sta ERR
        jsr result
        .endif
        ldx #<(m_slot)
        lda #>(m_slot)
        jsr print
        lda $C600
        jsr hex
        ldx #<(m_kbd)
        lda #>(m_kbd)
        jsr print
        ldy #$40
bp:     bit SPK
        ldx #$60
bd:     dex
        bne bd
        dey
        bne bp
kl:     lda KBD
        bpl kl
        bit STB
        ldy #0
        sta (SCR),y
        inc SCR
        cmp #$C8            ; H = hi-res pattern
        beq hires
        cmp #$CC            ; L = lo-res bars, 4 text lines
        beq lores
        cmp #$D4            ; T = back to text
        bne kl
        bit $C051
        jmp kl
lores:  ldx #0
lo1:    txa
        and #$0F
        sta MSGP
        asl
        asl
        asl
        asl
        ora MSGP
        sta $0628,x
        sta $06A8,x
        sta $0728,x
        inx
        cpx #$28
        bne lo1
        bit $C050
        bit $C056
        bit $C053
        jmp kl
hires:  lda #0
        sta PTR
        lda #$20
        sta PTR+1
        ldy #0
hi1:    tya
        eor PTR+1
        sta (PTR),y
        iny
        bne hi1
        inc PTR+1
        lda PTR+1
        cmp #$40
        bne hi1
        bit $C050
        bit $C057
        bit $C053
        jmp kl

okmsg:  lda #0
        sta ERR
result: lda ERR
        bne bad
        ldx #<(m_ok)
        lda #>(m_ok)
        jmp print
bad:    ldx #<(m_bad)
        lda #>(m_bad)
        jmp print
hex:    pha
        lsr
        lsr
        lsr
        lsr
        jsr h1
        pla
        and #$0F
h1:     ora #$B0
        cmp #$BA
        bcc h2
        adc #6
h2:     ldy #0
        sta (SCR),y
        inc SCR
        rts
; string: addr lo, addr hi, text, 0 ; addr=0,0 continues at the cursor
print:  stx MSGP
        sta MSGP+1
        ldy #1
        lda (MSGP),y
        beq pc
        sta SCR+1
        dey
        lda (MSGP),y
        sta SCR
pc:     lda MSGP
        clc
        adc #2
        sta MSGP
        bcc p1
        inc MSGP+1
p1:     ldy #0
        lda (MSGP),y
        beq pe
        sta (SCR),y
        inc SCR
        inc MSGP
        bne p1
        inc MSGP+1
        bne p1
pe:     rts

; everything from here is copied to $0800 (position dependent: org RUN)
lcimg:
        .org RUN
lct:    lda #0
        sta ERR
        bit $C083           ; bank 2, read RAM, write enable (two reads)
        bit $C083
        lda #$D0
        ldy #$00
        jsr rt
        lda #$22
        sta $D123           ; bank 2 marker
        bit $C08B
        bit $C08B
        lda #$D0
        ldy #$E0
        jsr rt
        lda #$11
        sta $D123           ; bank 1 marker
        bit $C083
        bit $C083
        lda $D123
        cmp #$22
        beq l1
        inc ERR
l1:     bit $C088           ; bank 1, read RAM, write protected
        lda #$77
        sta $D123
        lda $D123
        cmp #$11
        beq l2
        inc ERR
l2:     bit $C089           ; one read only: must stay protected
        lda #$77
        sta $D123
        bit $C088
        lda $D123
        cmp #$11
        beq l3
        inc ERR
l3:     bit $C089           ; read ROM / write RAM
        bit $C089
        lda $FFFC
        cmp #<reset
        beq l4
        inc ERR
l4:     lda #$5A
        sta $FFFC
        lda $FFFC
        cmp #<reset
        beq l5
        inc ERR
l5:     bit $C088
        lda $FFFC
        cmp #$5A
        beq l6
        inc ERR
l6:     bit $C083           ; Saturn banks: write a marker in each, then read all back
        bit $C083
        ldx #7
b1:     ldy sel,x
        lda $C080,y
        txa
        ora #$B0
        sta $D234
        eor #$FF
        sta $FEED
        dex
        bpl b1
        ldx #7
b2:     ldy sel,x
        lda $C080,y
        txa
        ora #$B0
        cmp $D234
        bne b3
        eor #$FF
        cmp $FEED
        beq b4
b3:     inc BKERR
b4:     dex
        bpl b2
        bit $C084
        bit $C082
        rts
sel:    .byte 4,5,6,7,12,13,14,15
rt:     sta PGS
        sty ENDP
        lda #$A5
        jsr rp
        lda #$5A
rp:     sta SEED
        lda PGS
        sta PTR+1
        lda #0
        sta PTR
        tay
r1:     tya
        eor PTR+1
        eor SEED
        sta (PTR),y
        tya
        clc
        adc #STEP
        tay
        bne r1
        inc PTR+1
        lda PTR+1
        cmp ENDP
        bne r1
        lda PGS
        sta PTR+1
r2:     tya
        eor PTR+1
        eor SEED
        cmp (PTR),y
        beq r3
        inc ERR
        bne r3
        inc ERR
r3:     tya
        clc
        adc #STEP
        tay
        bne r2
        inc PTR+1
        lda PTR+1
        cmp ENDP
        bne r2
        rts
        .reloc
; ROM copy of the same RAM test
ramtest:
        sta PGS
        sty ENDP
        lda #0
        sta ERR
        lda #$A5
        jsr q0
        lda #$5A
q0:     sta SEED
        lda PGS
        sta PTR+1
        lda #0
        sta PTR
        tay
q1:     tya
        eor PTR+1
        eor SEED
        sta (PTR),y
        tya
        clc
        adc #STEP
        tay
        bne q1
        inc PTR+1
        lda PTR+1
        cmp ENDP
        bne q1
        lda PGS
        sta PTR+1
q2:     tya
        eor PTR+1
        eor SEED
        cmp (PTR),y
        beq q3
        inc ERR
        bne q3
        inc ERR
q3:     tya
        clc
        adc #STEP
        tay
        bne q2
        inc PTR+1
        lda PTR+1
        cmp ENDP
        bne q2
        rts
irq:    rti
        .macro str s
        .repeat .strlen(s),i
        .byte .strat(s,i)|$80
        .endrep
        .byte 0
        .endmacro
m_title:.word $0400
        str "PRAVETZ 8M REV D  DIAGNOSTIC ROM"
m_cyr:  .word $0480
        .byte $F0,$F2,$E1,$F7,$E5,$E3,$A0,$B8,$ED,$AD,$ED,$E9,$EE,$E9,0
m_zp:   .word $0580
        str "ZERO PAGE/STACK  "
m_ram:  .word $0600
        str "RAM 0800-BFFF    "
m_rom:  .word $0680
        str "ROM D000-FFFF    "
m_lc:   .word $0700
        str "16K CARD D000    "
m_bk:   .word $0780
        str "BANKS 8X16K      "
m_slot: .word $0428
        str "C600 READS       "
m_kbd:  .word $0528
        str "KEYS (H,L,T): "
m_ok:   .word 0
        str "OK"
m_bad:  .word 0
        str "FAIL"
        .segment "SUM"
sum:    .byte 0
        .segment "VEC"
        .word irq,reset,irq

.text
.globl _initGraph, _finishGraph, _clearScreen, _putText, _getFrameCount, _setOnFrame
.globl _drawSprite, _copySprite, _pauseGraph

rsk2 = 0176674
rdk2 = rsk2+2

pplen = (pp.end - pp.beg) >> 1

mp:
            .byte   0
command:    .byte   01
            .word   032
addrPP:     .word   0
addrCP:     .word   pplen
WORDS:      .word   pplen
.even

PxlAddr:      .word 0
PxClr:        .word 0
PxShift:      .word 0
offsetV:      .word 0

addr_from:    .word 0
addr_to:      .word 0
addr_spr:     .word 0

CharAddresses: .fill 80, 2, 0

running_proc: .word 0
paused:       .word 0
copyDone:     .word 0
/* running_proc bits used by light_libgraph:
   04       - ClearScreenPPU
   02000    - PutTextPPU
   020000   - DrawSpritePPU
   0100000  - stop MainPPU (finishGraph / pauseGraph)
*/

SavePS:       .word 0
FrameCount:   .word 0
FrameIntOld:  .word 0
FramePSWOld:  .word 0
OnFrameEvent: .word 0
finished:     .word 0

FntTable:     .word 0117430
LineTable:    .fill 286, 2, 0

.macro mput adrmp
    jsr r2, pp_mput
    .word \adrmp
.endm

//=============================================================================
pp_mput:
    jsr pc, 5f
1:
    jsr pc, 4f
    cmp r2, $2f
    beq 3f
    clrb @-(r2)
    jsr r2, 1b
    .word -1
2:
    tstb @(r2)+
3:
    rts r2
4:
    mov pc, -(sp)
    movb (r2)+, @$rdk2
5:
    tstb @$rsk2
    bpl 5b
    rts pc
//=============================================================================

.macro PatchAddressesLabels AddrLabel, LabelPPU
    mov \AddrLabel, r0
    clc
    ror r0
    mov r0, \LabelPPU
.endm

_initGraph:
    jsr pc, InitLineTable

    PatchAddressesLabels $PxlAddr,       PixelAddrLabel
    PatchAddressesLabels $PxShift,       PixelShiftLabel
    PatchAddressesLabels $PxClr,         PixelColorLabel
    PatchAddressesLabels $offsetV,       OffsetVLabel
    PatchAddressesLabels $running_proc,  RunProcLabel
    PatchAddressesLabels $CharAddresses, CharAddressesLabel
    PatchAddressesLabels $addr_spr,      addr_sprLabel

    mput mp
    bne 1f

    movb $020, command
    mov $pp.beg, addrCP
    mput mp
    bne 1f

    movb $030, command
    mput mp

    mfps SavePS
    mtps $0340
    mov @$0100, FrameIntOld
    mov @$0102, FramePSWOld
    mov $FrameInt, @$0100
    mov $0200, @$0102
    mtps SavePS    

    mov $1, r0
    rts pc

1:
    mov $0, r0
    rts pc

InitLineTable:
    clr r0
    clr r1
1:
    mov r0, LineTable(r1)
    add $80, r0
    add $2, r1
    cmp r1, $(286 * 2)
    blt 1b
    rts pc

_finishGraph:
    mfps SavePS
    mtps $0340
    mov FrameIntOld, @$0100
    mov FramePSWOld, @$0102
    clr OnFrameEvent
    mtps SavePS

    bis $0100000, running_proc

    mov addrPP, -(sp)
    mov @sp, r0
    add $(FinishGraphPPU - pp.beg), r0
    movb $030, command
    mov r0, addrPP
    mput mp
    mov (sp)+, addrPP
1:
    tst finished
    beq 1b

    movb $2, command
    mput mp
    rts pc

_clearScreen:
    bis $04, running_proc
1:
    bit $04, running_proc
    bne 1b
    rts pc

_drawSprite:
    mov r2, -(sp)
    mov 4(sp), r0          // x
    mov 6(sp), r1          // y

    asl r1
    mov LineTable(r1), r1
    asr r0
    asr r0
    asr r0
    add r1, r0
    add offsetV, r0
    mov r0, PxlAddr

    mov 8(sp), addr_spr

    bis $020000, running_proc
1:
    bit $020000, running_proc
    bne 1b

    mov (sp)+, r2
    rts pc

_copySprite:
    mov 2(sp), addr_from
    mov 4(sp), addr_to
    clr copyDone

    mov addrPP, -(sp)
    mov @sp, r1
    add $(copySpritePPU - pp.beg), r1
    movb $030, command
    mov r1, addrPP
    mput mp
    mov (sp)+, addrPP
1:
    tst copyDone
    beq 1b
    rts pc

_pauseGraph:
    mov 2(sp), r0
    cmp paused, r0
    beq 3f
    tst r0
    beq 2f
    bis $0100000, running_proc
4:
    bit $0100000, running_proc
    bne 4b
    br 3f
2:
    mov addrPP, -(sp)
    mov @sp, r1
    add $(MainPPU - pp.beg), r1
    movb $030, command
    mov r1, addrPP
    mput mp
    mov (sp)+, addrPP
3:
    mov r0, paused
    rts pc

.macro mul11
    mov r1, r2
    asl r1
    asl r1
    add r2, r1
    asl r1
    add r2, r1
.endm

_putText:
    mov r2, -(sp)
    mov r3, -(sp)
    mov r4, -(sp)

    mov 14(sp), PxClr      // color
    mov 8(sp), r0          // string
    mov 10(sp), r1         // x
    mov 12(sp), r2         // y

    mov r1, r3
    bic $0b1111111111111000, r3
    mov r3, PxShift

    asl r2
    mov LineTable(r2), r2
    asr r1
    asr r1
    asr r1
    add r1, r2
    add offsetV, r2
    mov r2, PxlAddr

    mov FntTable, r3
    mov $CharAddresses, r4
1:
    clr r1
    bisb (r0)+, r1
    beq 3f
    mul11
    add r3, r1
    mov r1, (r4)+
    br 1b
3:
    clr (r4)

    bis $02000, running_proc
1000:
    bit $02000, running_proc
    bne 1000b

    mov (sp)+, r4
    mov (sp)+, r3
    mov (sp)+, r2
    rts pc

_getFrameCount:
    mov FrameCount, r0
    rts pc

_setOnFrame:
    mov 2(sp), OnFrameEvent
    rts pc

//=============================================================================
FrameInt:
    mfps -(sp)
    mov r0, -(sp)
    inc FrameCount

    tst OnFrameEvent
    beq 1f
    jsr pc, @OnFrameEvent
1:
    mov (sp)+, r0
    mtps (sp)+
    jmp @FrameIntOld
//=============================================================================

pp.beg:
    RunProcLabel = . + 2
    mov $0, RunProcPPU
    PixelAddrLabel = . + 2
    mov $0, PixelAddr
    PixelColorLabel = . + 2
    mov $0, PixelColor
    PixelShiftLabel = . + 2
    mov $0, PixelShift
    addr_sprLabel = . + 2
    mov $0, addr_sprPPU

    mov @$02476, r0
    mov @r0, offsetVPPU

    mov @$02462, modeScreenPPU
    mov $7, @$02462

    mov $0177010, r4
    mov $0177014, r5

    OffsetVLabel = . + 2
    mov $0, @r4
    mov offsetVPPU, @r5

    mov $81, @$023156

    mov @$02470, rp0
    mov @$02472, rp2

    jsr pc, MainPPU
    rts pc

copySpritePPU:
    mov $0177010, r4
    mov $0177014, r5

    mov $addr_to, r0
    clc
    ror r0
    mov r0, @r4
    mov @r5, r1          // destination in PPU memory
    dec @r4
    mov @r5, @r4         // RA = addr_from (video address)

    mov $0177012, r3
    mov $11, r2
1:
    mov @r5, (r1)+
    mov @r3, (r1)+
    add $80, @r4
    sob r2, 1b

    mov $copyDone, r0
    clc
    ror r0
    mov r0, @$0177010
    mov $1, @$0177014
    rts pc

MainPPU:
    mov $0177010, r4
    mov $0177014, r5

    mov RunProcPPU, @r4
    mov @r5, -(sp)

    bmi 100f

    bit $04, (sp)
    beq 1f
    jsr pc, ClearScreenPPU
    mov RunProcPPU, @r4
    bic $04, @r5
1:
    bit $02000, (sp)
    beq 2f
    jmp PutTextPPU
end_puttext:
    mov RunProcPPU, @r4
    bic $02000, @r5
2:
    bit $020000, (sp)
    beq 3f
    jmp DrawSpritePPU
end_drawsprite:
    mov RunProcPPU, @r4
    bic $020000, @r5
3:
    tst (sp)+
    jmp MainPPU

100:
    tst (sp)+
    mov RunProcPPU, @r4
    bic $0100000, @r5
    rts pc

ClearScreenPPU:
    mov $0177020, r1
    clr (r1)+
    clr (r1)+

    mov $0100000, @r4
    mov $(80 * 286), r2
1:
    clr @r1
    inc @r4
    sob r2, 1b
    rts pc

FinishGraphPPU:
    mov modeScreenPPU, @$02462
    mov rp0, @$02470
    mov rp2, @$02472

    mov $finished, r0
    clc
    ror r0
    mov r0, @$0177010
    mov $1, @$0177014
    rts pc

// 8x11 sprite draw (one T-word per row, 4 bytes per row in sprite data)
DrawSpritePPU:
    mov PixelAddr, @r4
    mov @r5, r0
    mov addr_sprPPU, @r4
    mov @r5, r1

    mov $0177012, r3
    mov $11, r2
    mov r0, @r4
1:
    mov (r1)+, @r5
    mov (r1)+, @r3
    add $80, @r4
    sob r2, 1b
    jmp end_drawsprite

// Opaque PutTextPPU: each character cell is first filled with black,
// then the glyph is drawn in the requested color.
PutTextPPU:
    mov r5, -(sp)          // save window data register 0177014

    mov PixelAddr, @r4
    mov @r5, r0            // base VRAM byte address
    mov r0, textBase
    mov PixelShift, @r4
    mov @r5, shftmp        // shift 0..7
    mov PixelColor, @r4
    mov @r5, textColor     // foreground color

    mov $0177024, r5       // video data port

    CharAddressesLabel = . + 2
    mov $0, -(sp)          // iterator over CharAddresses (patched address>>1)
    mov (sp), charBase

    // ---- pass 1: opaque black background ----
    mov $0, @$0177016

    tst shftmp
    beq bg_fast

    // generic shifted path: mask = 0377 << shift
    mov $0377, r3
    ash shftmp, r3
bg_gen_loop:
    mov (sp), @r4
    mov @$0177014, r1
    beq bg_done
    mov r0, -(sp)
    mov $11, r2
bg_gen_row:
    mov r0, @r4
    movb r3, @r5
    swab r3
    inc @r4
    movb r3, @r5
    swab r3
    add $80, r0
    sob r2, bg_gen_row
    mov (sp)+, r0
    inc r0
    inc (sp)
    br bg_gen_loop

bg_fast:
    // shift == 0: one byte per row is enough
    mov $0377, r3
bg_fast_loop:
    mov (sp), @r4
    mov @$0177014, r1
    beq bg_done
    mov r0, -(sp)
    mov $11, r2
bg_fast_row:
    mov r0, @r4
    movb r3, @r5
    add $80, r0
    sob r2, bg_fast_row
    mov (sp)+, r0
    inc r0
    inc (sp)
    br bg_fast_loop

bg_done:
    mov charBase, (sp)     // reset iterator
    mov textBase, r0       // reset VRAM address for glyph pass

    // ---- pass 2: foreground glyphs ----
    mov textColor, @$0177016

    tst shftmp
    beq fg_fast

fg_gen_loop:
    mov (sp), @r4
    mov @$0177014, r1
    beq fg_done
    mov r0, -(sp)
    mov $11, r2
fg_gen_row:
    clr r3
    bisb (r1)+, r3
    ash shftmp, r3
    mov r0, @r4
    movb r3, @r5
    swab r3
    inc @r4
    movb r3, @r5
    add $80, r0
    sob r2, fg_gen_row
    mov (sp)+, r0
    inc r0
    inc (sp)
    br fg_gen_loop

fg_fast:
    // shift == 0: one byte per row is enough
fg_fast_loop:
    mov (sp), @r4
    mov @$0177014, r1
    beq fg_done
    mov r0, -(sp)
    mov $11, r2
fg_fast_row:
    clr r3
    bisb (r1)+, r3
    mov r0, @r4
    movb r3, @r5
    add $80, r0
    sob r2, fg_fast_row
    mov (sp)+, r0
    inc r0
    inc (sp)
    br fg_fast_loop

fg_done:
    tst (sp)+
    mov (sp)+, r5
    jmp end_puttext

// PPU data
offsetVPPU:   .word 0
modeScreenPPU: .word 0
rp0:          .word 0
rp2:          .word 0
shftmp:       .word 0
textColor:    .word 0
textBase:     .word 0
charBase:     .word 0

RunProcPPU:   .word 0
PixelAddr:    .word 0
PixelColor:   .word 0
PixelShift:   .word 0
addr_sprPPU:  .word 0

pp.end:

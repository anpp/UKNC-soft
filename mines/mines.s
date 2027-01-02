	.text
	.section	.rodata
LC_0:
	.byte 033,045,041,063,014,0
	.section	.text.resetScreen,"ax",@progbits
	.even
_resetScreen:
	mov	r2,-(sp)
	mov	r3,-(sp)
	movb	@$-0214,r3
	movb	$033,r2
	mov	$LC_0,r1
	mov	$05,r0
L_4:
	tstb	r3
	bge	L_3
	inc	r1
	movb	r2,@$-0212
	movb	(r1),r2
	sob	r0,L_4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_3:
	br	L_3
	.section	.text.OnMouseEvent,"ax",@progbits
	.even
	.globl	_OnMouseEvent
_OnMouseEvent:
	mov	_currentState,r0
	cmp	r0,$03
	beq	L_7
	mov	02(sp),_pendingX
	mov	04(sp),_pendingY
	movb	06(sp),_pendingLeft
	movb	$01,_hasPendingClick
	movb	010(sp),_pendingDown
L_7:
	rts	pc
	.section	.text.OnKeyEvent,"ax",@progbits
	.even
	.globl	_OnKeyEvent
_OnKeyEvent:
	add	$-04,sp
	cmpb	010(sp),$06
	beq	L_18
	cmpb	010(sp),$0113
	beq	L_19
L_12:
	add	$04,sp
	rts	pc
L_19:
	tstb	06(sp)
	bne	L_12
	mov	_palette,r0
	mov	_palette+02,r1
	tst	r0
	bne	L_20
	tst	r1
	cln
L_20:
	bne	L_17
	mov	$-0604,-(sp)
	mov	$-062550,-(sp)
	jsr	pc,_setPalette
	mov	r0,_palette
	mov	r1,_palette+02
	add	$04,sp
	br	L_12
L_18:
	tstb	06(sp)
	bne	L_12
	mov	_currentState,r0
	tst	r0
	beq	L_15
	cmp	r0,$01
	bne	L_12
	clr	_currentState
	br	L_12
L_17:
	mov	_palette,(sp)
	mov	_palette+02,02(sp)
	mov	_palette,r0
	mov	_palette+02,r1
	mov	02(sp),-(sp)
	clc
	ror	r0
	ror	r1
	ashc	$-017,r0	
	mov	r1,-(sp)
	jsr	pc,_setPalette
	mov	r0,_palette
	mov	r1,_palette+02
	add	$04,sp
	br	L_12
L_15:
	mov	$02,_currentState
	br	L_12
	.section	.text.OnFrameEvent,"ax",@progbits
	.even
	.globl	_OnFrameEvent
_OnFrameEvent:
	mov	_frameCounter,r0
	inc	r0
	mov	r0,_frameCounter
	mov	_shakeStep,r0
	tst	r0
	blt	L_21
	mov	_shakeStep,r0
	cmp	r0,$027
	bgt	L_23
	mov	_shakeStep,r0
	asl	r0
	mov	_shakePattern(r0),-(sp)
	jsr	pc,_setScreenShift
	mov	_shakeStep,r0
	inc	r0
	mov	r0,_shakeStep
	add	$02,sp
	rts	pc
L_23:
	clr	-(sp)
	jsr	pc,_setScreenShift
	mov	$-01,_shakeStep
	clr	-(sp)
	jsr	pc,_setOnFrame
	clr	_frameCounter
	add	$04,sp
L_21:
	rts	pc
	.section	.text.rect.constprop.0,"ax",@progbits
	.even
_rect.constprop.0:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	mov	r0,r2
	mov	r1,r3
	mov	012(sp),r5
	clr	-(sp)
	mov	016(sp),-(sp)
	mov	r0,-(sp)
	mov	r1,-(sp)
	mov	r0,-(sp)
	mov	$_fillRect,r4
	jsr	pc,(r4)
	clr	-(sp)
	mov	r3,-(sp)
	mov	r5,-(sp)
	mov	r3,-(sp)
	mov	r2,-(sp)
	jsr	pc,(r4)
	clr	-(sp)
	mov	042(sp),-(sp)
	mov	r5,-(sp)
	mov	r3,-(sp)
	mov	r5,-(sp)
	jsr	pc,(r4)
	clr	-(sp)
	mov	054(sp),-(sp)
	mov	r5,-(sp)
	mov	060(sp),-(sp)
	mov	r2,-(sp)
	jsr	pc,(r4)
	add	$050,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
	.section	.text.random_init,"ax",@progbits
	.even
	.globl	_random_init
_random_init:
	mov	02(sp),r0
	mov	04(sp),r1
	tst	r0
	bne	L_28
	tst	r1
	cln
L_28:
	bne	L_26
	mov	$-066452,r0
	mov	$-071536,r1
L_26:
	mov	r0,_g_seed
	mov	r1,_g_seed+02
	rts	pc
	.section	.text.random_range,"ax",@progbits
	.even
	.globl	_random_range
_random_range:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-014,sp
	mov	030(sp),r4
	cmp	026(sp),r4
	blos	L_30
	mov	026(sp),r0
	mov	r4,026(sp)
	mov	r0,r4
L_30:
	mov	r4,r1
	clr	r0
	clr	r2
	mov	$01,r3
	add	r0,r2
	add	r1,r3
	adc	r2
	mov	r2,04(sp)
	mov	r3,06(sp)
	mov	026(sp),02(sp)
	clr	(sp)
	sub	(sp),r2
	sub	02(sp),r3
	sbc	r2
	mov	r2,010(sp)
	mov	r3,012(sp)
	mov	_g_seed,r0
	mov	_g_seed+02,r1
	ashc	$015,r0	
	mov	_g_seed,r4
	xor	r0,r4
	mov	_g_seed+02,r5
	xor	r1,r5
	mov	r4,r0
	mov	r5,r1
	clc
	ror	r0
	ror	r1
	ashc	$-020,r0	
	mov	r0,r2
	xor	r4,r2
	mov	r1,r3
	xor	r5,r3
	mov	r2,r0
	mov	r3,r1
	ashc	$05,r0	
	mov	r0,r4
	xor	r2,r4
	mov	r1,r5
	xor	r3,r5
	mov	r5,r0
	cmp	04(sp),(sp)
	bne	L_33
	cmp	06(sp),02(sp)
	cln
	clv
	bcc	L_33
	sen
L_33:
	beq	L_32
	mov	012(sp),-(sp)
	mov	012(sp),-(sp)
	mov	r5,-(sp)
	mov	r4,-(sp)
	jsr	pc,___umodsi3
	add	$010,sp
	mov	026(sp),r0
	add	r1,r0
L_32:
	mov	r4,_g_seed
	mov	r5,_g_seed+02
	add	$014,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
	.section	.text.Cell_isMine,"ax",@progbits
	.even
	.globl	_Cell_isMine
_Cell_isMine:
	movb	@02(sp),r0
	bicb	$-02,r0
	rts	pc
	.section	.text.Cell_isOpen,"ax",@progbits
	.even
	.globl	_Cell_isOpen
_Cell_isOpen:
	movb	@02(sp),r0
	clc
	rorb	r0
	bicb	$-02,r0
	rts	pc
	.section	.text.Cell_isFlagged,"ax",@progbits
	.even
	.globl	_Cell_isFlagged
_Cell_isFlagged:
	movb	@02(sp),r0
	clc
	rorb	r0
	asrb	r0
	bicb	$-02,r0
	rts	pc
	.section	.text.Cell_getNeighborMines,"ax",@progbits
	.even
	.globl	_Cell_getNeighborMines
_Cell_getNeighborMines:
	movb	@02(sp),r0
	clc
	rorb	r0
	asrb	r0
	asrb	r0
	bicb	$-020,r0
	rts	pc
	.section	.text.Cell_setMine,"ax",@progbits
	.even
	.globl	_Cell_setMine
_Cell_setMine:
	movb	04(sp),r0
	bicb	$-02,r0
	movb	@02(sp),r1
	bicb	$01,r1
	bisb	r0,r1
	movb	r1,@02(sp)
	rts	pc
	.section	.text.Cell_setOpen,"ax",@progbits
	.even
	.globl	_Cell_setOpen
_Cell_setOpen:
	movb	04(sp),r0
	bicb	$-02,r0
	aslb	r0
	movb	@02(sp),r1
	bicb	$02,r1
	bisb	r0,r1
	movb	r1,@02(sp)
	rts	pc
	.section	.text.Cell_setFlagged,"ax",@progbits
	.even
	.globl	_Cell_setFlagged
_Cell_setFlagged:
	movb	04(sp),r0
	bicb	$-02,r0
	aslb	r0
	aslb	r0
	movb	@02(sp),r1
	bicb	$04,r1
	bisb	r0,r1
	movb	r1,@02(sp)
	rts	pc
	.section	.text.Cell_toggleFlag,"ax",@progbits
	.even
	.globl	_Cell_toggleFlag
_Cell_toggleFlag:
	movb	$04,r0
	bicb	@02(sp),r0
	movb	@02(sp),r1
	bicb	$04,r1
	bisb	r0,r1
	movb	r1,@02(sp)
	rts	pc
	.section	.text.Cell_setNeighborMines,"ax",@progbits
	.even
	.globl	_Cell_setNeighborMines
_Cell_setNeighborMines:
	movb	04(sp),r0
	bicb	$-020,r0
	aslb	r0
	aslb	r0
	aslb	r0
	movb	@02(sp),r1
	bicb	$0170,r1
	bisb	r0,r1
	movb	r1,@02(sp)
	rts	pc
	.section	.text.Cell_init,"ax",@progbits
	.even
	.globl	_Cell_init
_Cell_init:
	clrb	@02(sp)
	rts	pc
	.section	.text.drawSegment,"ax",@progbits
	.even
	.globl	_drawSegment
_drawSegment:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-02,sp
	mov	014(sp),r0
	add	020(sp),r0
	tstb	024(sp)
	bne	L_45
	tst	020(sp)
	ble	L_44
	tst	022(sp)
	ble	L_44
	mov	016(sp),r1
	add	022(sp),r1
	mov	r1,(sp)
	mov	$_putPixel,r5
	mov	r0,r3
	sub	014(sp),r3
	mov	014(sp),r1
	inc	r1
	cmp	r1,r0
	bgt	L_54
	cmp	r0,$-0100000
	beq	L_54
L_50:
	mov	016(sp),r4
	mov	(sp),r2
	sub	r4,r2
	mov	r4,r0
	inc	r0
	cmp	r0,(sp)
	bgt	L_53
	cmp	(sp),$-0100000
	beq	L_53
L_49:
	clr	-(sp)
	mov	r4,-(sp)
	mov	020(sp),-(sp)
	jsr	pc,(r5)
	inc	r4
	add	$06,sp
	sob	r2,L_49
	inc	014(sp)
	sob	r3,L_50
L_44:
	add	$02,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_54:
	mov	$01,r3
	br	L_50
L_53:
	mov	$01,r2
	br	L_49
L_45:
	mov	$02,-(sp)
	mov	020(sp),r1
	add	024(sp),r1
	dec	r1
	mov	r1,-(sp)
	dec	r0
	mov	r0,-(sp)
	mov	024(sp),-(sp)
	mov	024(sp),-(sp)
	jsr	pc,_fillRect
	add	$012,sp
	add	$02,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
	.section	.text.draw7SegDigit,"ax",@progbits
	.even
	.globl	_draw7SegDigit
_draw7SegDigit:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-024,sp
	mov	042(sp),r0
	mov	036(sp),r1
	add	$02,r1
	mov	r1,012(sp)
	mov	036(sp),r1
	add	$011,r1
	mov	r1,014(sp)
	mov	040(sp),r1
	add	$02,r1
	mov	r1,04(sp)
	cmp	r0,$011
	bhi	L_105
	jmp	L_101
L_105:
	clrb	016(sp)
	movb	$040,020(sp)
	movb	$020,017(sp)
	movb	$010,021(sp)
	movb	$04,02(sp)
	movb	$02,06(sp)
L_60:
	mov	$02,-(sp)
	mov	042(sp),r0
	inc	r0
	mov	r0,-(sp)
	mov	042(sp),r1
	add	$010,r1
	mov	r1,-(sp)
	mov	046(sp),-(sp)
	mov	022(sp),-(sp)
	jsr	pc,_fillRect
	add	$012,sp
L_62:
	mov	040(sp),r0
	add	$011,r0
	mov	r0,010(sp)
	mov	036(sp),r1
	add	$012,r1
	mov	r1,022(sp)
	tstb	06(sp)
	beq	L_106
	jmp	L_64
L_106:
	mov	036(sp),r0
	add	$013,r0
	mov	r0,(sp)
	mov	014(sp),r3
	mov	$_putPixel,r2
L_65:
	mov	04(sp),r4
	mov	010(sp),r0
	sub	r4,r0
	mov	r0,r5
L_67:
	clr	-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,(r2)
	inc	r4
	add	$06,sp
	sob	r5,L_67
	inc	r3
	cmp	r3,(sp)
	bne	L_65
L_66:
	mov	040(sp),r1
	add	$013,r1
	mov	r1,(sp)
	mov	040(sp),r0
	add	$022,r0
	mov	r0,06(sp)
	tstb	02(sp)
	beq	L_107
	jmp	L_68
L_107:
	mov	036(sp),r1
	add	$013,r1
	mov	r1,02(sp)
	mov	014(sp),r3
	mov	$_putPixel,r2
L_69:
	mov	(sp),r4
	mov	06(sp),r1
	sub	r4,r1
	mov	r1,r5
L_71:
	clr	-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,(r2)
	inc	r4
	add	$06,sp
	sob	r5,L_71
	inc	r3
	cmp	r3,02(sp)
	bne	L_69
L_70:
	tstb	021(sp)
	beq	L_108
	jmp	L_102
L_108:
	mov	012(sp),r3
	mov	$_putPixel,r2
	mov	040(sp),r4
	add	$024,r4
	mov	014(sp),r0
	sub	r3,r0
	mov	r0,02(sp)
L_72:
	mov	06(sp),r5
L_74:
	clr	-(sp)
	mov	r5,-(sp)
	mov	r3,-(sp)
	jsr	pc,(r2)
	inc	r5
	add	$06,sp
	cmp	r5,r4
	bne	L_74
	inc	r3
	dec	02(sp)
	beq	L_109
	jmp	L_72
L_109:
L_73:
	mov	036(sp),r1
	inc	r1
	mov	r1,02(sp)
	tstb	017(sp)
	beq	L_110
	jmp	L_103
L_110:
	mov	036(sp),r3
	mov	$_putPixel,r2
L_75:
	mov	(sp),r4
	mov	06(sp),r1
	sub	r4,r1
	mov	r1,r5
L_77:
	clr	-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,(r2)
	inc	r4
	add	$06,sp
	sob	r5,L_77
	inc	r3
	cmp	r3,012(sp)
	bne	L_75
L_76:
	tstb	020(sp)
	beq	L_111
	jmp	L_104
L_111:
	mov	036(sp),r3
	mov	$_putPixel,r2
L_78:
	mov	04(sp),r4
	mov	010(sp),r1
	sub	r4,r1
	mov	r1,r5
L_80:
	clr	-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,(r2)
	inc	r4
	add	$06,sp
	sob	r5,L_80
	inc	r3
	cmp	r3,012(sp)
	bne	L_78
L_79:
	tstb	016(sp)
	bne	L_100
	mov	$_putPixel,r2
	mov	014(sp),r3
	sub	012(sp),r3
	mov	(sp),r5
	mov	012(sp),r4
	mov	r3,(sp)
L_81:
	mov	010(sp),r3
L_83:
	clr	-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	jsr	pc,(r2)
	inc	r3
	add	$06,sp
	cmp	r5,r3
	bne	L_83
	inc	r4
	dec	(sp)
	beq	L_112
	jmp	L_81
L_112:
	add	$024,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_101:
	movb	_segmentMap(r0),r0
	movb	r0,r1
	bicb	$-03,r1
	movb	r1,06(sp)
	movb	r0,r1
	bicb	$-05,r1
	movb	r1,02(sp)
	movb	r0,r1
	bicb	$-011,r1
	movb	r1,021(sp)
	movb	r0,r1
	bicb	$-021,r1
	movb	r1,017(sp)
	movb	r0,r1
	bicb	$-041,r1
	movb	r1,020(sp)
	movb	r0,r1
	bicb	$-0101,r1
	movb	r1,016(sp)
	bit	r0,$01
	beq	L_113
	jmp	L_60
L_113:
	mov	012(sp),r3
	mov	$_putPixel,r2
	mov	04(sp),r5
	mov	$07,(sp)
L_61:
	mov	040(sp),r4
L_63:
	clr	-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,(r2)
	inc	r4
	add	$06,sp
	cmp	r5,r4
	bne	L_63
	inc	r3
	dec	(sp)
	beq	L_114
	jmp	L_61
L_114:
	jmp	L_62
L_64:
	mov	$02,-(sp)
	mov	042(sp),r1
	add	$010,r1
	mov	r1,-(sp)
	mov	026(sp),-(sp)
	mov	012(sp),-(sp)
	mov	024(sp),-(sp)
	jsr	pc,_fillRect
	add	$012,sp
	jmp	L_66
L_100:
	mov	$02,-(sp)
	mov	042(sp),r0
	add	$012,r0
	mov	r0,-(sp)
	mov	042(sp),r1
	add	$010,r1
	mov	r1,-(sp)
	mov	016(sp),-(sp)
	mov	022(sp),-(sp)
	jsr	pc,_fillRect
	add	$012,sp
	add	$024,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_104:
	mov	$02,-(sp)
	mov	042(sp),r0
	add	$010,r0
	mov	r0,-(sp)
	mov	06(sp),-(sp)
	mov	012(sp),-(sp)
	mov	046(sp),-(sp)
	jsr	pc,_fillRect
	add	$012,sp
	jmp	L_79
L_103:
	mov	$02,-(sp)
	mov	042(sp),r0
	add	$021,r0
	mov	r0,-(sp)
	mov	06(sp),-(sp)
	mov	06(sp),-(sp)
	mov	046(sp),-(sp)
	jsr	pc,_fillRect
	add	$012,sp
	jmp	L_76
L_102:
	mov	$02,-(sp)
	mov	042(sp),r0
	add	$023,r0
	mov	r0,-(sp)
	mov	042(sp),r1
	add	$010,r1
	mov	r1,-(sp)
	mov	014(sp),-(sp)
	mov	022(sp),-(sp)
	jsr	pc,_fillRect
	add	$012,sp
	jmp	L_73
L_68:
	mov	$02,-(sp)
	mov	042(sp),r0
	add	$021,r0
	mov	r0,-(sp)
	mov	026(sp),-(sp)
	mov	06(sp),-(sp)
	mov	024(sp),-(sp)
	jsr	pc,_fillRect
	add	$012,sp
	jmp	L_70
	.section	.text.drawNumberDisplay,"ax",@progbits
	.even
	.globl	_drawNumberDisplay
_drawNumberDisplay:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	mov	016(sp),r2
	cmp	r2,$01747
	ble	L_116
	mov	$01747,r2
L_117:
	mov	014(sp),r4
	add	$03,r4
	mov	$___udivhi3,r5
	mov	$0144,-(sp)
	mov	r2,-(sp)
	jsr	pc,(r5)
	add	$04,sp
	mov	r0,-(sp)
	mov	r4,-(sp)
	mov	016(sp),r0
	add	$03,r0
	mov	r0,-(sp)
	mov	$_draw7SegDigit,r3
	jsr	pc,(r3)
	mov	$012,-(sp)
	mov	r2,-(sp)
	jsr	pc,(r5)
	add	$04,sp
	mov	$___umodhi3,r5
	mov	$012,-(sp)
	mov	r0,-(sp)
	jsr	pc,(r5)
	add	$04,sp
	mov	r0,-(sp)
	mov	r4,-(sp)
	mov	024(sp),r0
	add	$023,r0
	mov	r0,-(sp)
	jsr	pc,(r3)
	mov	$012,-(sp)
	mov	r2,-(sp)
	jsr	pc,(r5)
	add	$04,sp
	mov	r0,-(sp)
	mov	r4,-(sp)
	mov	032(sp),r0
	add	$043,r0
	mov	r0,-(sp)
	jsr	pc,(r3)
	add	$022,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_116:
	tst	r2
	bge	L_117
	clr	r2
	br	L_117
	.section	.text.stopTimer,"ax",@progbits
	.even
	.globl	_stopTimer
_stopTimer:
	clr	-(sp)
	jsr	pc,_setOnFrame
	clr	_frameCounter
	add	$02,sp
	rts	pc
	.section	.text.startTimer,"ax",@progbits
	.even
	.globl	_startTimer
_startTimer:
	mov	$_OnFrameEvent,-(sp)
	jsr	pc,_setOnFrame
	add	$02,sp
	rts	pc
	.section	.text.startLoseSound,"ax",@progbits
	.even
	.globl	_startLoseSound
_startLoseSound:
	add	$-04,sp
	tstb	_ay_ready
	bne	L_121
	mov	$0554,-(sp)
	jsr	pc,_getmemPPU
	mov	r0,_ay_effect_ppu
	add	$02,sp
	tst	r0
	bne	L_128
L_120:
	add	$04,sp
	rts	pc
L_128:
	mov	$0266,-(sp)
	mov	r0,-(sp)
	mov	$_lose_sound_data,-(sp)
	jsr	pc,_copyMem
	mov	_ay_effect_ppu,r1
	add	$06,sp
	tst	r0
	beq	L_129
	mov	r1,_ayplayer_effect_addr
	mov	$_ay_done,r0
	clc
	ror	r0
	mov	r0,_ayplayer_done_addr
	mov	$_ayplayer_end,r1
	sub	$_ayplayer_beg,r1
	mov	r1,02(sp)
	mov	r1,-(sp)
	jsr	pc,_getmemPPU
	mov	r0,_ay_player_ppu
	add	$02,sp
	tst	r0
	beq	L_130
	mov	02(sp),r1
	clc
	ror	r1
	mov	r1,-(sp)
	mov	r0,-(sp)
	mov	$_ayplayer_beg,-(sp)
	jsr	pc,_copyMem
	add	$06,sp
	tst	r0
	beq	L_131
	movb	$01,_ay_ready
L_121:
	clr	_ay_done
	mov	$_ayplayer_start_bg,r0
	sub	$_ayplayer_beg,r0
	add	_ay_player_ppu,r0
	mov	r0,-(sp)
	jsr	pc,_runPPUAt
	add	$02,sp
	tst	r0
	bne	L_120
	mov	$01,_ay_done
	add	$04,sp
	rts	pc
L_129:
	mov	r1,-(sp)
	jsr	pc,_freememPPU
	clr	_ay_effect_ppu
	add	$02,sp
	br	L_120
L_130:
	mov	_ay_effect_ppu,-(sp)
	jsr	pc,_freememPPU
	clr	_ay_effect_ppu
	add	$02,sp
	br	L_120
L_131:
	mov	_ay_player_ppu,-(sp)
	mov	$_freememPPU,r0
	mov	r0,02(sp)
	jsr	pc,(r0)
	mov	_ay_effect_ppu,-(sp)
	mov	04(sp),r0
	jsr	pc,(r0)
	clr	_ay_player_ppu
	clr	_ay_effect_ppu
	add	$04,sp
	br	L_120
	.section	.text.drawFlag,"ax",@progbits
	.even
	.globl	_drawFlag
_drawFlag:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	mov	012(sp),r2
	mov	014(sp),r3
	mov	$010,r5
	add	r3,r5
	clr	-(sp)
	mov	r5,-(sp)
	mov	r2,r0
	inc	r0
	mov	r0,-(sp)
	mov	r3,-(sp)
	mov	r2,-(sp)
	mov	$_fillRect,r4
	jsr	pc,(r4)
	clr	-(sp)
	mov	r5,-(sp)
	mov	$05,r0
	add	r2,r0
	mov	r0,-(sp)
	mov	r5,-(sp)
	mov	$-04,r0
	add	r2,r0
	mov	r0,-(sp)
	jsr	pc,(r4)
	mov	$02,-(sp)
	mov	$03,r0
	add	r3,r0
	mov	r0,-(sp)
	mov	r2,-(sp)
	mov	r3,-(sp)
	add	$-06,r2
	mov	r2,-(sp)
	jsr	pc,(r4)
	add	$036,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
	.section	.text.drawButton,"ax",@progbits
	.even
	.globl	_drawButton
_drawButton:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-04,sp
	mov	024(sp),-(sp)
	mov	024(sp),-(sp)
	mov	024(sp),r1
	mov	022(sp),r0
	jsr	pc,_rect.constprop.0
	mov	030(sp),r3
	dec	r3
	mov	026(sp),r4
	dec	r4
	mov	024(sp),r0
	inc	r0
	mov	r0,06(sp)
	mov	022(sp),r5
	inc	r5
	mov	$05,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	014(sp),-(sp)
	mov	r5,-(sp)
	mov	$_fillRect,r2
	jsr	pc,(r2)
	mov	036(sp),r0
	add	$02,r0
	mov	$07,-(sp)
	mov	r0,-(sp)
	mov	r4,-(sp)
	mov	026(sp),-(sp)
	mov	r5,-(sp)
	mov	r0,030(sp)
	jsr	pc,(r2)
	mov	$03,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	062(sp),r1
	add	$-02,r1
	mov	r1,-(sp)
	mov	r5,-(sp)
	jsr	pc,(r2)
	add	$042,sp
	mov	$03,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	06(sp),r0
	mov	r0,-(sp)
	mov	032(sp),r0
	add	$-02,r0
	mov	r0,-(sp)
	jsr	pc,(r2)
	mov	$07,-(sp)
	mov	r3,-(sp)
	mov	034(sp),r1
	add	$02,r1
	mov	r1,-(sp)
	mov	022(sp),-(sp)
	mov	r5,-(sp)
	jsr	pc,(r2)
	add	$030,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
	.section	.text.drawPressedButton,"ax",@progbits
	.even
	.globl	_drawPressedButton
_drawPressedButton:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-04,sp
	mov	024(sp),-(sp)
	mov	024(sp),-(sp)
	mov	024(sp),r1
	mov	022(sp),r0
	jsr	pc,_rect.constprop.0
	mov	030(sp),r3
	dec	r3
	mov	026(sp),r4
	dec	r4
	mov	024(sp),r0
	inc	r0
	mov	r0,06(sp)
	mov	022(sp),r5
	inc	r5
	mov	$05,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	014(sp),-(sp)
	mov	r5,-(sp)
	mov	$_fillRect,r2
	jsr	pc,(r2)
	mov	036(sp),r0
	add	$02,r0
	mov	$03,-(sp)
	mov	r0,-(sp)
	mov	r4,-(sp)
	mov	026(sp),-(sp)
	mov	r5,-(sp)
	mov	r0,030(sp)
	jsr	pc,(r2)
	mov	$07,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	062(sp),r1
	add	$-02,r1
	mov	r1,-(sp)
	mov	r5,-(sp)
	jsr	pc,(r2)
	add	$042,sp
	mov	$07,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	06(sp),r0
	mov	r0,-(sp)
	mov	032(sp),r0
	add	$-02,r0
	mov	r0,-(sp)
	jsr	pc,(r2)
	mov	$03,-(sp)
	mov	r3,-(sp)
	mov	034(sp),r1
	add	$02,r1
	mov	r1,-(sp)
	mov	022(sp),-(sp)
	mov	r5,-(sp)
	jsr	pc,(r2)
	add	$030,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
	.section	.text.drawSmile,"ax",@progbits
	.even
	.globl	_drawSmile
_drawSmile:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-06,sp
	mov	020(sp),r5
	mov	$016,r2
	add	r5,r2
	mov	022(sp),r4
	add	$016,r4
	mov	$06,-(sp)
	mov	$010,-(sp)
	mov	r4,-(sp)
	mov	r2,-(sp)
	mov	$_fillCircle,r3
	jsr	pc,(r3)
	mov	$01,-(sp)
	mov	$010,-(sp)
	mov	r4,-(sp)
	mov	r2,-(sp)
	mov	$_circle,r4
	jsr	pc,(r4)
	add	$020,sp
	cmp	024(sp),$04
	bhi	L_135
	mov	024(sp),r0
	asl	r0
	jmp	@L_138(r0)
	.section	.rodata.drawSmile,"a",@progbits
	.even
L_138:
	.word	L_142
	.word	L_141
	.word	L_140
	.word	L_139
	.word	L_137
	.section	.text.drawSmile
L_139:
	mov	022(sp),r4
	add	$010,r4
	clr	-(sp)
	clr	-(sp)
	mov	r4,-(sp)
	mov	$06,r0
	add	r5,r0
	mov	r0,-(sp)
	movb	$052,-(sp)
	mov	$_putChar,r3
	jsr	pc,(r3)
	clr	-(sp)
	clr	-(sp)
	mov	r4,-(sp)
	mov	r2,-(sp)
	movb	$052,-(sp)
	jsr	pc,(r3)
	mov	046(sp),r0
	add	$021,r0
	clr	-(sp)
	mov	r0,-(sp)
	mov	$017,r1
	add	r5,r1
	mov	r1,-(sp)
	mov	r0,-(sp)
	mov	$015,r0
	add	r5,r0
	mov	r0,-(sp)
	jsr	pc,_fillRect
	mov	060(sp),r4
	add	$022,r4
	clr	-(sp)
	mov	r4,-(sp)
	mov	$014,r1
	add	r5,r1
	mov	r1,-(sp)
	mov	$_putPixel,r2
	jsr	pc,(r2)
	mov	066(sp),r3
	add	$023,r3
	add	$044,sp
L_143:
	clr	-(sp)
	mov	r3,-(sp)
	mov	$013,r0
	add	r5,r0
	mov	r0,-(sp)
	jsr	pc,(r2)
	clr	-(sp)
	mov	r4,-(sp)
	mov	$020,r1
	add	r5,r1
	mov	r1,-(sp)
	jsr	pc,(r2)
	clr	-(sp)
	mov	r3,-(sp)
	add	$021,r5
	mov	r5,-(sp)
	jsr	pc,(r2)
	add	$022,sp
L_135:
	add	$06,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_137:
	mov	022(sp),r0
	add	$014,r0
	clr	-(sp)
	mov	$01,-(sp)
	mov	r0,-(sp)
	mov	$012,r1
	add	r5,r1
	mov	r1,-(sp)
	mov	r0,010(sp)
	jsr	pc,(r3)
	clr	-(sp)
	mov	$01,-(sp)
	mov	014(sp),r0
	mov	r0,-(sp)
	add	$022,r5
	mov	r5,-(sp)
	jsr	pc,(r3)
	clr	-(sp)
	mov	$03,-(sp)
	mov	046(sp),r0
	add	$021,r0
	mov	r0,-(sp)
	mov	r2,-(sp)
	jsr	pc,(r4)
	add	$030,sp
	add	$06,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_142:
	mov	022(sp),r2
	add	$014,r2
	clr	-(sp)
	mov	$01,-(sp)
	mov	r2,-(sp)
	mov	$012,r0
	add	r5,r0
	mov	r0,-(sp)
	jsr	pc,(r3)
	clr	-(sp)
	mov	$01,-(sp)
	mov	r2,-(sp)
	mov	$022,r1
	add	r5,r1
	mov	r1,-(sp)
	jsr	pc,(r3)
	mov	042(sp),r0
	add	$023,r0
	clr	-(sp)
	mov	r0,-(sp)
	mov	$021,r1
	add	r5,r1
	mov	r1,-(sp)
	mov	r0,-(sp)
	add	$013,r5
	mov	r5,-(sp)
	jsr	pc,_fillRect
	add	$032,sp
	add	$06,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_141:
	mov	022(sp),r2
	add	$014,r2
	clr	-(sp)
	mov	$01,-(sp)
	mov	r2,-(sp)
	mov	$012,r0
	add	r5,r0
	mov	r0,-(sp)
	jsr	pc,(r3)
	clr	-(sp)
	mov	$01,-(sp)
	mov	r2,-(sp)
	mov	$022,r1
	add	r5,r1
	mov	r1,-(sp)
	jsr	pc,(r3)
	mov	042(sp),r0
	add	$023,r0
	clr	-(sp)
	mov	r0,-(sp)
	mov	$017,r1
	add	r5,r1
	mov	r1,-(sp)
	mov	r0,-(sp)
	mov	$015,r0
	add	r5,r0
	mov	r0,-(sp)
	jsr	pc,_fillRect
	mov	054(sp),r4
	add	$022,r4
	clr	-(sp)
	mov	r4,-(sp)
	mov	$014,r1
	add	r5,r1
	mov	r1,-(sp)
	mov	$_putPixel,r2
	jsr	pc,(r2)
	mov	062(sp),r3
	add	$021,r3
	add	$040,sp
	jmp	L_143
L_140:
	mov	022(sp),r2
	add	$014,r2
	clr	-(sp)
	mov	$03,-(sp)
	mov	r2,-(sp)
	mov	$012,r1
	add	r5,r1
	mov	r1,-(sp)
	jsr	pc,(r3)
	clr	-(sp)
	mov	$03,-(sp)
	mov	r2,-(sp)
	mov	$022,r0
	add	r5,r0
	mov	r0,-(sp)
	jsr	pc,(r3)
	mov	$020,r1
	add	r5,r1
	mov	r1,022(sp)
	mov	$014,r0
	add	r5,r0
	mov	r0,024(sp)
	clr	-(sp)
	mov	044(sp),r1
	add	$013,r1
	mov	r1,-(sp)
	mov	026(sp),-(sp)
	mov	050(sp),r0
	add	$012,r0
	mov	r0,-(sp)
	mov	034(sp),-(sp)
	mov	$_fillRect,r3
	jsr	pc,(r3)
	mov	054(sp),r2
	add	$022,r2
	mov	$017,r1
	add	r5,r1
	mov	$015,r4
	add	r5,r4
	clr	-(sp)
	mov	r2,-(sp)
	mov	r1,-(sp)
	mov	r2,-(sp)
	mov	r4,-(sp)
	mov	r1,044(sp)
	jsr	pc,(r3)
	mov	066(sp),r0
	add	$023,r0
	add	$044,sp
	clr	-(sp)
	mov	r0,-(sp)
	mov	04(sp),r1
	mov	r1,-(sp)
	mov	r0,-(sp)
	mov	r4,-(sp)
	jsr	pc,(r3)
	clr	-(sp)
	mov	r2,-(sp)
	mov	022(sp),-(sp)
	mov	$_putPixel,r3
	jsr	pc,(r3)
	mov	042(sp),r4
	add	$021,r4
	clr	-(sp)
	mov	r4,-(sp)
	mov	$013,r1
	add	r5,r1
	mov	r1,-(sp)
	jsr	pc,(r3)
	clr	-(sp)
	mov	r2,-(sp)
	mov	034(sp),-(sp)
	jsr	pc,(r3)
	clr	-(sp)
	mov	r4,-(sp)
	add	$021,r5
	mov	r5,-(sp)
	jsr	pc,(r3)
	add	$042,sp
	add	$06,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
	.section	.text.drawMenuButton,"ax",@progbits
	.even
	.globl	_drawMenuButton
_drawMenuButton:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-02,sp
	mov	014(sp),r2
	mov	r2,r4
	ash	$04,r4	
	add	r2,r4
	asl	r4
	mov	$0100,r0
	add	r4,r0
	mov	$0136,r1
	add	r4,r1
	tstb	016(sp)
	beq	L_145
	mov	r1,-(sp)
	mov	$0620,-(sp)
	mov	r0,-(sp)
	mov	$0360,-(sp)
	jsr	pc,_drawPressedButton
	asl	r2
	mov	_menuLabels(r2),r3
	movb	(r3),r2
	add	$010,sp
	tstb	r2
	beq	L_144
	inc	r3
	mov	r3,-(sp)
	jsr	pc,_strlen
	add	$02,sp
	mov	$023,r5
	sub	r0,r5
	asl	r5
	asl	r5
	mov	$0362,r0
	add	r5,r0
	mov	r0,(sp)
	add	$0115,r4
L_152:
	mov	(sp),r5
	br	L_149
L_150:
	mov	$01,-(sp)
	clr	-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	movb	r2,-(sp)
	jsr	pc,_putChar
	add	$010,r5
	add	$012,sp
	movb	(r3),r2
	beq	L_144
L_154:
	inc	r3
L_149:
	cmpb	r2,$012
	bne	L_150
	add	$013,r4
	mov	(sp),r5
	movb	(r3),r2
	bne	L_154
L_144:
	add	$02,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_145:
	mov	r1,-(sp)
	mov	$0620,-(sp)
	mov	r0,-(sp)
	mov	$0360,-(sp)
	jsr	pc,_drawButton
	asl	r2
	mov	_menuLabels(r2),r3
	movb	(r3),r2
	add	$010,sp
	tstb	r2
	beq	L_144
	inc	r3
	mov	r3,-(sp)
	jsr	pc,_strlen
	add	$02,sp
	add	$0113,r4
	mov	$023,r5
	sub	r0,r5
	asl	r5
	asl	r5
	mov	$0360,r0
	add	r5,r0
	mov	r0,(sp)
	br	L_152
	.section	.text.processMenuClick.part.0,"ax",@progbits
	.even
_processMenuClick.part.0:
	cmp	r0,$077
	ble	L_155
	cmp	r0,$0136
	ble	L_157
	cmp	r0,$0141
	ble	L_155
	cmp	r0,$0200
	ble	L_158
	cmp	r0,$0203
	ble	L_155
	cmp	r0,$0242
	ble	L_159
	add	$-0246,r0
	cmp	r0,$036
	bhi	L_161
	movb	$03,_currentMode
	jsr	pc,_hideMouse
	movb	$01,-(sp)
	mov	$03,-(sp)
	jsr	pc,_drawMenuButton
	jsr	pc,_showMouse
	mov	$02,_currentState
	add	$04,sp
L_155:
	rts	pc
L_161:
	rts	pc
L_157:
	clrb	_currentMode
	jsr	pc,_hideMouse
	movb	$01,-(sp)
	clr	-(sp)
	jsr	pc,_drawMenuButton
	jsr	pc,_showMouse
	mov	$011,_field_w
	mov	$011,_field_h
	mov	$012,_total_mines
	mov	$01,_currentState
	add	$04,sp
	rts	pc
L_158:
	movb	$01,_currentMode
	jsr	pc,_hideMouse
	movb	$01,-(sp)
	mov	$01,-(sp)
	jsr	pc,_drawMenuButton
	jsr	pc,_showMouse
	mov	$024,_field_w
	mov	$014,_field_h
	mov	$045,_total_mines
	mov	$01,_currentState
	add	$04,sp
	rts	pc
L_159:
	movb	$02,_currentMode
	jsr	pc,_hideMouse
	movb	$01,-(sp)
	mov	$02,-(sp)
	jsr	pc,_drawMenuButton
	jsr	pc,_showMouse
	mov	$043,_field_w
	mov	$016,_field_h
	mov	$0132,_total_mines
	mov	$01,_currentState
	add	$04,sp
	rts	pc
	.section	.rodata
LC_1:
	.byte 0115,0111,0116,0105,0123,0127,0105,0105,0120,0105,0122,040,055,040,0115,0101,0111,0116,040,0115,0105,0116,0125,0
	.section	.text.drawMenu,"ax",@progbits
	.even
	.globl	_drawMenu
_drawMenu:
	mov	r2,-(sp)
	jsr	pc,_hideMouse
	tstb	_needClear
	bne	L_164
L_163:
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	mov	$_printTop,r2
	jsr	pc,(r2)
	mov	$LC_1,-(sp)
	mov	$01,-(sp)
	jsr	pc,(r2)
	clrb	-(sp)
	clr	-(sp)
	mov	$_drawMenuButton,r2
	jsr	pc,(r2)
	clrb	-(sp)
	mov	$01,-(sp)
	jsr	pc,(r2)
	clrb	-(sp)
	mov	$02,-(sp)
	jsr	pc,(r2)
	clrb	-(sp)
	mov	$03,-(sp)
	jsr	pc,(r2)
	jsr	pc,_showMouse
	add	$030,sp
	mov	(sp)+,r2
	rts	pc
L_164:
	jsr	pc,_clearScreen
	br	L_163
	.section	.text.drawPressedCell,"ax",@progbits
	.even
	.globl	_drawPressedCell
_drawPressedCell:
	mov	r2,-(sp)
	mov	04(sp),r0
	ash	$04,r0	
	add	_offset_x,r0
	mov	06(sp),r1
	ash	$04,r1	
	add	_offset_y,r1
	mov	$017,r2
	add	r1,r2
	mov	r2,-(sp)
	mov	$017,r2
	add	r0,r2
	mov	r2,-(sp)
	mov	r1,-(sp)
	mov	r0,-(sp)
	jsr	pc,_drawPressedButton
	add	$010,sp
	mov	(sp)+,r2
	rts	pc
	.section	.text.drawCell,"ax",@progbits
	.even
	.globl	_drawCell
_drawCell:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	add	$-04,sp
	mov	014(sp),r3
	ash	$04,r3	
	add	_offset_x,r3
	mov	016(sp),r4
	ash	$04,r4	
	add	_offset_y,r4
	mov	014(sp),r2
	asl	r2
	asl	r2
	asl	r2
	sub	014(sp),r2
	mov	r2,r0
	asl	r0
	add	$_board,r0
	add	016(sp),r0
	movb	(r0),r1
	clc
	rorb	r1
	bit	r1,$01
	beq	L_179
	cmp	_innercellcolor,$02
	beq	L_180
	mov	_opened_cell_sprite_addr,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,_drawSprite
	add	$06,sp
L_171:
	asl	r2
	add	$_board,r2
	add	016(sp),r2
	movb	(r2),r0
	bit	r0,$01
	bne	L_181
	movb	(r2),r0
	clc
	rorb	r0
	asrb	r0
	asrb	r0
	bicb	$-020,r0
	beq	L_166
	mov	$060,r1
	add	r0,r1
	decb	r0
	clr	r2
	cmpb	r0,$02
	blos	L_182
L_174:
	mov	$02,-(sp)
	mov	r2,-(sp)
	add	$03,r4
	mov	r4,-(sp)
	add	$05,r3
	mov	r3,-(sp)
	movb	r1,-(sp)
	jsr	pc,_putChar
	add	$012,sp
L_166:
	add	$04,sp
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_180:
	mov	$02,-(sp)
	mov	$017,r1
	add	r4,r1
	mov	r1,-(sp)
	mov	$017,r0
	add	r3,r0
	mov	r0,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	mov	r0,012(sp)
	mov	r1,014(sp)
	jsr	pc,_fillRect
	mov	014(sp),r1
	mov	r1,-(sp)
	mov	014(sp),r0
	mov	r0,-(sp)
	mov	r4,r1
	mov	r3,r0
	jsr	pc,_rect.constprop.0
	add	$016,sp
	br	L_171
L_179:
	mov	_cell_sprite_addr,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	mov	r0,06(sp)
	jsr	pc,_drawSprite
	movb	@06(sp),r0
	clc
	rorb	r0
	asrb	r0
	add	$06,sp
	bit	r0,$01
	beq	L_166
	add	$04,r4
	mov	r4,-(sp)
	add	$010,r3
	mov	r3,-(sp)
	jsr	pc,_drawFlag
	add	$04,sp
	add	$04,sp
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_181:
	add	$010,r4
	add	$010,r3
	clr	-(sp)
	mov	$04,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,_fillCircle
	mov	$02,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,_putPixel
	add	$016,sp
	add	$04,sp
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_182:
	bic	$0177400,r0
	asl	r0
	mov	_CSWTCH.231(r0),r2
	br	L_174
	.section	.text.drawWrongFlag,"ax",@progbits
	.even
	.globl	_drawWrongFlag
_drawWrongFlag:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-02,sp
	mov	014(sp),r0
	mov	016(sp),r1
	mov	r0,r3
	ash	$04,r3	
	add	_offset_x,r3
	mov	r1,r2
	ash	$04,r2	
	add	_offset_y,r2
	mov	r1,-(sp)
	mov	r0,-(sp)
	jsr	pc,_drawCell
	mov	$015,r5
	add	r2,r5
	mov	$015,r4
	add	r3,r4
	add	$02,r2
	add	$02,r3
	clr	-(sp)
	mov	r5,-(sp)
	mov	r4,-(sp)
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	$_line,r0
	mov	r0,016(sp)
	jsr	pc,(r0)
	clr	-(sp)
	mov	r5,-(sp)
	mov	r3,-(sp)
	mov	r2,-(sp)
	mov	r4,-(sp)
	mov	030(sp),r0
	jsr	pc,(r0)
	add	$032,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
	.section	.rodata
LC_2:
	.byte 0115,0111,0116,0105,0123,0127,0105,0105,0120,0105,0122,040,055,040,0
LC_3:
	.byte 0114,0117,0101,0104,0111,0116,0107,056,056,056,0
LC_4:
	.byte 0105,0123,0103,050,0101,0122,062,051,040,055,040,0142,0141,0143,0153,0
LC_5:
	.byte 0123,0120,0101,0103,0105,040,055,040,0160,0141,0154,0145,0164,0164,0145,0
	.section	.text.drawInitialBoard,"ax",@progbits
	.even
	.globl	_drawInitialBoard
_drawInitialBoard:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-014,sp
	mov	$03,_currentState
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	mov	$_printTop,r2
	jsr	pc,(r2)
	mov	$LC_2,-(sp)
	mov	$01,-(sp)
	jsr	pc,(r2)
	movb	_currentMode,r0
	asl	r0
	mov	_menuLabels(r0),-(sp)
	mov	$017,-(sp)
	jsr	pc,(r2)
	clr	-(sp)
	jsr	pc,_setOnFrame
	clr	_frameCounter
	mov	$-01,_shakeStep
	clr	-(sp)
	jsr	pc,_setScreenShift
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	mov	$_printBottom,r0
	jsr	pc,(r0)
	mov	$LC_3,-(sp)
	mov	$01,-(sp)
	mov	$_printBottom,r1
	jsr	pc,(r1)
	clrb	_gameOver
	clrb	_gameWon
	movb	$01,_firstClick
	clr	_flags
	clr	_seconds
	mov	$050,r0
	sub	_field_w,r0
	asl	r0
	asl	r0
	asl	r0
	mov	r0,_offset_x
	mov	_field_h,r2
	asl	r2
	asl	r2
	asl	r2
	mov	$0223,r1
	sub	r2,r1
	mov	r1,_offset_y
	mov	$0462,_smileX
	mov	$0167,r0
	sub	r2,r0
	mov	r0,_smileY
	mov	r1,-(sp)
	mov	$0516,-(sp)
	mov	r0,-(sp)
	mov	$0462,-(sp)
	jsr	pc,_drawButton
	add	$040,sp
	clr	-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	mov	$_drawSmile,r3
	jsr	pc,(r3)
	mov	_total_mines,-(sp)
	mov	_offset_y,r0
	add	$-033,r0
	mov	r0,-(sp)
	mov	_offset_x,-(sp)
	mov	$_drawNumberDisplay,r2
	jsr	pc,(r2)
	mov	_seconds,-(sp)
	mov	_offset_y,r1
	add	$-033,r1
	mov	r1,-(sp)
	mov	_field_w,r0
	ash	$04,r0	
	add	_offset_x,r0
	add	$-061,r0
	mov	r0,-(sp)
	jsr	pc,(r2)
	mov	_field_w,024(sp)
	add	$022,sp
	tst	02(sp)
	bgt	L_238
	jmp	L_186
L_238:
	mov	_field_h,r5
	mov	$_board_copy,r3
	mov	$_board,r4
	mov	02(sp),r0
	asl	r0
	asl	r0
	asl	r0
	sub	02(sp),r0
	asl	r0
	mov	r0,04(sp)
	mov	r0,r1
	add	r3,r1
	tst	r5
	bgt	L_239
	jmp	L_191
L_239:
	mov	$_board,06(sp)
	sub	$_board_copy+016,r1
	clc
	ror	r1
	mov	r1,r0
	asl	r0
	asl	r0
	asl	r0
	add	r1,r0
	asl	r0
	asl	r0
	asl	r0
	add	r1,r0
	mov	r0,r1
	ash	$011,r1	
	mov	r0,r2
	add	r1,r2
	neg	r2
	bic	$-0100000,r2
	inc	r2
	mov	r4,010(sp)
	mov	r2,r4
	mov	$_board,r2
L_187:
	mov	r5,-(sp)
	mov	r2,-(sp)
	mov	r3,-(sp)
	jsr	pc,_memcpy
	add	$016,r3
	add	$016,r2
	add	$06,sp
	sob	r4,L_187
	mov	010(sp),r4
L_190:
	mov	04(sp),r2
	add	$_board,r2
	tst	r5
	ble	L_189
L_188:
	mov	r5,-(sp)
	clr	-(sp)
	mov	r4,-(sp)
	jsr	pc,_memset
	mov	$016,r0
	add	r4,r0
	add	$06,sp
	cmp	r2,r0
	beq	L_192
	mov	r5,-(sp)
	clr	-(sp)
	mov	r0,-(sp)
	jsr	pc,_memset
	add	$034,r4
	add	$06,sp
	cmp	r2,r4
	bne	L_188
L_192:
	tst	r5
	bgt	L_240
	jmp	L_186
L_240:
	movb	_initBySmile,013(sp)
	clr	06(sp)
	clr	r1
	mov	02(sp),010(sp)
L_199:
	mov	06(sp),r0
	tstb	013(sp)
	beq	L_234
	mov	06(sp),r3
	mul	$07,r3
	mov	r3,r2
	asl	r2
	mov	r2,04(sp)
	clr	r3
L_193:
	mov	04(sp),r2
	add	$_board_copy,r2
	add	r3,r2
	movb	(r2),r4
	clc
	rorb	r4
	bit	r4,$01
	beq	L_235
L_196:
	mov	r1,r2
	asl	r2
	mov	r0,_cells_to_draw(r2)
	inc	r3
	cmp	r5,r3
	bne	L_241
	jmp	L_207
L_241:
	add	02(sp),r0
	inc	r1
	br	L_193
L_189:
	mov	$016,r0
	add	r4,r0
	cmp	r2,r0
	beq	L_192
	add	$034,r4
	cmp	r2,r4
	bne	L_189
	br	L_192
L_191:
	mov	$016,r0
	add	r3,r0
	cmp	r0,r1
	beq	L_190
	add	$034,r3
	cmp	r1,r3
	bne	L_191
	br	L_190
L_235:
	movb	(r2),r2
	clc
	rorb	r2
	asrb	r2
	bit	r2,$01
	bne	L_196
	inc	r3
	cmp	r5,r3
	beq	L_194
	add	02(sp),r0
	br	L_193
L_234:
	mov	r1,r2
	clr	r3
L_195:
	mov	r2,r1
	inc	r1
	mov	r2,r4
	asl	r4
	mov	r0,_cells_to_draw(r4)
	mov	r3,r4
	inc	r4
	cmp	r4,r5
	beq	L_194
	add	02(sp),r0
	add	$02,r2
	asl	r1
	mov	r0,_cells_to_draw(r1)
	add	$02,r3
	add	02(sp),r0
	cmp	r5,r3
	bne	L_195
	mov	r2,r1
L_194:
	inc	06(sp)
	dec	010(sp)
	beq	L_242
	jmp	L_199
L_242:
L_237:
	tst	r1
	beq	L_186
	mov	r1,r2
	dec	r2
	cmp	r1,$01
	bne	L_243
	jmp	L_236
L_243:
	asl	r1
	mov	r1,06(sp)
	mov	r1,r3
	add	$_cells_to_draw-02,r3
	mov	$___umodhi3,04(sp)
	mov	r2,r5
L_202:
	jsr	pc,_lfsr
	mov	r2,r1
	inc	r1
	mov	r1,-(sp)
	mov	r0,-(sp)
	jsr	pc,@010(sp)
	add	$04,sp
	mov	(r3),r1
	asl	r0
	mov	_cells_to_draw(r0),(r3)
	mov	r1,_cells_to_draw(r0)
	dec	r2
	add	$-02,r3
	sob	r5,L_202
	mov	_field_w,02(sp)
L_201:
	mov	$___udivhi3,r5
	mov	06(sp),r2
	add	$-02,r2
	clc
	ror	r2
	inc	r2
	mov	$_cells_to_draw,r1
	mov	02(sp),r4
L_203:
	mov	(r1)+,r3
	mov	_cell_sprite_addr,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	mov	r1,06(sp)
	jsr	pc,(r5)
	add	$04,sp
	ash	$04,r0	
	add	_offset_y,r0
	mov	r0,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,@014(sp)
	add	$04,sp
	ash	$04,r0	
	add	_offset_x,r0
	mov	r0,-(sp)
	mov	$_drawSprite,r3
	jsr	pc,(r3)
	add	$06,sp
	mov	(sp),r1
	dec	r2
	beq	L_244
	jmp	L_221
L_244:
L_186:
	mov	$01,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	mov	$_drawSmile,r0
	jsr	pc,(r0)
	mov	$01,_currentState
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	mov	$_printBottom,r1
	jsr	pc,(r1)
	mov	$LC_4,-(sp)
	mov	$01,-(sp)
	mov	$_printBottom,r3
	jsr	pc,(r3)
	mov	$LC_5,-(sp)
	mov	$022,-(sp)
	jsr	pc,(r3)
	add	$036,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_207:
	inc	r1
	inc	06(sp)
	dec	010(sp)
	beq	L_245
	jmp	L_199
L_245:
	jmp	L_237
L_221:
	mov	_field_w,r4
	br	L_203
L_236:
	asl	r1
	mov	r1,06(sp)
	mov	$___umodhi3,04(sp)
	br	L_201
	.section	.rodata
LC_6:
	.byte 0131,0117,0125,040,0127,0111,0116,041,0
	.section	.text.checkWinCondition,"ax",@progbits
	.even
	.globl	_checkWinCondition
_checkWinCondition:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-06,sp
	tst	_field_w
	ble	L_253
	mov	_field_h,04(sp)
	tst	04(sp)
	ble	L_253
	clr	(sp)
	clr	r4
	mov	$_board,r5
	mov	_field_w,02(sp)
L_250:
	clr	r2
	mov	(sp),r3
	mul	$07,r3
	asl	r3
	mov	04(sp),r1
L_249:
	mov	r5,r0
	add	r3,r0
	add	r2,r0
	movb	(r0),r0
	clc
	rorb	r0
	bit	r0,$01
	bne	L_248
	inc	r4
L_248:
	inc	r2
	sob	r1,L_249
	inc	(sp)
	dec	02(sp)
	beq	L_257
	jmp	L_250
L_257:
L_247:
	cmp	_total_mines,r4
	beq	L_256
	add	$06,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_256:
	movb	$01,_gameWon
	movb	$01,_gameOver
	clr	-(sp)
	jsr	pc,_setOnFrame
	clr	_frameCounter
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	mov	$_printTop,r2
	jsr	pc,(r2)
	mov	$LC_6,-(sp)
	mov	$01,-(sp)
	jsr	pc,(r2)
	mov	$02,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	jsr	pc,_drawSmile
	add	$020,sp
	add	$06,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_253:
	clr	r4
	br	L_247
	.section	.text.generateMines,"ax",@progbits
	.even
	.globl	_generateMines
_generateMines:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-024,sp
	jsr	pc,_getFrameCount
	mov	r0,r3
	clr	r2
	tst	r2
	bne	L_297
	tst	r3
	cln
L_297:
	bne	L_259
	mov	$-066452,r2
	mov	$-071536,r3
L_259:
	mov	r2,_g_seed
	mov	r3,_g_seed+02
	mov	_field_w,r5
	mov	_field_h,012(sp)
	mov	_total_mines,(sp)
	tst	(sp)
	ble	L_268
	mov	012(sp),r1
	mul	r5,r1
	mov	r1,r0
	add	$-010,r0
	mov	$01,010(sp)
	cmp	r0,(sp)
	bgt	L_298
	jmp	L_294
L_298:
L_264:
	mov	r5,r1
	dec	r1
	mov	r1,04(sp)
	mov	012(sp),r1
	dec	r1
	mov	r1,02(sp)
	mov	036(sp),r3
	sub	010(sp),r3
	clr	r4
	mov	010(sp),r1
	add	036(sp),r1
	mov	r1,06(sp)
	mov	r5,016(sp)
L_267:
	mov	04(sp),-(sp)
	clr	-(sp)
	jsr	pc,_random_range
	mov	r0,r5
	mov	06(sp),-(sp)
	clr	-(sp)
	jsr	pc,_random_range
	add	$010,sp
	cmp	r3,r5
	bgt	L_265
	cmp	06(sp),r5
	blt	L_265
	mov	040(sp),r1
	sub	010(sp),r1
	cmp	r1,r0
	bgt	L_265
	mov	010(sp),r1
	add	040(sp),r1
	cmp	r1,r0
	bge	L_266
L_265:
	mov	r5,r1
	asl	r1
	asl	r1
	asl	r1
	sub	r5,r1
	asl	r1
	add	$_board,r1
	add	r0,r1
	movb	(r1),r0
	bit	r0,$01
	bne	L_266
	bisb	$01,(r1)
	inc	r4
L_266:
	cmp	(sp),r4
	bgt	L_267
	mov	016(sp),r5
L_268:
	tst	r5
	ble	L_258
	mov	$02,r1
	add	r5,r1
	mov	$02,r0
	tst	012(sp)
	ble	L_263
	mov	$02,04(sp)
	clr	r0
	mov	012(sp),r1
	add	$02,r1
	mov	r1,020(sp)
	mov	r5,016(sp)
	mov	r5,022(sp)
L_262:
	mov	$02,r5
	mov	$07,r1
	mul	r0,r1
	mov	r1,r0
	asl	r0
	mov	r0,010(sp)
	mov	020(sp),r3
	sub	r5,r3
	mov	022(sp),r4
L_279:
	mov	$-02,r0
	add	r5,r0
	mov	r0,(sp)
	mov	010(sp),r0
	add	$_board,r0
	add	(sp),r0
	movb	(r0),r0
	bit	r0,$01
	beq	L_295
L_269:
	inc	r5
	sob	r3,L_279
	dec	016(sp)
	beq	L_299
	jmp	L_290
L_299:
L_258:
	add	$024,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_290:
	mov	04(sp),r0
	dec	r0
	inc	04(sp)
	br	L_262
L_263:
	mov	r0,r2
	inc	r2
	cmp	r2,r1
	beq	L_258
L_296:
	cmp	r5,r0
	beq	L_258
	add	$02,r0
	mov	r0,r2
	inc	r2
	cmp	r2,r1
	bne	L_296
	br	L_258
L_295:
	mov	04(sp),r1
	add	$-03,r1
	clr	02(sp)
	mov	$-03,r0
	add	r5,r0
	mov	r0,06(sp)
	mov	r3,014(sp)
L_270:
	mov	06(sp),r0
	cmp	r1,$-01
	beq	L_273
L_278:
	mov	r5,r2
	sub	r0,r2
L_271:
	cmp	r4,r1
	bgt	L_274
	inc	r0
	sob	r2,L_271
L_272:
	inc	r1
	cmp	r1,04(sp)
	bne	L_270
L_277:
	mov	014(sp),r3
	mov	010(sp),r1
	add	$_board,r1
	add	(sp),r1
	movb	02(sp),r0
	bicb	$-020,r0
	aslb	r0
	aslb	r0
	aslb	r0
	movb	(r1),r2
	bicb	$0170,r2
	bisb	r0,r2
	movb	r2,(r1)
	br	L_269
L_273:
	mov	r0,r2
	inc	r2
	cmp	r2,r5
	beq	L_272
	add	$02,r0
	cmp	r5,r0
	bne	L_273
	inc	r1
	cmp	r1,04(sp)
	bne	L_270
	br	L_277
L_274:
	mov	r0,r3
	cmp	r0,$-01
	beq	L_283
	cmp	012(sp),r0
	bgt	L_275
	inc	r0
	cmp	r0,r5
	bne	L_278
	inc	r1
	cmp	r1,04(sp)
	bne	L_270
	br	L_277
L_283:
	clr	r3
	clr	r0
L_275:
	mov	r1,r2
	asl	r2
	asl	r2
	asl	r2
	sub	r1,r2
	asl	r2
	add	$_board,r2
	add	r3,r2
	movb	(r2),r2
	bicb	$-02,r2
	add	r2,02(sp)
	inc	r0
	cmp	r5,r0
	bne	L_278
	inc	r1
	cmp	r1,04(sp)
	bne	L_270
	br	L_277
L_294:
	clr	010(sp)
	jmp	L_264
	.section	.rodata
LC_7:
	.byte 0102,0117,0117,0115,041,0
	.section	.text.openCell,"ax",@progbits
	.even
	.globl	_openCell
_openCell:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	add	$-026,sp
	mov	040(sp),r0
	bis	042(sp),r0
	bge	L_405
	jmp	L_300
L_405:
	cmp	_field_w,040(sp)
	bgt	L_406
	jmp	L_300
L_406:
	cmp	_field_h,042(sp)
	bgt	L_407
	jmp	L_300
L_407:
	mov	040(sp),r2
	asl	r2
	asl	r2
	asl	r2
	sub	040(sp),r2
	asl	r2
	add	$_board,r2
	add	042(sp),r2
	movb	(r2),r0
	clc
	rorb	r0
	bit	r0,$01
	beq	L_408
	jmp	L_300
L_408:
	movb	(r2),r0
	clc
	rorb	r0
	asrb	r0
	bit	r0,$01
	beq	L_409
	jmp	L_300
L_409:
	movb	(r2),r0
	bit	r0,$01
	beq	L_410
	jmp	L_400
L_410:
	mov	$01,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	jsr	pc,_drawSmile
	bisb	$02,(r2)
	mov	050(sp),-(sp)
	mov	050(sp),-(sp)
	mov	$_drawCell,034(sp)
	jsr	pc,@034(sp)
	mov	054(sp),r1
	ash	$010,r1	
	clr	r0
	bisb	052(sp),r0
	bis	r1,r0
	mov	r0,_queue
	add	$012,sp
	mov	$01,012(sp)
	clr	06(sp)
	mov	$_queue,r1
	br	L_327
L_310:
	add	$02,r1
	cmp	06(sp),012(sp)
	blt	L_411
	jmp	L_300
L_411:
L_327:
	inc	06(sp)
	clr	r4
	bisb	(r1),r4
	clr	r0
	bisb	01(r1),r0
	mov	r0,010(sp)
	mov	r4,r0
	asl	r0
	asl	r0
	asl	r0
	sub	r4,r0
	asl	r0
	add	$_board,r0
	add	010(sp),r0
	movb	(r0),r0
	clc
	rorb	r0
	asrb	r0
	asrb	r0
	bit	r0,$017
	bne	L_310
	mov	r4,r0
	dec	r0
	mov	$-01,r5
	mov	r4,014(sp)
	mov	r1,020(sp)
	mov	r0,r1
L_311:
	mov	014(sp),r3
	tst	r5
	beq	L_325
	mov	r1,r3
L_325:
	mov	010(sp),r4
	dec	r4
	mov	$-01,r2
	tst	r5
	beq	L_392
	cmp	r3,$-01
	beq	L_401
L_392:
	mov	r1,(sp)
L_366:
	cmp	_field_w,r3
	bgt	L_402
L_323:
	inc	r2
	cmp	r2,$02
	beq	L_390
L_393:
	inc	r4
	tst	r5
	bne	L_366
L_315:
	tst	r2
	bne	L_366
	inc	r4
	mov	$01,r2
	cmp	_field_w,r3
	ble	L_323
L_402:
	cmp	r4,$-01
	beq	L_320
	cmp	_field_h,r4
	ble	L_323
	mov	r3,r0
	asl	r0
	asl	r0
	asl	r0
	sub	r3,r0
	asl	r0
	add	$_board,r0
	add	r4,r0
	mov	r0,024(sp)
	movb	(r0),r1
	clc
	rorb	r1
	bit	r1,$01
	bne	L_323
	movb	(r0),r1
	clc
	rorb	r1
	asrb	r1
	bit	r1,$01
	bne	L_323
	bisb	$02,(r0)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,@026(sp)
	mov	016(sp),r0
	asl	r0
	mov	r0,06(sp)
	clr	r1
	bisb	r3,r1
	mov	r1,030(sp)
	mov	r4,r0
	ash	$010,r0	
	mov	r0,022(sp)
	bis	r0,r1
	mov	06(sp),r0
	mov	r1,_queue(r0)
	inc	016(sp)
	inc	r2
	add	$04,sp
	cmp	r2,$02
	bne	L_393
L_390:
	mov	(sp),r1
L_313:
	inc	r5
	inc	r1
	cmp	r5,$02
	bne	L_311
	mov	020(sp),r1
	jmp	L_310
L_308:
	inc	r3
	cmp	r3,_field_w
	blt	L_303
L_304:
	mov	$03,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	jsr	pc,_drawSmile
	add	$06,sp
L_300:
	add	$026,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_401:
	cmp	r2,$01
	beq	L_313
L_403:
	mov	$01,r2
	cmp	r2,$01
	bne	L_403
	br	L_313
L_320:
	inc	r2
	cmp	r2,$02
	beq	L_390
	clr	r4
	tst	r5
	bne	L_366
	br	L_315
L_400:
	bisb	$02,(r2)
	mov	$02,_innercellcolor
	mov	042(sp),-(sp)
	mov	042(sp),-(sp)
	mov	$_drawCell,026(sp)
	jsr	pc,@026(sp)
	mov	$07,_innercellcolor
	movb	$01,_gameOver
	mov	$01,-(sp)
	mov	$_pauseGraph,r2
	jsr	pc,(r2)
	jsr	pc,_startLoseSound
	clr	-(sp)
	jsr	pc,(r2)
	clr	_shakeStep
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	mov	$_printTop,r2
	jsr	pc,(r2)
	mov	$LC_7,-(sp)
	mov	$01,-(sp)
	jsr	pc,(r2)
	add	$020,sp
	clr	r3
	tst	_field_w
	ble	L_304
	mov	022(sp),r4
L_303:
	tst	_field_h
	ble	L_308
	clr	r2
	mov	$07,r5
	mul	r3,r5
	asl	r5
	add	$_board,r5
	br	L_307
L_306:
	movb	(r0),r0
	clc
	rorb	r0
	asrb	r0
	bit	r0,$01
	bne	L_404
L_305:
	inc	r2
	cmp	r2,_field_h
	bge	L_308
L_307:
	mov	r5,r0
	add	r2,r0
	movb	(r0),r1
	clc
	rorb	r1
	bit	r1,$01
	bne	L_305
	movb	(r0),r1
	bit	r1,$01
	beq	L_306
	bisb	$02,(r0)
	mov	r2,-(sp)
	mov	r3,-(sp)
	jsr	pc,(r4)
	add	$04,sp
	br	L_305
L_404:
	mov	r2,-(sp)
	mov	r3,-(sp)
	jsr	pc,_drawWrongFlag
	add	$04,sp
	br	L_305
	.section	.text.processMenuClick,"ax",@progbits
	.even
	.globl	_processMenuClick
_processMenuClick:
	mov	02(sp),r0
	add	$-0360,r0
	cmp	r0,$0240
	bhi	L_412
	mov	04(sp),r0
	jsr	pc,_processMenuClick.part.0
L_412:
	rts	pc
	.section	.text.releaseCurrentCell,"ax",@progbits
	.even
	.globl	_releaseCurrentCell
_releaseCurrentCell:
	tstb	_hasCurrentCell
	bne	L_416
	rts	pc
L_416:
	jsr	pc,_hideMouse
	clr	r0
	bisb	_currentCell+01,r0
	mov	r0,-(sp)
	clr	r0
	bisb	_currentCell,r0
	mov	r0,-(sp)
	jsr	pc,_drawCell
	mov	$01,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	jsr	pc,_drawSmile
	jsr	pc,_showMouse
	clrb	_hasCurrentCell
	add	$012,sp
	rts	pc
	.section	.text.processClick,"ax",@progbits
	.even
	.globl	_processClick
_processClick:
	mov	r2,-(sp)
	mov	r3,-(sp)
	add	$-014,sp
	mov	_currentState,r0
	tst	r0
	bne	L_418
	tstb	026(sp)
	bne	L_417
	tstb	030(sp)
	beq	L_417
	mov	022(sp),r0
	add	$-0360,r0
	cmp	r0,$0240
	bhi	L_417
	mov	024(sp),r0
	jsr	pc,_processMenuClick.part.0
L_417:
	add	$014,sp
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_418:
	cmp	022(sp),_smileX
	blt	L_455
	jmp	L_451
L_455:
L_422:
	tstb	_gameOver
	bne	L_417
	cmp	022(sp),_offset_x
	bge	L_456
	jmp	L_424
L_456:
	cmp	024(sp),_offset_y
	bge	L_457
	jmp	L_424
L_457:
	mov	022(sp),r0
	sub	_offset_x,r0
	ash	$-04,r0	
	cmp	r0,_field_w
	blt	L_458
	jmp	L_424
L_458:
	mov	024(sp),r1
	sub	_offset_y,r1
	ash	$-04,r1	
	cmp	r1,_field_h
	blt	L_459
	jmp	L_424
L_459:
	clr	r2
	bisb	_currentCell,r2
	cmp	r0,r2
	bne	L_460
	jmp	L_452
L_460:
L_426:
	tstb	030(sp)
	bne	L_461
	jmp	L_424
L_461:
	mov	r0,(sp)
	mov	r1,02(sp)
	jsr	pc,_hideMouse
	mov	(sp),r0
	mov	02(sp),r1
	tstb	026(sp)
	bne	L_462
	jmp	L_428
L_462:
L_432:
	mov	r0,r2
	asl	r2
	asl	r2
	asl	r2
	sub	r0,r2
	mov	r2,010(sp)
	asl	r2
	add	$_board,r2
	add	r1,r2
	mov	r2,06(sp)
	movb	(r2),r3
	clc
	rorb	r3
	bit	r3,$01
	bne	L_433
	movb	@06(sp),r3
	clc
	rorb	r3
	asrb	r3
	bit	r3,$01
	bne	L_434
	cmp	_flags,_total_mines
	bge	L_433
L_434:
	mov	010(sp),r2
	asl	r2
	add	$_board,r2
	add	r1,r2
	mov	r2,010(sp)
	movb	$04,r3
	bicb	(r2),r3
	movb	r3,012(sp)
	movb	(r2),r2
	bicb	$04,r2
	bisb	r3,r2
	movb	r2,@010(sp)
	mov	r1,-(sp)
	mov	r0,-(sp)
	jsr	pc,_drawCell
	movb	@014(sp),r0
	clc
	rorb	r0
	asrb	r0
	add	$04,sp
	bit	r0,$01
	bne	L_463
	jmp	L_439
L_463:
	mov	$01,r0
L_435:
	add	_flags,r0
	mov	r0,_flags
	mov	_total_mines,r1
	sub	r0,r1
	mov	r1,-(sp)
	mov	_offset_y,r2
	add	$-033,r2
	mov	r2,-(sp)
	mov	_offset_x,-(sp)
	jsr	pc,_drawNumberDisplay
	add	$06,sp
L_433:
	jsr	pc,_showMouse
	jmp	L_417
L_451:
	mov	_smileX,r0
	add	$033,r0
	cmp	022(sp),r0
	ble	L_464
	jmp	L_422
L_464:
	cmp	024(sp),_smileY
	bge	L_465
	jmp	L_422
L_465:
	mov	_smileY,r0
	add	$033,r0
	cmp	024(sp),r0
	ble	L_466
	jmp	L_422
L_466:
	tstb	_hasCurrentCell
	beq	L_467
	jmp	L_453
L_467:
L_423:
	tstb	030(sp)
	bne	L_468
	jmp	L_417
L_468:
	tstb	026(sp)
	beq	L_469
	jmp	L_417
L_469:
	jsr	pc,_hideMouse
	mov	_smileY,r2
	add	$034,r2
	mov	r2,-(sp)
	mov	_smileX,r3
	add	$034,r3
	mov	r3,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	jsr	pc,_drawPressedButton
	mov	$01,-(sp)
	mov	_smileY,r0
	add	$02,r0
	mov	r0,-(sp)
	mov	_smileX,r1
	add	$02,r1
	mov	r1,-(sp)
	mov	$_drawSmile,r0
	mov	r0,016(sp)
	jsr	pc,(r0)
	mov	_smileY,r2
	add	$034,r2
	mov	r2,-(sp)
	mov	_smileX,r3
	add	$034,r3
	mov	r3,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	jsr	pc,_drawButton
	mov	$01,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	mov	034(sp),r0
	jsr	pc,(r0)
	movb	$01,_initBySmile
	jsr	pc,_drawInitialBoard
	jsr	pc,_showMouse
	add	$034,sp
	jmp	L_417
L_424:
	tstb	_hasCurrentCell
	bne	L_470
	jmp	L_417
L_470:
	jsr	pc,_hideMouse
	clr	r0
	bisb	_currentCell+01,r0
	mov	r0,-(sp)
	clr	r1
	bisb	_currentCell,r1
	mov	r1,-(sp)
	jsr	pc,_drawCell
	mov	$01,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	jsr	pc,_drawSmile
	jsr	pc,_showMouse
	clrb	_hasCurrentCell
	add	$012,sp
	jmp	L_417
L_452:
	clr	r3
	bisb	_currentCell+01,r3
	cmp	r1,r3
	beq	L_471
	jmp	L_426
L_471:
	mov	r0,(sp)
	mov	r1,02(sp)
	jsr	pc,_hideMouse
	mov	(sp),r0
	mov	02(sp),r1
	tstb	026(sp)
	beq	L_431
	tstb	030(sp)
	bne	L_472
	jmp	L_433
L_472:
	jmp	L_432
L_428:
	mov	r0,r3
	asl	r3
	asl	r3
	asl	r3
	sub	r0,r3
	asl	r3
	add	$_board,r3
	add	r1,r3
	mov	r3,06(sp)
	movb	(r3),r2
	clc
	rorb	r2
	asrb	r2
	bit	r2,$01
	beq	L_473
	jmp	L_433
L_473:
	movb	(r3),r2
	clc
	rorb	r2
	bit	r2,$01
	beq	L_474
	jmp	L_433
L_474:
L_437:
	mov	r1,r3
	ash	$010,r3	
	mov	r3,06(sp)
	clr	r2
	bisb	r0,r2
	bis	r3,r2
	mov	r2,_currentCell
	mov	$04,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	mov	r0,06(sp)
	mov	r1,010(sp)
	jsr	pc,_drawSmile
	mov	06(sp),r0
	ash	$04,r0	
	add	_offset_x,r0
	mov	010(sp),r1
	ash	$04,r1	
	add	_offset_y,r1
	mov	$017,r3
	add	r1,r3
	mov	r3,-(sp)
	mov	$017,r2
	add	r0,r2
	mov	r2,-(sp)
	mov	r1,-(sp)
	mov	r0,-(sp)
	jsr	pc,_drawPressedButton
	movb	$01,_hasCurrentCell
	add	$016,sp
	jmp	L_433
L_453:
	jsr	pc,_hideMouse
	clr	r0
	bisb	_currentCell+01,r0
	mov	r0,-(sp)
	clr	r1
	bisb	_currentCell,r1
	mov	r1,-(sp)
	jsr	pc,_drawCell
	mov	$01,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	jsr	pc,_drawSmile
	jsr	pc,_showMouse
	clrb	_hasCurrentCell
	add	$012,sp
	jmp	L_423
L_431:
	mov	r0,r3
	asl	r3
	asl	r3
	asl	r3
	sub	r0,r3
	asl	r3
	add	$_board,r3
	add	r1,r3
	mov	r3,06(sp)
	movb	(r3),r2
	clc
	rorb	r2
	asrb	r2
	bit	r2,$01
	beq	L_475
	jmp	L_433
L_475:
	movb	(r3),r2
	clc
	rorb	r2
	bit	r2,$01
	beq	L_476
	jmp	L_433
L_476:
	tstb	030(sp)
	bne	L_437
	tstb	_hasCurrentCell
	bne	L_477
	jmp	L_433
L_477:
	clrb	_hasCurrentCell
	tstb	_firstClick
	bne	L_454
L_438:
	mov	r1,-(sp)
	mov	r0,-(sp)
	jsr	pc,_openCell
	add	$04,sp
	tstb	_gameOver
	beq	L_478
	jmp	L_433
L_478:
	jsr	pc,_checkWinCondition
	jmp	L_433
L_439:
	mov	$-01,r0
	jmp	L_435
L_454:
	mov	r1,-(sp)
	mov	r0,-(sp)
	mov	r0,04(sp)
	mov	r1,06(sp)
	jsr	pc,_generateMines
	clrb	_firstClick
	mov	$_OnFrameEvent,-(sp)
	jsr	pc,_setOnFrame
	add	$06,sp
	mov	02(sp),r1
	mov	(sp),r0
	br	L_438
	.section	.text.initCellSprites,"ax",@progbits
	.even
	.globl	_initCellSprites
_initCellSprites:
	mov	r2,-(sp)
	mov	r3,-(sp)
	mov	r4,-(sp)
	mov	$017,-(sp)
	mov	$017,-(sp)
	clr	-(sp)
	clr	-(sp)
	jsr	pc,_drawButton
	mov	$01,-(sp)
	mov	$_pauseGraph,r2
	jsr	pc,(r2)
	mov	$0200,-(sp)
	jsr	pc,_getmemPPU
	mov	r0,_cell_sprite_addr
	mov	r0,-(sp)
	mov	$-0100000,-(sp)
	mov	$_copySprite,r3
	jsr	pc,(r3)
	clr	-(sp)
	jsr	pc,(r2)
	mov	_innercellcolor,-(sp)
	mov	$017,-(sp)
	mov	$017,-(sp)
	clr	-(sp)
	clr	-(sp)
	jsr	pc,_fillRect
	mov	$017,-(sp)
	mov	$017,-(sp)
	clr	r1
	clr	r0
	jsr	pc,_rect.constprop.0
	add	$040,sp
	mov	$01,-(sp)
	jsr	pc,(r2)
	mov	$0200,-(sp)
	jsr	pc,_getmemPPU
	mov	r0,_opened_cell_sprite_addr
	mov	r0,-(sp)
	mov	$-0100000,-(sp)
	jsr	pc,(r3)
	clr	-(sp)
	jsr	pc,(r2)
	add	$012,sp
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
	.section	.rodata
LC_8:
	.byte 0105,0123,0103,050,0101,0122,062,051,040,055,040,0145,0170,0151,0164,0
	.section	.text.main,"ax",@progbits
	.even
	.globl	_main
_main:
	mov	r2,-(sp)
	mov	r3,-(sp)
	add	$-014,sp
	jsr	pc,___main
	mov	$_resetScreen,r2
	jsr	pc,(r2)
	jsr	pc,_initMouse
	tstb	r0
	bne	L_530
L_480:
	add	$014,sp
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_530:
	jsr	pc,_initKeyb
	tstb	r0
	beq	L_480
	jsr	pc,_initGraph
	tstb	r0
	beq	L_480
	mov	$_OnMouseEvent,-(sp)
	jsr	pc,_setOnClick
	mov	$_OnKeyEvent,-(sp)
	jsr	pc,_setOnKeyEvent
	clr	-(sp)
	clr	-(sp)
	jsr	pc,_setPalette
	mov	r0,012(sp)
	mov	r1,010(sp)
	jsr	pc,_initCellSprites
	jsr	pc,_clearScreen
	mov	012(sp),r0
	mov	010(sp),r1
	mov	r1,-(sp)
	clc
	ror	r0
	ror	r1
	ashc	$-017,r0	
	mov	r1,-(sp)
	jsr	pc,_setPalette
	mov	_currentState,r0
	add	$014,sp
	mov	$_printBottom,04(sp)
	mov	$_hideMouse,012(sp)
	cmp	r0,$02
	bne	L_484
	br	L_490
L_486:
	mov	_currentState,r0
	cmp	r0,$01
	beq	L_531
L_491:
	mov	_currentState,r0
	cmp	r0,$02
	beq	L_490
L_484:
	mov	_currentState,r0
	tst	r0
	bne	L_486
	clr	-(sp)
	jsr	pc,_setOnFrame
	clr	_frameCounter
	jsr	pc,_drawMenu
	movb	$01,_needClear
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	jsr	pc,@012(sp)
	mov	$LC_8,-(sp)
	mov	$01,-(sp)
	jsr	pc,@016(sp)
	mov	$LC_5,-(sp)
	mov	$022,-(sp)
	jsr	pc,@022(sp)
	add	$016,sp
L_488:
	mov	_currentState,r0
	tst	r0
	bne	L_491
	movb	_hasPendingClick,r0
	tstb	r0
	beq	L_488
	clrb	_hasPendingClick
	movb	_pendingDown,07(sp)
	movb	_pendingLeft,r0
	mov	_pendingY,010(sp)
	mov	_pendingX,r1
	movb	07(sp),-(sp)
	mov	$01,r3
	xor	r3,r0
	movb	r0,-(sp)
	mov	014(sp),-(sp)
	mov	r1,-(sp)
	jsr	pc,_processClick
	add	$010,sp
	br	L_488
L_490:
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	jsr	pc,_printTop
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	jsr	pc,@014(sp)
	jsr	pc,@022(sp)
	add	$010,sp
L_485:
	mov	_ay_done,r0
	tst	r0
	beq	L_485
	jsr	pc,_finishGraph
	jsr	pc,_finishMouse
	jsr	pc,_finishKeyb
	mov	_cell_sprite_addr,r0
	bne	L_532
L_499:
	mov	_opened_cell_sprite_addr,r0
	bne	L_533
L_500:
	mov	_ay_player_ppu,r0
	bne	L_534
L_501:
	mov	_ay_effect_ppu,r0
	bne	L_535
	jsr	pc,(r2)
	jmp	L_480
L_531:
	jsr	pc,@012(sp)
	jsr	pc,_clearScreen
	clrb	_initBySmile
	jsr	pc,_drawInitialBoard
	clrb	_hasPendingClick
	jsr	pc,_showMouse
L_497:
	mov	_currentState,r0
	cmp	r0,$01
	beq	L_536
	jmp	L_491
L_536:
	mov	_frameCounter,r0
	cmp	r0,$061
	blos	L_494
	mov	_frameCounter,r0
	add	$-062,r0
	mov	r0,_frameCounter
	tstb	_gameOver
	bne	L_494
	mov	_seconds,r0
	inc	r0
	mov	r0,r1
	cmp	r0,$01747
	ble	L_496
	mov	$01747,r1
	mov	r1,r0
L_496:
	mov	r1,_seconds
	mov	r0,-(sp)
	mov	_offset_y,r3
	add	$-033,r3
	mov	r3,-(sp)
	mov	_field_w,r0
	ash	$04,r0	
	add	_offset_x,r0
	add	$-061,r0
	mov	r0,-(sp)
	jsr	pc,_drawNumberDisplay
	add	$06,sp
L_494:
	movb	_hasPendingClick,r0
	tstb	r0
	beq	L_497
	clrb	_hasPendingClick
	movb	_pendingDown,07(sp)
	movb	_pendingLeft,r0
	mov	_pendingY,010(sp)
	mov	_pendingX,r1
	movb	07(sp),-(sp)
	mov	$01,r3
	xor	r3,r0
	movb	r0,-(sp)
	mov	014(sp),-(sp)
	mov	r1,-(sp)
	jsr	pc,_processClick
	add	$010,sp
	br	L_497
L_535:
	mov	r0,-(sp)
	jsr	pc,_freememPPU
	add	$02,sp
	jsr	pc,(r2)
	jmp	L_480
L_534:
	mov	r0,-(sp)
	jsr	pc,_freememPPU
	add	$02,sp
	br	L_501
L_533:
	mov	r0,-(sp)
	jsr	pc,_freememPPU
	add	$02,sp
	br	L_500
L_532:
	mov	r0,-(sp)
	jsr	pc,_freememPPU
	add	$02,sp
	jmp	L_499
	.section	.rodata.CSWTCH.231,"a"
	.even
_CSWTCH.231:
	.word	01
	.word	04
	.word	02
	.globl	_palette
	.section	.bss.palette,"aw",@nobits
	.even
_palette:
	.=.+ 04
	.globl	_cells_to_draw
	.section	.bss.cells_to_draw,"aw",@nobits
	.even
_cells_to_draw:
	.=.+ 02140
	.globl	_shakeStep
	.section	.data.shakeStep,"aw"
	.even
_shakeStep:
	.word	-01
	.globl	_shakePattern
	.section	.rodata.shakePattern,"a"
	.even
_shakePattern:
	.word	07
	.word	07
	.word	0
	.word	0
	.word	06
	.word	06
	.word	0
	.word	0
	.word	05
	.word	05
	.word	0
	.word	0
	.word	04
	.word	04
	.word	0
	.word	0
	.word	02
	.word	02
	.word	0
	.word	0
	.word	01
	.word	01
	.word	0
	.word	0
	.globl	_frameCounter
	.section	.bss.frameCounter,"aw",@nobits
	.even
_frameCounter:
	.=.+ 02
	.globl	_offset_y
	.section	.bss.offset_y,"aw",@nobits
	.even
_offset_y:
	.=.+ 02
	.globl	_offset_x
	.section	.bss.offset_x,"aw",@nobits
	.even
_offset_x:
	.=.+ 02
	.globl	_pendingDown
	.section	.bss.pendingDown,"aw",@nobits
_pendingDown:
	.=.+ 01
	.globl	_pendingLeft
	.section	.data.pendingLeft,"aw"
_pendingLeft:
	.byte	01
	.globl	_pendingY
	.section	.bss.pendingY,"aw",@nobits
	.even
_pendingY:
	.=.+ 02
	.globl	_pendingX
	.section	.bss.pendingX,"aw",@nobits
	.even
_pendingX:
	.=.+ 02
	.globl	_hasPendingClick
	.section	.bss.hasPendingClick,"aw",@nobits
_hasPendingClick:
	.=.+ 01
	.globl	_emptystr
	.section	.rodata
LC_9:
	.byte 040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,040,0
	.section	.data.emptystr,"aw"
	.even
_emptystr:
	.word	LC_9
	.globl	_smileY
	.section	.bss.smileY,"aw",@nobits
	.even
_smileY:
	.=.+ 02
	.globl	_smileX
	.section	.bss.smileX,"aw",@nobits
	.even
_smileX:
	.=.+ 02
	.globl	_initBySmile
	.section	.bss.initBySmile,"aw",@nobits
_initBySmile:
	.=.+ 01
	.globl	_currentMode
	.section	.data.currentMode,"aw"
_currentMode:
	.byte	0377
	.globl	_currentState
	.section	.bss.currentState,"aw",@nobits
	.even
_currentState:
	.=.+ 02
	.globl	_firstClick
	.section	.data.firstClick,"aw"
_firstClick:
	.byte	01
	.globl	_gameWon
	.section	.bss.gameWon,"aw",@nobits
_gameWon:
	.=.+ 01
	.globl	_gameOver
	.section	.bss.gameOver,"aw",@nobits
_gameOver:
	.=.+ 01
	.globl	_board_copy
	.section	.bss.board_copy,"aw",@nobits
_board_copy:
	.=.+ 01060
	.globl	_board
	.section	.bss.board,"aw",@nobits
_board:
	.=.+ 01060
	.globl	_queue
	.section	.bss.queue,"aw",@nobits
	.even
_queue:
	.=.+ 02140
	.globl	_seconds
	.section	.bss.seconds,"aw",@nobits
	.even
_seconds:
	.=.+ 02
	.globl	_innercellcolor
	.section	.data.innercellcolor,"aw"
	.even
_innercellcolor:
	.word	07
	.globl	_flags
	.section	.bss.flags,"aw",@nobits
	.even
_flags:
	.=.+ 02
	.globl	_total_mines
	.section	.data.total_mines,"aw"
	.even
_total_mines:
	.word	012
	.globl	_field_h
	.section	.data.field_h,"aw"
	.even
_field_h:
	.word	011
	.globl	_field_w
	.section	.data.field_w,"aw"
	.even
_field_w:
	.word	011
	.globl	_needClear
	.section	.bss.needClear,"aw",@nobits
_needClear:
	.=.+ 01
	.globl	_hasCurrentCell
	.section	.bss.hasCurrentCell,"aw",@nobits
_hasCurrentCell:
	.=.+ 01
	.globl	_currentCell
	.section	.bss.currentCell,"aw",@nobits
	.even
_currentCell:
	.=.+ 02
	.globl	_opened_cell_sprite_addr
	.section	.bss.opened_cell_sprite_addr,"aw",@nobits
	.even
_opened_cell_sprite_addr:
	.=.+ 02
	.globl	_cell_sprite_addr
	.section	.bss.cell_sprite_addr,"aw",@nobits
	.even
_cell_sprite_addr:
	.=.+ 02
	.globl	_menuLabels
	.section	.rodata
LC_10:
	.byte 0102,0105,0107,0111,0116,0116,0105,0122,0
LC_11:
	.byte 0101,0115,0101,0124,0105,0125,0122,0
LC_12:
	.byte 0120,0122,0117,0106,0105,0123,0123,0111,0117,0116,0101,0114,0
LC_13:
	.byte 0105,0130,0111,0124,0
	.section	.data.menuLabels,"aw"
	.even
_menuLabels:
	.word	LC_10
	.word	LC_11
	.word	LC_12
	.word	LC_13
	.globl	_ay_ready
	.section	.bss.ay_ready,"aw",@nobits
_ay_ready:
	.=.+ 01
	.globl	_ay_player_ppu
	.section	.bss.ay_player_ppu,"aw",@nobits
	.even
_ay_player_ppu:
	.=.+ 02
	.globl	_ay_effect_ppu
	.section	.bss.ay_effect_ppu,"aw",@nobits
	.even
_ay_effect_ppu:
	.=.+ 02
	.globl	_ay_done
	.section	.data.ay_done,"aw"
	.even
_ay_done:
	.word	01
	.section	.rodata.lose_sound_data,"a"
	.even
_lose_sound_data:
	.byte 0357,0120,01,037,0257,0367,01,0257,0173,02,0257,0370,03,0220,0220,0177,0250,010,020,037,037,0357,0367,01,037,0257,0173,02,0257,0370,03,0177,0250,010,020,0220,0137,037,037,037,0136,020,036,036,0356,0367,01,037,0256,0173,02,0256,0370,03,0176,0250,010,020,0220,0136,037,036,036,0135,020,035,035,0355,0367,01,037,0255,0173,02,0255,0370,03,0175,0250,010,020,0220,0135,037,035,035,0134,020,034,034,0354,0367,01,037,0254,0173,02,0254,0370,03,0174,0250,010,020,0220,0134,037,034,034,0133,020,033,033,0353,0367,01,037,0253,0173,02,0253,0370,03,0173,0250,010,020,0220,0133,037,033,033,0132,020,032,032,0352,0367,01,037,0252,0173,02,0252,0370,03,0172,0250,010,020,0220,0132,037,032,032,0131,020,031,031,0351,0367,01,037,0251,0173,02,0251,0370,03,0171,0250,010,020,0220,0131,037,031,031,0130,020,030,030,0350,0367,01,037,0250,0173,02,0250,0370,03,0170,0250,010,020,0220,0130,037,030,030,0127,020,027,027,0347,0367,01,037,0247,0173,02,0247,0370,03,0167,0250,010,020,0220,0127,037,027,027,0126,020,026,026,0346,0367,01,037,0246,0173,02,0246,0370,03,0166,0250,010,020,0220,0126,037,026,026,0125,020,025,025,0345,0367,01,037,0245,0173,02,0245,0370,03,0165,0250,010,020,0220,0125,037,025,025,0124,020,024,024,0344,0367,01,037,0244,0173,02,0244,0370,03,0164,0250,010,020,0220,0124,037,024,024,0123,020,023,023,0343,0367,01,037,0243,0173,02,0243,0370,03,0163,0250,010,020,0220,0123,037,023,023,0122,020,022,022,0342,0367,01,037,0242,0173,02,0242,0370,03,0162,0250,010,020,0220,0122,037,022,022,0121,020,021,021,0341,0367,01,037,0241,0173,02,0241,0370,03,0161,0250,010,020,0220,0121,037,021,021,0320,040
	.globl	_segmentMap
	.section	.rodata.segmentMap,"a"
_segmentMap:
	.byte 077,06,0133,0117,0146,0155,0175,07,0177,0157
	.section	.data.g_seed,"aw"
	.even
_g_seed:
	.word	-066452
	.word	-071536

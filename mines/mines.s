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
	bhi	L_123
	mov	024(sp),r0
	asl	r0
	jmp	@L_126(r0)
	.section	.rodata.drawSmile,"a",@progbits
	.even
L_126:
	.word	L_130
	.word	L_129
	.word	L_128
	.word	L_127
	.word	L_125
	.section	.text.drawSmile
L_127:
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
L_131:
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
L_123:
	add	$06,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_125:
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
L_130:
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
L_129:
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
	jmp	L_131
L_128:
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
	beq	L_133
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
	beq	L_132
	inc	r3
	mov	r3,r0
	jsr	pc,_strlen
	mov	$023,r5
	sub	r0,r5
	asl	r5
	asl	r5
	mov	$0362,r0
	add	r5,r0
	mov	r0,(sp)
	add	$0115,r4
L_140:
	mov	(sp),r5
	br	L_137
L_138:
	mov	$01,-(sp)
	clr	-(sp)
	mov	r4,-(sp)
	mov	r5,-(sp)
	movb	r2,-(sp)
	jsr	pc,_putChar
	add	$010,r5
	add	$012,sp
	movb	(r3),r2
	beq	L_132
L_142:
	inc	r3
L_137:
	cmpb	r2,$012
	bne	L_138
	add	$013,r4
	mov	(sp),r5
	movb	(r3),r2
	bne	L_142
L_132:
	add	$02,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_133:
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
	beq	L_132
	inc	r3
	mov	r3,r0
	jsr	pc,_strlen
	add	$0113,r4
	mov	$023,r5
	sub	r0,r5
	asl	r5
	asl	r5
	mov	$0360,r0
	add	r5,r0
	mov	r0,(sp)
	br	L_140
	.section	.text.processMenuClick.part.0,"ax",@progbits
	.even
_processMenuClick.part.0:
	cmp	r0,$077
	ble	L_143
	cmp	r0,$0136
	ble	L_145
	cmp	r0,$0141
	ble	L_143
	cmp	r0,$0200
	ble	L_146
	cmp	r0,$0203
	ble	L_143
	cmp	r0,$0242
	ble	L_147
	add	$-0246,r0
	cmp	r0,$036
	bhi	L_149
	movb	$03,_currentMode
	jsr	pc,_hideMouse
	movb	$01,-(sp)
	mov	$03,-(sp)
	jsr	pc,_drawMenuButton
	jsr	pc,_showMouse
	mov	$02,_currentState
	add	$04,sp
L_143:
	rts	pc
L_149:
	rts	pc
L_145:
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
L_146:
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
L_147:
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
	bne	L_152
L_151:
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
L_152:
	jsr	pc,_clearScreen
	br	L_151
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
	beq	L_167
	cmp	_innercellcolor,$02
	beq	L_168
	mov	_opened_cell_sprite_addr,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,_drawSprite
	add	$06,sp
L_159:
	asl	r2
	add	$_board,r2
	add	016(sp),r2
	movb	(r2),r0
	bit	r0,$01
	bne	L_169
	movb	(r2),r0
	clc
	rorb	r0
	asrb	r0
	asrb	r0
	bicb	$-020,r0
	beq	L_154
	mov	$060,r1
	add	r0,r1
	decb	r0
	clr	r2
	cmpb	r0,$02
	blos	L_170
L_162:
	mov	$02,-(sp)
	mov	r2,-(sp)
	add	$03,r4
	mov	r4,-(sp)
	add	$05,r3
	mov	r3,-(sp)
	movb	r1,-(sp)
	jsr	pc,_putChar
	add	$012,sp
L_154:
	add	$04,sp
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_168:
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
	br	L_159
L_167:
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
	beq	L_154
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
L_169:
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
L_170:
	bic	$0177400,r0
	asl	r0
	mov	_CSWTCH.211(r0),r2
	br	L_162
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
	add	$-016,sp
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
	mov	_offset_y,r5
	add	$-033,r5
	mov	r5,-(sp)
	mov	_offset_x,-(sp)
	mov	$_drawNumberDisplay,r2
	jsr	pc,(r2)
	mov	_seconds,-(sp)
	mov	_offset_y,r0
	add	$-033,r0
	mov	r0,-(sp)
	mov	_field_w,r0
	ash	$04,r0	
	add	_offset_x,r0
	add	$-061,r0
	mov	r0,-(sp)
	jsr	pc,(r2)
	mov	_field_w,026(sp)
	add	$022,sp
	tst	04(sp)
	bgt	L_226
	jmp	L_174
L_226:
	mov	_field_h,r5
	mov	$_board_copy,r3
	mov	$_board,r4
	mov	04(sp),r0
	asl	r0
	asl	r0
	asl	r0
	sub	04(sp),r0
	asl	r0
	mov	r0,06(sp)
	mov	r0,r1
	add	r3,r1
	tst	r5
	bgt	L_227
	jmp	L_179
L_227:
	mov	$_board,010(sp)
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
	mov	r5,(sp)
	mov	r4,012(sp)
	mov	$_board,r4
L_175:
	mov	(sp),-(sp)
	mov	r4,r1
	mov	r3,r0
	mov	$_memcpy,r5
	jsr	pc,(r5)
	add	$016,r3
	add	$016,r4
	add	$02,sp
	sob	r2,L_175
	mov	(sp),r5
	mov	012(sp),r4
L_178:
	mov	06(sp),r2
	add	$_board,r2
	tst	r5
	ble	L_177
L_176:
	mov	r5,-(sp)
	clr	r1
	mov	r4,r0
	jsr	pc,_memset
	mov	$016,r0
	add	r4,r0
	add	$02,sp
	cmp	r2,r0
	beq	L_180
	mov	r5,-(sp)
	clr	r1
	jsr	pc,_memset
	add	$034,r4
	add	$02,sp
	cmp	r2,r4
	bne	L_176
L_180:
	tst	r5
	bgt	L_228
	jmp	L_174
L_228:
	movb	_initBySmile,015(sp)
	clr	010(sp)
	clr	r1
	mov	04(sp),012(sp)
L_187:
	mov	010(sp),r0
	tstb	015(sp)
	beq	L_222
	mov	010(sp),r3
	mul	$07,r3
	mov	r3,r2
	asl	r2
	mov	r2,06(sp)
	clr	r3
L_181:
	mov	06(sp),r2
	add	$_board_copy,r2
	add	r3,r2
	movb	(r2),r4
	clc
	rorb	r4
	bit	r4,$01
	beq	L_223
L_184:
	mov	r1,r2
	asl	r2
	mov	r0,_cells_to_draw(r2)
	inc	r3
	cmp	r5,r3
	bne	L_229
	jmp	L_195
L_229:
	add	04(sp),r0
	inc	r1
	br	L_181
L_177:
	mov	$016,r0
	add	r4,r0
	cmp	r2,r0
	beq	L_180
	add	$034,r4
	cmp	r2,r4
	bne	L_177
	br	L_180
L_179:
	mov	$016,r0
	add	r3,r0
	cmp	r0,r1
	beq	L_178
	add	$034,r3
	cmp	r1,r3
	bne	L_179
	br	L_178
L_223:
	movb	(r2),r2
	clc
	rorb	r2
	asrb	r2
	bit	r2,$01
	bne	L_184
	inc	r3
	cmp	r5,r3
	beq	L_182
	add	04(sp),r0
	br	L_181
L_222:
	mov	r1,r2
	clr	r3
L_183:
	mov	r2,r1
	inc	r1
	mov	r2,r4
	asl	r4
	mov	r0,_cells_to_draw(r4)
	mov	r3,r4
	inc	r4
	cmp	r4,r5
	beq	L_182
	add	04(sp),r0
	add	$02,r2
	asl	r1
	mov	r0,_cells_to_draw(r1)
	add	$02,r3
	add	04(sp),r0
	cmp	r5,r3
	bne	L_183
	mov	r2,r1
L_182:
	inc	010(sp)
	dec	012(sp)
	beq	L_230
	jmp	L_187
L_230:
L_225:
	tst	r1
	beq	L_174
	mov	r1,r2
	dec	r2
	cmp	r1,$01
	bne	L_231
	jmp	L_224
L_231:
	asl	r1
	mov	r1,010(sp)
	mov	r1,r3
	add	$_cells_to_draw-02,r3
	mov	$___umodhi3,06(sp)
	mov	r2,r5
L_190:
	jsr	pc,_lfsr
	mov	r2,r1
	inc	r1
	mov	r1,-(sp)
	mov	r0,-(sp)
	jsr	pc,@012(sp)
	add	$04,sp
	mov	(r3),r1
	asl	r0
	mov	_cells_to_draw(r0),(r3)
	mov	r1,_cells_to_draw(r0)
	dec	r2
	add	$-02,r3
	sob	r5,L_190
	mov	_field_w,04(sp)
L_189:
	mov	$___udivhi3,r5
	mov	010(sp),r2
	add	$-02,r2
	clc
	ror	r2
	inc	r2
	mov	$_cells_to_draw,r1
	mov	04(sp),r4
L_191:
	mov	(r1)+,r3
	mov	_cell_sprite_addr,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	mov	r1,010(sp)
	jsr	pc,(r5)
	add	$04,sp
	ash	$04,r0	
	add	_offset_y,r0
	mov	r0,-(sp)
	mov	r4,-(sp)
	mov	r3,-(sp)
	jsr	pc,@016(sp)
	add	$04,sp
	ash	$04,r0	
	add	_offset_x,r0
	mov	r0,-(sp)
	mov	$_drawSprite,r3
	jsr	pc,(r3)
	add	$06,sp
	mov	02(sp),r1
	dec	r2
	beq	L_232
	jmp	L_209
L_232:
L_174:
	mov	$01,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	mov	$_drawSmile,r5
	jsr	pc,(r5)
	mov	$01,_currentState
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	mov	$_printBottom,r0
	jsr	pc,(r0)
	mov	$LC_4,-(sp)
	mov	$01,-(sp)
	mov	$_printBottom,r1
	jsr	pc,(r1)
	mov	$LC_5,-(sp)
	mov	$022,-(sp)
	mov	$_printBottom,r3
	jsr	pc,(r3)
	add	$040,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_195:
	inc	r1
	inc	010(sp)
	dec	012(sp)
	beq	L_233
	jmp	L_187
L_233:
	jmp	L_225
L_209:
	mov	_field_w,r4
	br	L_191
L_224:
	asl	r1
	mov	r1,010(sp)
	mov	$___umodhi3,06(sp)
	br	L_189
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
	ble	L_241
	mov	_field_h,04(sp)
	tst	04(sp)
	ble	L_241
	clr	(sp)
	clr	r4
	mov	$_board,r5
	mov	_field_w,02(sp)
L_238:
	clr	r2
	mov	(sp),r3
	mul	$07,r3
	asl	r3
	mov	04(sp),r1
L_237:
	mov	r5,r0
	add	r3,r0
	add	r2,r0
	movb	(r0),r0
	clc
	rorb	r0
	bit	r0,$01
	bne	L_236
	inc	r4
L_236:
	inc	r2
	sob	r1,L_237
	inc	(sp)
	dec	02(sp)
	beq	L_245
	jmp	L_238
L_245:
L_235:
	cmp	_total_mines,r4
	beq	L_244
	add	$06,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_244:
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
L_241:
	clr	r4
	br	L_235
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
	bne	L_285
	tst	r3
	cln
L_285:
	bne	L_247
	mov	$-066452,r2
	mov	$-071536,r3
L_247:
	mov	r2,_g_seed
	mov	r3,_g_seed+02
	mov	_field_w,r5
	mov	_field_h,012(sp)
	mov	_total_mines,(sp)
	tst	(sp)
	ble	L_256
	mov	012(sp),r1
	mul	r5,r1
	mov	r1,r0
	add	$-010,r0
	mov	$01,010(sp)
	cmp	r0,(sp)
	bgt	L_286
	jmp	L_282
L_286:
L_252:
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
L_255:
	mov	04(sp),-(sp)
	clr	-(sp)
	jsr	pc,_random_range
	mov	r0,r5
	mov	06(sp),-(sp)
	clr	-(sp)
	jsr	pc,_random_range
	add	$010,sp
	cmp	r3,r5
	bgt	L_253
	cmp	06(sp),r5
	blt	L_253
	mov	040(sp),r1
	sub	010(sp),r1
	cmp	r1,r0
	bgt	L_253
	mov	010(sp),r1
	add	040(sp),r1
	cmp	r1,r0
	bge	L_254
L_253:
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
	bne	L_254
	bisb	$01,(r1)
	inc	r4
L_254:
	cmp	(sp),r4
	bgt	L_255
	mov	016(sp),r5
L_256:
	tst	r5
	ble	L_246
	mov	$02,r1
	add	r5,r1
	mov	$02,r0
	tst	012(sp)
	ble	L_251
	mov	$02,04(sp)
	clr	r0
	mov	012(sp),r1
	add	$02,r1
	mov	r1,020(sp)
	mov	r5,016(sp)
	mov	r5,022(sp)
L_250:
	mov	$02,r5
	mov	$07,r1
	mul	r0,r1
	mov	r1,r0
	asl	r0
	mov	r0,010(sp)
	mov	020(sp),r3
	sub	r5,r3
	mov	022(sp),r4
L_267:
	mov	$-02,r0
	add	r5,r0
	mov	r0,(sp)
	mov	010(sp),r0
	add	$_board,r0
	add	(sp),r0
	movb	(r0),r0
	bit	r0,$01
	beq	L_283
L_257:
	inc	r5
	sob	r3,L_267
	dec	016(sp)
	beq	L_287
	jmp	L_278
L_287:
L_246:
	add	$024,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_278:
	mov	04(sp),r0
	dec	r0
	inc	04(sp)
	br	L_250
L_251:
	mov	r0,r2
	inc	r2
	cmp	r2,r1
	beq	L_246
L_284:
	cmp	r5,r0
	beq	L_246
	add	$02,r0
	mov	r0,r2
	inc	r2
	cmp	r2,r1
	bne	L_284
	br	L_246
L_283:
	mov	04(sp),r1
	add	$-03,r1
	clr	02(sp)
	mov	$-03,r0
	add	r5,r0
	mov	r0,06(sp)
	mov	r3,014(sp)
L_258:
	mov	06(sp),r0
	cmp	r1,$-01
	beq	L_261
L_266:
	mov	r5,r2
	sub	r0,r2
L_259:
	cmp	r4,r1
	bgt	L_262
	inc	r0
	sob	r2,L_259
L_260:
	inc	r1
	cmp	r1,04(sp)
	bne	L_258
L_265:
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
	br	L_257
L_261:
	mov	r0,r2
	inc	r2
	cmp	r2,r5
	beq	L_260
	add	$02,r0
	cmp	r5,r0
	bne	L_261
	inc	r1
	cmp	r1,04(sp)
	bne	L_258
	br	L_265
L_262:
	mov	r0,r3
	cmp	r0,$-01
	beq	L_271
	cmp	012(sp),r0
	bgt	L_263
	inc	r0
	cmp	r0,r5
	bne	L_266
	inc	r1
	cmp	r1,04(sp)
	bne	L_258
	br	L_265
L_271:
	clr	r3
	clr	r0
L_263:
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
	bne	L_266
	inc	r1
	cmp	r1,04(sp)
	bne	L_258
	br	L_265
L_282:
	clr	010(sp)
	jmp	L_252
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
	bge	L_393
	jmp	L_288
L_393:
	cmp	_field_w,040(sp)
	bgt	L_394
	jmp	L_288
L_394:
	cmp	_field_h,042(sp)
	bgt	L_395
	jmp	L_288
L_395:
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
	beq	L_396
	jmp	L_288
L_396:
	movb	(r2),r0
	clc
	rorb	r0
	asrb	r0
	bit	r0,$01
	beq	L_397
	jmp	L_288
L_397:
	movb	(r2),r0
	bit	r0,$01
	beq	L_398
	jmp	L_388
L_398:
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
	br	L_315
L_298:
	add	$02,r1
	cmp	06(sp),012(sp)
	blt	L_399
	jmp	L_288
L_399:
L_315:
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
	bne	L_298
	mov	r4,r0
	dec	r0
	mov	$-01,r5
	mov	r4,014(sp)
	mov	r1,020(sp)
	mov	r0,r1
L_299:
	mov	014(sp),r3
	tst	r5
	beq	L_313
	mov	r1,r3
L_313:
	mov	010(sp),r4
	dec	r4
	mov	$-01,r2
	tst	r5
	beq	L_380
	cmp	r3,$-01
	beq	L_389
L_380:
	mov	r1,(sp)
L_354:
	cmp	_field_w,r3
	bgt	L_390
L_311:
	inc	r2
	cmp	r2,$02
	beq	L_378
L_381:
	inc	r4
	tst	r5
	bne	L_354
L_303:
	tst	r2
	bne	L_354
	inc	r4
	mov	$01,r2
	cmp	_field_w,r3
	ble	L_311
L_390:
	cmp	r4,$-01
	beq	L_308
	cmp	_field_h,r4
	ble	L_311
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
	bne	L_311
	movb	(r0),r1
	clc
	rorb	r1
	asrb	r1
	bit	r1,$01
	bne	L_311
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
	bne	L_381
L_378:
	mov	(sp),r1
L_301:
	inc	r5
	inc	r1
	cmp	r5,$02
	bne	L_299
	mov	020(sp),r1
	jmp	L_298
L_296:
	inc	r3
	cmp	r3,_field_w
	blt	L_291
L_292:
	mov	$03,-(sp)
	mov	_smileY,-(sp)
	mov	_smileX,-(sp)
	jsr	pc,_drawSmile
	add	$06,sp
L_288:
	add	$026,sp
	mov	(sp)+,r5
	mov	(sp)+,r4
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_389:
	cmp	r2,$01
	beq	L_301
L_391:
	mov	$01,r2
	cmp	r2,$01
	bne	L_391
	br	L_301
L_308:
	inc	r2
	cmp	r2,$02
	beq	L_378
	clr	r4
	tst	r5
	bne	L_354
	br	L_303
L_388:
	bisb	$02,(r2)
	mov	$02,_innercellcolor
	mov	042(sp),-(sp)
	mov	042(sp),-(sp)
	mov	$_drawCell,026(sp)
	jsr	pc,@026(sp)
	mov	$07,_innercellcolor
	movb	$01,_gameOver
	clr	_shakeStep
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	mov	$_printTop,r2
	jsr	pc,(r2)
	mov	$LC_7,-(sp)
	mov	$01,-(sp)
	jsr	pc,(r2)
	add	$014,sp
	clr	r3
	tst	_field_w
	ble	L_292
	mov	022(sp),r4
L_291:
	tst	_field_h
	ble	L_296
	clr	r2
	mov	$07,r5
	mul	r3,r5
	asl	r5
	add	$_board,r5
	br	L_295
L_294:
	movb	(r0),r0
	clc
	rorb	r0
	asrb	r0
	bit	r0,$01
	bne	L_392
L_293:
	inc	r2
	cmp	r2,_field_h
	bge	L_296
L_295:
	mov	r5,r0
	add	r2,r0
	movb	(r0),r1
	clc
	rorb	r1
	bit	r1,$01
	bne	L_293
	movb	(r0),r1
	bit	r1,$01
	beq	L_294
	bisb	$02,(r0)
	mov	r2,-(sp)
	mov	r3,-(sp)
	jsr	pc,(r4)
	add	$04,sp
	br	L_293
L_392:
	mov	r2,-(sp)
	mov	r3,-(sp)
	jsr	pc,_drawWrongFlag
	add	$04,sp
	br	L_293
	.section	.text.processMenuClick,"ax",@progbits
	.even
	.globl	_processMenuClick
_processMenuClick:
	mov	02(sp),r0
	add	$-0360,r0
	cmp	r0,$0240
	bhi	L_400
	mov	04(sp),r0
	jsr	pc,_processMenuClick.part.0
L_400:
	rts	pc
	.section	.text.releaseCurrentCell,"ax",@progbits
	.even
	.globl	_releaseCurrentCell
_releaseCurrentCell:
	tstb	_hasCurrentCell
	bne	L_404
	rts	pc
L_404:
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
	bne	L_406
	tstb	026(sp)
	bne	L_405
	tstb	030(sp)
	beq	L_405
	mov	022(sp),r0
	add	$-0360,r0
	cmp	r0,$0240
	bhi	L_405
	mov	024(sp),r0
	jsr	pc,_processMenuClick.part.0
L_405:
	add	$014,sp
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_406:
	cmp	022(sp),_smileX
	blt	L_443
	jmp	L_439
L_443:
L_410:
	tstb	_gameOver
	bne	L_405
	cmp	022(sp),_offset_x
	bge	L_444
	jmp	L_412
L_444:
	cmp	024(sp),_offset_y
	bge	L_445
	jmp	L_412
L_445:
	mov	022(sp),r0
	sub	_offset_x,r0
	ash	$-04,r0	
	cmp	r0,_field_w
	blt	L_446
	jmp	L_412
L_446:
	mov	024(sp),r1
	sub	_offset_y,r1
	ash	$-04,r1	
	cmp	r1,_field_h
	blt	L_447
	jmp	L_412
L_447:
	clr	r2
	bisb	_currentCell,r2
	cmp	r0,r2
	bne	L_448
	jmp	L_440
L_448:
L_414:
	tstb	030(sp)
	bne	L_449
	jmp	L_412
L_449:
	mov	r0,(sp)
	mov	r1,02(sp)
	jsr	pc,_hideMouse
	mov	(sp),r0
	mov	02(sp),r1
	tstb	026(sp)
	bne	L_450
	jmp	L_416
L_450:
L_420:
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
	bne	L_421
	movb	@06(sp),r3
	clc
	rorb	r3
	asrb	r3
	bit	r3,$01
	bne	L_422
	cmp	_flags,_total_mines
	bge	L_421
L_422:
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
	bne	L_451
	jmp	L_427
L_451:
	mov	$01,r0
L_423:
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
L_421:
	jsr	pc,_showMouse
	jmp	L_405
L_439:
	mov	_smileX,r0
	add	$033,r0
	cmp	022(sp),r0
	ble	L_452
	jmp	L_410
L_452:
	cmp	024(sp),_smileY
	bge	L_453
	jmp	L_410
L_453:
	mov	_smileY,r0
	add	$033,r0
	cmp	024(sp),r0
	ble	L_454
	jmp	L_410
L_454:
	tstb	_hasCurrentCell
	beq	L_455
	jmp	L_441
L_455:
L_411:
	tstb	030(sp)
	bne	L_456
	jmp	L_405
L_456:
	tstb	026(sp)
	beq	L_457
	jmp	L_405
L_457:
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
	jmp	L_405
L_412:
	tstb	_hasCurrentCell
	bne	L_458
	jmp	L_405
L_458:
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
	jmp	L_405
L_440:
	clr	r3
	bisb	_currentCell+01,r3
	cmp	r1,r3
	beq	L_459
	jmp	L_414
L_459:
	mov	r0,(sp)
	mov	r1,02(sp)
	jsr	pc,_hideMouse
	mov	(sp),r0
	mov	02(sp),r1
	tstb	026(sp)
	beq	L_419
	tstb	030(sp)
	bne	L_460
	jmp	L_421
L_460:
	jmp	L_420
L_416:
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
	beq	L_461
	jmp	L_421
L_461:
	movb	(r3),r2
	clc
	rorb	r2
	bit	r2,$01
	beq	L_462
	jmp	L_421
L_462:
L_425:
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
	jmp	L_421
L_441:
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
	jmp	L_411
L_419:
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
	beq	L_463
	jmp	L_421
L_463:
	movb	(r3),r2
	clc
	rorb	r2
	bit	r2,$01
	beq	L_464
	jmp	L_421
L_464:
	tstb	030(sp)
	bne	L_425
	tstb	_hasCurrentCell
	bne	L_465
	jmp	L_421
L_465:
	clrb	_hasCurrentCell
	tstb	_firstClick
	bne	L_442
L_426:
	mov	r1,-(sp)
	mov	r0,-(sp)
	jsr	pc,_openCell
	add	$04,sp
	tstb	_gameOver
	beq	L_466
	jmp	L_421
L_466:
	jsr	pc,_checkWinCondition
	jmp	L_421
L_427:
	mov	$-01,r0
	jmp	L_423
L_442:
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
	br	L_426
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
	bne	L_505
L_468:
	add	$014,sp
	mov	(sp)+,r3
	mov	(sp)+,r2
	rts	pc
L_505:
	jsr	pc,_initKeyb
	tstb	r0
	beq	L_468
	jsr	pc,_initGraph
	tstb	r0
	beq	L_468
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
	bne	L_472
	br	L_479
L_475:
	mov	_currentState,r0
	cmp	r0,$01
	beq	L_506
L_480:
	mov	_currentState,r0
	cmp	r0,$02
	beq	L_479
L_472:
	mov	_currentState,r0
	tst	r0
	bne	L_475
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
L_477:
	mov	_currentState,r0
	tst	r0
	bne	L_480
	movb	_hasPendingClick,r0
	tstb	r0
	beq	L_477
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
	br	L_477
L_479:
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	jsr	pc,_printTop
	mov	_emptystr,-(sp)
	mov	$01,-(sp)
	jsr	pc,@014(sp)
	jsr	pc,@022(sp)
	jsr	pc,_finishGraph
	jsr	pc,_finishMouse
	jsr	pc,_finishKeyb
	mov	_cell_sprite_addr,r0
	add	$010,sp
	tst	r0
	bne	L_507
L_474:
	mov	_opened_cell_sprite_addr,r0
	bne	L_508
	jsr	pc,(r2)
	jmp	L_468
L_506:
	jsr	pc,@012(sp)
	jsr	pc,_clearScreen
	clrb	_initBySmile
	jsr	pc,_drawInitialBoard
	clrb	_hasPendingClick
	jsr	pc,_showMouse
L_486:
	mov	_currentState,r0
	cmp	r0,$01
	bne	L_480
	mov	_frameCounter,r0
	cmp	r0,$061
	blos	L_483
	mov	_frameCounter,r0
	add	$-062,r0
	mov	r0,_frameCounter
	tstb	_gameOver
	bne	L_483
	mov	_seconds,r0
	inc	r0
	mov	r0,r1
	cmp	r0,$01747
	ble	L_485
	mov	$01747,r1
	mov	r1,r0
L_485:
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
L_483:
	movb	_hasPendingClick,r0
	tstb	r0
	beq	L_486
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
	br	L_486
L_508:
	mov	r0,-(sp)
	jsr	pc,_freememPPU
	add	$02,sp
	jsr	pc,(r2)
	jmp	L_468
L_507:
	mov	r0,-(sp)
	jsr	pc,_freememPPU
	add	$02,sp
	br	L_474
	.section	.rodata.CSWTCH.211,"a"
	.even
_CSWTCH.211:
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
	.word	05
	.word	05
	.word	0
	.word	0
	.word	04
	.word	04
	.word	0
	.word	0
	.word	03
	.word	03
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
	.word	0
	.word	0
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
	.globl	_segmentMap
	.section	.rodata.segmentMap,"a"
_segmentMap:
	.byte 077,06,0133,0117,0146,0155,0175,07,0177,0157
	.section	.data.g_seed,"aw"
	.even
_g_seed:
	.word	-066452
	.word	-071536

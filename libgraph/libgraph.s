.text
.globl _initGraph, _finishGraph, _clearScreen, _putPixel, _getPixel, _printTop, _printBottom, _invertScreen, _line, _fillRect
.globl _putChar, _putText, _circle, _fillCircle
.globl _getFrameCount, _setOnFrame, _setPalette, _pauseGraph, _copySprite, _drawSprite, _setScreenShift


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

Pxl:      //(порядок не менять)
PxlAddr: .word 0
PxlMask: .word 0
PxClr:   .word 0
PxShift: .word 0
char:    .word 0    //адрес char для putCharPPU
PixelX:  .word -1
PixelY:  .word -1
Radius:  .word 0
boldvalue: .word 0

received_color: .word   -1
offsetV:    .word   0   //адрес верхней видеостроки пользовательского экрана
ShakeShift: .word   0   //вертикальный сдвиг экрана пользователя в строках (для SetScreenShiftPPU)

SavePS:      .word 0
FrameCount:  .word 0
FrameIntOld: .word 0
FramePSWOld: .word 0
paused:      .word 0

rp0CPU:  .word 0
rp2CPU:  .word 0

CharAddresses:  .fill 80, 2, 0  // Буфер для адресов символов для PutTextPPU

running_proc:   .word 0   //слово флагов для запуска подпрограмм в ПП
/*
01  - PutPixelPPU
02  - GetPixelPPU
04  - ClearSreenPPU
010 - PrintTopBottomPPU
020 - InvertScreenPPU
040 - LinePPU
0100 - FillRectPPU
0200 - PutCharPPU
0400 - CirclePPU
01000 - SetTextColorPPU
02000 - PutTextPPU
04000 - FillCirclePPU
010000 - SetPalettePPU
020000 - DrawSpritePPU
040000 - SetScreenShiftPPU
.
.
.
0100000 - завершение главного цикла ПП
*/
.even
OnFrameEvent:  .word   0

finished:                 .word 0

//параметры для вывода строки в служебные экраны (порядок не менять)
top_or_bottom:            .word 0  //0 - top, 1 - bottom
position_service_string:  .word 0  // позиция вывода
addr_buffer_string:       .word 0  // адрес строки

addr_from:   .word 0
addr_to:     .word 0
addr_spr:    .word 0

.macro  mput  adrmp
    jsr r2, pp_mput
    .word   \adrmp
.endm


//Подпрограмма перемещения в К2 адреса МП
//=============================================================================
pp_mput: 
    jsr pc, 5f      //Подождем готовности К2
1:
    jsr pc, 4f      //Вытолкнем в К2 первые 2 байта адреса
    cmp     r2, $2f //Байты завершения переданы ?
    beq     3f      //..да - перейдем к проверке ответа
    clrb    @-(r2)  //Очистим байт ответа
    jsr     r2, 1b  //Передадим 2 байта завершения 0377
    .word   -1      //Байты завершения
2:
    tstb    @(r2)+  //Проверим ответ
3:
    rts     r2          //Выйдем в основную программу (или на 2b)
4:
    mov     pc, -(sp)   //Обеспечим повторный вход
    movb    (r2)+, @$rdk2   //Передача байта в К2
5:
    tstb    @$rsk2  //Ожидание готовности К2
    bpl     5b
    rts pc 
//=============================================================================


.macro PatchAddressesLabels AddrLabel, LabelPPU
    mov   \AddrLabel, r0
    clc
    ror   r0
    mov   r0, \LabelPPU
.endm

_initGraph:
    jsr   pc, InitLineTable

    PatchAddressesLabels $PxlAddr,       PixelAddrLabel
    PatchAddressesLabels $PxShift,       PixelShiftLabel
    PatchAddressesLabels $PxClr,         PixelColorLabel 
    PatchAddressesLabels $received_color PixelRecColorLabel
    PatchAddressesLabels $offsetV,       OffsetVLabel
    PatchAddressesLabels $running_proc,  RunProcLabel
    PatchAddressesLabels $LineColor,     LineColorLabel
    PatchAddressesLabels $char,          CharLabel
    PatchAddressesLabels $PixelX,        PixelXLabel
    PatchAddressesLabels $CharAddresses, CharAddressesLabel
    PatchAddressesLabels $boldvalue,     boldvalueLabel
    PatchAddressesLabels $ShakeShift,    ShakeShiftLabel
    PatchAddressesLabels $addr_spr,      addr_sprLabel

    mput  mp
    bne 1f

    movb  $020, command
    mov $pp.beg, addrCP
    mput    mp
    bne 1f

    movb  $030, command
    mput  mp
    
    /;перехват кадрового
    mfps    SavePS
    mtps    $0340
    mov     @$0100, FrameIntOld
    mov     @$0102, FramePSWOld
    mov     $FrameInt, @$0100
    mov     $0200, @$0102
    mtps    SavePS

    mov  $1, r0
    rts  pc

1:
    mov  $0, r0
    rts  pc


InitLineTable:
    clr     r0
    clr     r1
1:  mov     r0, LineTable(r1)
    add     $80, r0                 /; +80 байт на строку
    add     $2, r1
    cmp     r1, $(286 * 2)
    blt     1b
    rts     pc



_finishGraph:
    //восстановление кадрового
    mfps    SavePS
    mtps    $0340
    mov     FrameIntOld, @$0100
    mov     FramePSWOld, @$0102
    clr     OnFrameEvent
    mtps    SavePS

    bis $0100000, running_proc  //флаг завершения главного цикла для ПП

    // запуск подпрограммы в ПП FinishGraphPPU
    mov   addrPP, -(sp)
    mov   @sp, r0
    add   $(FinishGraphPPU - pp.beg), r0
    movb  $030, command
    mov   r0, addrPP
    mput  mp
    mov   (sp)+, addrPP
    //дождаться завершения
1:
    tst   finished
    beq   1b

    //освободить память
    movb  $2, command
    mput  mp
    rts   pc

//вертикальный сдвиг экрана пользователя (аргумент - число строк)
//запуск SetScreenShiftPPU в ПП, ожидание выполнения
_setScreenShift:
    mov  2(sp), r0         //параметр - сдвиг в строках
    mov  r0, ShakeShift
    bis  $040000, running_proc
1:
    bit  $040000, running_proc
    bne  1b

    rts  pc

_pauseGraph:
    mov   2(sp), r0         //параметр - true - pause, false - start
    cmp   paused, r0
    beq   3f                //состояние не поменялось
    tst   r0
    beq   2f

    bis   $0100000, running_proc  //флаг завершения главного цикла для ПП
4:    
    bit $0100000, running_proc
    bne 4b

    br    3f    
2:
    //запустить главный цикл
    mov   addrPP, -(sp)
    mov   @sp, r1
    add   $(MainPPU - pp.beg), r1
    movb  $030, command
    mov   r1, addrPP
    mput  mp
    mov   (sp)+, addrPP

3:
    mov   r0, paused         //;новое состояние
    rts   pc


_copySprite:
    mov   2(sp), addr_from
    mov   4(sp), addr_to
    //;запустить copySpritePPU
    mov   addrPP, -(sp)
    mov   @sp, r1
    add   $(copySpritePPU - pp.beg), r1
    movb  $030, command
    mov   r1, addrPP
    mput  mp
    mov   (sp)+, addrPP

    rts   pc


_clearScreen:
    bis $04, running_proc
1:
    bit $04, running_proc
    bne 1b

    rts  pc

_invertScreen:
    bis $020, running_proc
11:
    bit $020, running_proc
    bne 11b

    rts  pc

/Вычисление адрес вы ВОЗУ для ПП по координатам в PixelX, PixelY, результат в PxlAddr
CalcAddress:
    //сохранение координат (может прочитать ПП)
    mov  r0, PixelX
    mov  r1, PixelY

    asl     r1                      // r1 = Y * 2 (индекс слова в таблице)
    mov     LineTable(r1), r1       // r1 = r1 * 80

    //деление координаты x на 8
    asr r0
    asr r0
    asr r0

    add r1, r0
    add offsetV, r0
    mov  r0,  PxlAddr

    //вычисление маски пикселя (будет использовано в ПП)
    mov PixelX, r0
    bic $0b1111111111111000, r0 // В r0 номер точки в октете
    // Подготовка маски для вывода пикселя
    movb  MaskTable(r0), PxlMask

    rts  pc


_putPixel:    
    mov     6(sp), PxClr
    mov     2(sp), r0
    mov     4(sp), r1   
    jsr  pc, CalcAddress

    bis $1, running_proc

1:
    bit $1, running_proc
    bne 1b

    rts  pc



_getPixel:
/; пока выполняется putPixel ждём
1:
    bit $1, running_proc
    bne 1b

    mov     6(sp), PxClr
    mov     2(sp), r0
    mov     4(sp), r1 
    jsr  pc, CalcAddress

    mov PixelX, r0
    bic $0b1111111111111000, r0 /; В r0 номер точки в октете
    /; r0 = номер точки (0..7) - подготовка сдвига для GetPixel
    asl r0
    asl r0               /; r0 = n * 4
    neg r0               /;сдвиг вправо
    mov r0, PxShift

    bis $2, running_proc
2:
    tst received_color
    bmi 2b
    mov received_color, r0
    mov $-1, received_color
    
    rts  pc


LineColor:.word 0
PixelX0:  .word 0
PixelY0:  .word 0
PixelX1:  .word 0
PixelY1:  .word 0

_line:
/;если подпрограмма еще выполняется - ждём
1:
    bit $040, running_proc
    bne 1b

    mov     10(sp), LineColor

    mov     2(sp), r0
    mov     4(sp), r1
    mov     6(sp), PixelX1
    mov     8(sp), PixelY1

    cmp  r0, PixelX1
    blt  2f          /;X1 > X0 - не меняем координаты
    /;X
    mov  r0, -(sp)
    mov  PixelX1, -(sp)
    mov  (sp)+, r0
    mov  (sp)+, PixelX1
    /;Y
    mov  r1, -(sp)
    mov  PixelY1, -(sp)
    mov  (sp)+, r1
    mov  (sp)+, PixelY1

2:
    mov  r0, PixelX0
    mov  r1, PixelY0

    jsr  pc, CalcAddress    

    bis $040, running_proc

    rts  pc

_fillRect:
    mov     10(sp), LineColor /;используются те же переменные, что и для Line

    mov     2(sp), PixelX0
    mov     4(sp), PixelY0
    mov     6(sp), PixelX1
    mov     8(sp), PixelY1

    mov  PixelX0, r0
    mov  PixelY0, r1

    jsr  pc, CalcAddress    

    bis $0100, running_proc
1:
    bit $0100, running_proc
    bne 1b

    rts  pc



.macro setTextColor
    bis $01000, running_proc
11:
    bit $01000, running_proc
    bne 11b
.endm

.macro putCharInPPU
    bis $0200, running_proc
1000:
    bit $0200, running_proc
    bne 1000b
.endm

_putChar:
    mov     10(sp), boldvalue
    mov     8(sp),  PxClr
    mov     6(sp),  r1 
    mov     4(sp),  r0

    setTextColor /;макрос

    jsr  pc, CalcAddress    

    mov PixelX, r0
    bic $0b1111111111111000, r0  /; В r0 номер точки в октете
    mov r0, PxShift              /;номер точки в октете для PutCharPPU

    clr   r1
    bisb  2(sp), r1        /; в r1 char в младшем байте
    mul   $11, r1
    add   FntTable, r1     /; r1 = адрес символа в ПЗУ
    mov   r1, char

    putCharInPPU

    rts  pc


.macro mul11
    mov     r1, r2
    asl     r1
    asl     r1
    add     r2, r1
    asl     r1
    add     r2, r1
.endm

_putText:
    mov     8(sp), PxClr
    mov     6(sp), r1 
    mov     4(sp), r0

    setTextColor //макрос

    jsr  pc, CalcAddress    

    mov PixelX, r0
    bic $0b1111111111111000, r0  // В r0 номер точки в октете
    mov r0, PxShift              //номер точки в октете для PutTextPPU
    
    mov   2(sp), r0              //r0 - адрес первого символа строки

    mov  r2, -(sp)
    mov  r3, -(sp)
    mov  r4, -(sp)

    //переменные в регистрах для скорости
    mov   FntTable, r3
    mov   $CharAddresses, r4
1:
    clr  r1
    bisb (r0)+, r1
    beq  3f

    mul11
    add   r3, r1     // r1 = адрес символа в ПЗУ
    mov r1, (r4)+

    br   1b
3:
    clr (r4)        //последний адрес - 0 - признак конца

// запуск PutTextPPU
    bis $02000, running_proc
1000:
    bit $02000, running_proc
    bne 1000b

    mov (sp)+, r4
    mov (sp)+, r3
    mov (sp)+, r2
    rts  pc


_circle:
    mov     8(sp), PxClr
    mov     6(sp), Radius 
    mov     4(sp), PixelY
    mov     2(sp), PixelX

    bis $0400, running_proc
1:
    bit $0400, running_proc
    bne 1b

    rts  pc


_fillCircle:
    mov     8(sp), PxClr
    mov     6(sp), Radius 
    mov     4(sp), PixelY
    mov     2(sp), PixelX

    bis $04000, running_proc
1:
    bit $04000, running_proc
    bne 1b

    rts  pc


_printTop:
    mov   $0, top_or_bottom
    br    1f
_printBottom:
    mov   $1, top_or_bottom
1:
    mov   2(sp), position_service_string
    mov   4(sp), addr_buffer_string

    bis   $010, running_proc
2:
    bit $010, running_proc
    bne 2b

    rts  pc


_getFrameCount:
    mov  FrameCount, r0
    rts  pc

/;Аргумент - адрес функции
_setOnFrame:
    mov  2(sp), OnFrameEvent
    rts  pc


/=============================================================================
FrameInt:
    mfps    -(sp)
    mov     r0, -(sp)
    inc     FrameCount

    tst  OnFrameEvent
    beq  1f
    jsr  pc, @OnFrameEvent
1:
    mov     (sp)+, r0
    mtps    (sp)+    
    jmp @FrameIntOld
/=============================================================================


_setPalette:
    mov   2(sp), rp0CPU
    mov   4(sp), rp2CPU

    bis   $010000, running_proc
1:
    bit   $010000, running_proc
    bne   1b
    mov   rp0CPU, r0
    mov   rp2CPU, r1

    rts   pc

_drawSprite:
    mov   2(sp), r0
    mov   4(sp), r1   
    jsr   pc, CalcAddress

    mov   6(sp), addr_spr

    bis   $020000, running_proc
1:
    bit   $020000, running_proc
    bne   1b

    rts   pc


/=============================================================================================
pp.beg:
    /; сперва таблица адресов
    mov  pc, r1
    add  $TAddr - ., r1
    mov  pc, r0
LT:
    tst  (r1)        /;Есть ли еще адреса?
    beq  begin       /;0 - уже нет
    add  r0, (r1)+   /;Скорректировать адрес
    br   LT          /;до конца таблицы

begin:
    mov  TLineTable, table_80mul1
    mov  TLineTable, table_80mul2
    mov  TLeftMaskTable, table_leftmask1
    mov  TLeftMaskTable, table_leftmask2
    mov  TLeftMaskTable, table_leftmask3
    mov  TLeftMaskTable, table_leftmask4
    mov  TRightMaskTable, table_rightmask1
    mov  TRightMaskTable, table_rightmask2
    mov  TRightMaskTable, table_rightmask3
    mov  TRightMaskTable, table_rightmask4

RunProcLabel = . + 2
    mov  $0, RunProcPPU
PixelAddrLabel = . + 2
    mov  $0, PixelAddr
PixelColorLabel = . + 2
    mov  $0, PixelColor
LineColorLabel = . + 2
    mov  $0, LineColorPPU
PixelXLabel = . + 2
    mov  $0, PixelXPPU
PixelShiftLabel = . + 2
    mov  $0, PixelShift
ShakeShiftLabel = . + 2
    mov  $0, ShakeShiftPPU
addr_sprLabel  = . + 2
    mov  $0, addr_sprPPU

    mov  @$02476, r0
    mov  @r0, offsetVPPU

    mov  @$02462, modeScreen
    mov  $7, @$02462            //640 x 288 яркость

    mov $0177010, r4
    mov $0177014, r5

    // рулон в CPU
OffsetVLabel = . + 2
    mov $0, @r4
    mov offsetVPPU, @r5
    
    mov $81, @$023156        //скрыть текстовый курсор

//сохранить регистры управления цветом
    mov @$02470, rp0
    mov @$02472, rp2

    jsr  pc, MainPPU
    rts  pc


    //копирования спрайта из видеопамяти
copySpritePPU:
    mov  $0177010, r4
    mov  $0177014, r5

    mov  $addr_to, r0
    clc
    ror  r0
    mov  r0, @r4
    mov  @r5, r1          //r1 - адрес памяти для спрайта
    dec  @r4              
    mov  @r5, @r4         //указатель на адрес в ВОЗУ
    
    mov  $0177012, r3     // r3 = План 0

    mov  $16, r2
1:
    mov  @r5, (r1)+ 
    mov  @r3, (r1)+

    inc  @r4

    mov  @r5, (r1)+
    mov  @r3, (r1)+

    add  $79, @r4
    sob  r2, 1b

    rts  pc


    //Основной цикл
MainPPU:
    mov $0177010, r4
    mov $0177014, r5

    mov RunProcPPU, @r4
    mov @r5, -(sp)       //вершина стека - битовая карта процессов

    bmi 100f              //BitsProcPPU
     
    asr (sp)              //Проверка на PutPixel
    bcc 2f
    jmp PutPixelPPU
end_putpixel:
    mov RunProcPPU, @r4
    bic $01, @r5          //PutPixel выполнена
2:
    asr (sp)              //Проверка на GetPixel
    bcc 3f
    jmp GetPixelPPU
end_getpixel:
    mov RunProcPPU, @r4
    bic $02, @r5          //GetPixel выполнена

3: 
    asr (sp)             //Проверка на ClearScreen
    bcc 4f
    jsr pc, ClearScreenPPU

    mov RunProcPPU, @r4
    bic $04, @r5           //ClearScreen выполнена
                         
4:
    asr (sp)              //Проверка на PrintTopBottom
    bcc 5f
    jsr pc, PrintTopBottomPPU

    mov RunProcPPU, @r4
    bic $010, @r5
                         //PrintTopBottom выполнена
5:
    asr (sp)             //Проверка на InvertScreen
    bcc 6f
    jsr pc, InvertScreenPPU

    mov RunProcPPU, @r4
    bic $020, @r5         //InvertScreen выполнена

6:
    asr (sp)             //Проверка на LinePPU
    bcc 7f
    jmp LinePPU
end_line:
    mov RunProcPPU, @r4
    bic $040, @r5         //LinePPU выполнена

7:
    asr (sp)              //Проверка на FillRectPPU
    bcc 8f
    jmp FillRectPPU
end_fillrect:
    mov RunProcPPU, @r4
    bic $0100, @r5         //FillRectPPU выполнена

8:
    asr (sp)               //Проверка на PutCharPPU
    bcc 9f
    jmp PutCharPPU
end_putchar:
    mov RunProcPPU, @r4
    bic $0200, @r5         //PutCharPPU выполнена
9:
    asr (sp)               //Проверка на CirclePPU
    bcc 10f
    jmp CirclePPU
end_circle:
    mov RunProcPPU, @r4
    bic $0400, @r5         //CirclePPU выполнена
10:
    asr (sp)               //Проверка на SetTextColorPPU
    bcc 11f
    jmp SetTextColorPPU
end_settextcolor:
    mov RunProcPPU, @r4
    bic $01000, @r5         //SetTextColorPPU выполнена 
11:
    asr (sp)               //Проверка на PutTextPPU
    bcc 12f
    jmp PutTextPPU
end_puttext:
    mov RunProcPPU, @r4
    bic $02000, @r5         //PutTextPPU выполнена 
12:
    asr (sp)               //Проверка на FillCirclePPU
    bcc 13f
    jmp FillCirclePPU
end_fillcircle:
    mov RunProcPPU, @r4
    bic $04000, @r5         //FillCirclePPU выполнена 
13:
    asr (sp)               //Проверка на SetPalettePPU
    bcc 14f
    jsr pc, SetPalettePPU
    mov RunProcPPU, @r4
    bic $010000, @r5         //SetPalettePPU выполнена 
14:
    asr (sp)               //Проверка на DrawSpritePPU
    bcc 15f
    jsr pc, DrawSpritePPU
    mov RunProcPPU, @r4
    bic $020000, @r5        //DrawSpritePPU выполнена 

15:
    asr (sp)               //Проверка на SetScreenShiftPPU
    bcc 16f
    jsr pc, SetScreenShiftPPU
    mov RunProcPPU, @r4
    bic $040000, @r5        //SetScreenShiftPPU выполнена 

16:
    tst (sp)+ 
    jmp MainPPU
100:    
    tst (sp)+ 

    mov RunProcPPU, @r4
    bic $0100000, @r5         //MainPPU выполнена 
    rts  pc

//=========================SetScreenShiftPPU========================================
/;Вертикальный сдвиг экрана пользователя: изменение начального адреса списка
/;видеострок. В слово "начальный адрес" разделителя ($02476) записывается
/;новый адрес: $02500 + сдвиг_строк*4 (одна запись списка = 4 байта = одна строка).
/;Сдвиг не может быть отрицательным: $02500-4 = разделитель, $02500-8 = регистр
/;цвета, цепочка пойдёт по мусору -> зависание. При сдвиге вверх последние N строк
/;экрана берутся за пределами списка ($02500+286*4 = $04670 и далее - до отрисовки
/;там чёрное, для игры это приемлемо).
SetScreenShiftPPU:
    mov  ShakeShiftPPU, @r4   /;окно на переменную ShakeShift
    mov  @r5, r1              /;r1 = сдвиг в строках
    bge  1f                   /;0 и больше - оставляем
    clr  r1                   /;отрицательный - прижать к 0 (вниз сдвиг запрещён:
                              /;$02500-4 = разделитель, $02500-8 = регистр цвета,
                              /;цепочка пойдёт по мусору -> зависание)
1:
    mov  $02500, r0           /;r0 = начало списка строк экрана пользователя
    add  r1, r1               /;строки -> байты
    add  r1, r1               /;(одна запись списка = 4 байта = одна строка)
    add  r0, r1               /;r1 = новый начальный адрес списка
    mov  r1, @$02476
    /;mov  $02476, r2           /;r2 = адрес слова "начальный адрес" разделителя
    /;mov  r1, (r2)             /;установить новый начальный адрес цепочки
    rts  pc




ClearScreenPPU:
    mov  $0177020, r1
    clr  (r1)+     /;очистка @$0177020
    clr  (r1)+     /;очистка @$0177022, r1 = $0177024

    mov  $0100000, @r4
    mov  $(80 * 286), r2
1:
    clr  @r1
    inc  @r4
    sob  r2, 1b

    rts  pc

InvertScreenPPU:
    mov  $0177012, r1       /; 0 план
    mov  $0100000, @r4
    mov  $(80 * 286), r3
1:
    com  @r1
    com  @r5         /;r5 = $0177014 (1, 2 планы)
    inc  @r4
    sob  r3, 1b

    rts  pc

/;===========================FillScreenPPU================================
/; r0 - color
FillScreenPPU:
    mov  $0100000, @r4
    mov  $(80 * 286), r3
    mov  r0, @$0177016
1:  
    movb $0377, @$0177024
    inc  @r4
    sob  r3, 1b

    rts  pc


PutPixelPPU:
    mov PixelAddr, @r4
    mov @r5, r0          //В r0 готовый адрес из ЦП

    inc @r4
    mov @r5, r1          //в r1 маска пикселя

    inc @r4    /; color
    mov @r5, @$0177016  

    // Запись пикселя (r0 - адрес, r1 - маска пикселя в октете)
    mov r0, @r4
    movb r1, @$0177024

    jmp end_putpixel


GetPixelPPU:
    mov PixelAddr, @r4
    mov @r5, r0          /;В r0 готовый адрес из ЦП

    mov PixelShift, @r4
    mov @r5, r2          /;в r2 число сдвигов вправо для @$0177024

    mov r0, @r4
    tst @$0177024    /; чтение регистров цвета фона
    
    mov @$0177020, r1    /; младшее слово
    mov @$0177022, r0    /; старшее слово
    ashc r2, r0         /; сдвиг 32 бит регистров r0:r1

    bic $0b1111111111111000, r1

    /; цвет в CPU
PixelRecColorLabel = . + 2
    mov $0, @r4
    mov r1, @r5

    jmp end_getpixel



PrintTopBottomPPU:
    mov  pc, r1
    add  $str_buff - ., r1
    mov  r1, addr_for_emt    
    
    inc  r1
    mov  r1, r3

    mov  $0104052, code_emt  /emt 052 по-умолчанию

    mov  $top_or_bottom, r0
    clc
    ror  r0                 
    mov  r0, @r4
    mov  @r5, r0  /В r0 параметр в ЦП - 0 - top, 1 - bottom
    tstb r0
    beq  111f                /top - ничего не делаем
    mov  $0104056, code_emt   /emt 056
 
111:
    inc   (r4)          /$position_service_string            
    movb  @r5, @addr_for_emt      /Параметр в ЦП - позиция вывода
 
    inc  (r4)          /$addr_buffer_string
    mov  @r5, r0      /В r0 адрес адреса строки в ЦП
    clc
    ror  r0                 /В r0 адрес строки в ЦП
    mov  r0, @r4 

1:
    mov  @r5, r2  
    bcs  2f

    movb r2, (r1)+ 
    beq  3f
2:
    swab r2
    movb r2, (r1)+ 
    beq  3f
   
    inc  (r4)
    
    br   1b
3:
    clrb @r1

code_emt:
    emt  052
addr_for_emt:  .word 0    

    rts  pc


FinishGraphPPU:
    mov    modeScreen, @$02462

    mov    rp0, @$02470
    mov    rp2, @$02472
 
    mov $finished, r0
    clc
    ror r0

    mov r0, @$0177010
    mov $1, @$0177014

    rts  pc



/;=========================LinePPU==============================================================
LinePPU:
    /;цвет
    mov LineColorPPU, @r4
    mov @r5, @$0177016        

    mov     $0177024, r2

    inc     (r4)
    mov     @r5, r0 /;x0
    inc     (r4)
    mov     @r5, y0
    inc     (r4)
    mov     @r5, x1
    inc     (r4)
    mov     @r5, y1

    /; адрес и маска для первого пикселя
    mov     PixelAddr, @r4
    mov     @r5, r3          /;r3 - адрес текущего пикселя
    inc     (r4)
    mov     @r5, r1          /;r1 - маска пикселя в октете

    /; сохраним регистр r5, во всех остальных попрограммах это РД
    mov     r5, -(sp)

    /;Абсолютный адрес таблицы масок на вершине стека
    mov     TMaskTable, -(sp)

    /; команды add $80, r3
    mov $062703, stepay1
    mov $000120, stepay1 + 2
    mov $062703, stepay2
    mov $000120, stepay2 + 2

    /; По X всегда идем вправо
    /; Вычисление dx = |LastX - FirstX| и sx (направление по X)
    sub     r0, x1           /; r2 = LastX - FirstX

    /; Вычисление dy = |LastY - FirstY| и sy (направление по Y)
    sub     y0, y1           /; r3 = LastY - FirstY    
    bge     1f
    neg     y1               /; r3 = dy = |dy|
    /; команды sub $80, r3
    mov $0162703, stepay1
    mov $000120, stepay1 + 2
    mov $0162703, stepay2
    mov $000120, stepay2 + 2

1:                          /; r3 = dy

    /; Сравнение dx и dy для определения ведущей оси
    cmp     x1, y1
    blt     DrawYMajor       /; Если dy > dx, идем по оси Y

/; --- Отрисовка с ведущей осью X (dx >= dy) ---
DrawXMajor:
    mov     y1, r12
    asl     r12
    mov     r12, r11
    sub     x1, r11          /; r11 = err = 2*dy - dx
    mov     y1, r14
    sub     x1, r14          /; r14 = dy - dx
    asl     r14

    mov     x1, r5          /; r5 = счётчик точек = dx
    inc     r5

10:
    /; Запись пикселя
    mov  r3, @r4
    movb r1, @r2

    /; --- Исправленный порядок: сначала проверка ошибки ---
    tst     r11
    blt     11f              /; если err < 0, Y не меняем
    /; err >= 0 – увеличиваем адрес по Y (сама координата не нужна) и корректируем err
stepay1:
    add     $80, r3

    add     r14, r11         /; err += 2*(dy - dx)
    br      12f
11:
    add     r12, r11         /; err += 2*dy   (Y не меняется)
12:
    /; Теперь увеличиваем X (ведущая координата)
    inc     r0
    mov     r0, -(sp)
    bic     $0177770, (sp)  /; В (sp) номер точки в октете
    bne     333f           /; добавлять адрес не нужно    
    inc     r3
333:
    /;вычисление маски пикселя
    add     2(sp), (sp)    /;в 2(sp) - адрес таблицы масок, в (sp) - номер точки в октете
    movb    @(sp), r1
    tst     (sp)+    

    sob     r5, 10b  /; если счётчик > 0 – продолжаем
    br      LineExit

/; --- Отрисовка с ведущей осью Y (dy > dx) ---
DrawYMajor:
    mov     x1, r12
    asl     r12
    mov     r12, r11
    sub     y1, r11          /; r11 = err = 2*dx - dy
    mov     x1, r14
    sub     y1, r14          /; r14 = dx - dy
    asl     r14

    mov     y1, r5          /; r5 = счётчик точек = dy
    inc     r5
20:
    /; Запись пикселя
    mov  r3, @r4
    movb r1, @r2

    /; --- Исправленный порядок: сначала проверка ошибки ---
    tst     r11
    blt     21f              /; если err < 0, X не меняем
    /; err >= 0 – увеличиваем X и корректируем err
    inc     r0
    mov     r0, -(sp)
    bic     $0177770, (sp)  /; В (sp) номер точки в октете
    bne     44f           /; добавлять адрес не нужно
    inc     r3
44:  
    /;вычисление маски пикселя
    add     2(sp), (sp)    /;в 2(sp) - адрес таблицы масок, в (sp) - номер точки в октете
    movb    @(sp), r1
    tst     (sp)+    

    add     r14, r11         /; err += 2*(dx - dy)
    br      22f
21:
    add     r12, r11         /; err += 2*dx   (X не меняется)
22:
    /; Теперь увеличиваем адрес по Y (ведущая координата), сама координата не нужна
stepay2:
    add     $80, r3
    sob     r5, 20b /; если счётчик > 0 – продолжаем

LineExit:
    tst     (sp)+
    mov     (sp)+, r5
    jmp     end_line


/;=========================FillRectPPU==============================================================
FillRectPPU:
    /; Цвет (устанавливается один раз перед циклами)
    mov LineColorPPU, @r4

    mov     @r5, @$0177016

    inc     (r4)
    mov     @r5, x0
    inc     (r4)
    mov     @r5, y0
    inc     (r4)
    mov     @r5, r0               /; r0 = x1
    inc     (r4)
    mov     @r5, r1               /; r1 = y1

    /; Адрес первого пикселя от ЦП
    mov     PixelAddr, @r4
    mov     @r5, r3               /; r3 = адрес текущего пикселя (VRAM)

    mov     r5, -(sp)             /; сохраняем рабочий регистр r5

    /; --- Вычисление dy = y1 - y0 + 1 (высота прямоугольника) ---
    sub     y0, r1
    inc     r1                    /; r1 = dy (высота в пикселях)

    /; --- Вычисление смещений битов и количества байтовых колонок ---
    mov     x0, r2
    bic     $0177770, r2          /; r2 = bit_start (x0 & 7)

    mov     r0, r5
    bic     $0177770, r5          /; r5 = bit_end (x1 & 7)

    asr     x0
    asr     x0
    asr     x0                    /; x0 = byte_start (x0 >> 3)

    asr     r0
    asr     r0
    asr     r0                    /; r0 = byte_end (x1 >> 3)

    sub     x0, r0                /; r0 = CountX (количество шагов по колонкам)
    /; --- Проверка: всё в одной колонке или нет? ---
    bne     MultiColumn

/; ============================================================================
/; ОДНА КОЛОНКА (CountX == 0)
/; ============================================================================
SingleColumn:
table_leftmask1 = . + 2
    movb    0(r2), r2

table_rightmask1 = . + 2
    movb    0(r5), r5

    comb    r5                    /; Инвертируем RightMask: биты > bit_end становятся 1
    bicb    r5, r2

    mov     $80, -(sp)
    mov     $0177024, r5

1:  mov     r3, @r4               /; Засылаем адрес VRAM
    movb    r2, @r5               /; Пишем маску
    add     (sp), r3
    sob     r1, 1b                /; Счетчик высоты в r1

    tst     (sp)+
    br      FillRectExit

/; ============================================================================
/; НЕСКОЛЬКО КОЛОНОК (CountX > 0)
/; ============================================================================
MultiColumn:
    mov     r5, -(sp)             /; сохраняем bit_end на стек
    /; На вершине стека сейчас лежит bit_end
    mov     r3, -(sp)             /; (sp) = адрес верхнего пикселя колонки

    /; --- 1. ПЕРВАЯ КОЛОНКА (Левый край) ---
table_leftmask2 = . + 2
    movb    0(r2), r2               /; r2 = LeftMask
    mov     r1, r5                /; r5 = копируем высоту для внутреннего цикла

    mov     $80, -(sp)

1:  mov     r3, @r4
    movb    r2, @$0177024
    add     (sp), r3
    sob     r5, 1b

    tst     (sp)+

    mov     (sp), r3              /; восстанавливаем верхний адрес колонки
    inc     r3                    /; шаг вправо по X (+1 байт)
    mov     r3, (sp)              /; сохраняем новый верхний адрес
    dec     r0                    /; CountX--
    beq     DrawRightEdge         /; если средних колонок нет — сразу на правый край

    /; --- 2. СРЕДНИЕ КОЛОНКИ (Сплошная маска 0377) ---
DrawMiddle:
    mov     $80, -(sp)
 
    mov     r1, -(sp)
    mov     $0177024, r1
    mov     $0377, r2

2:  mov     (sp), r5                /; r5 = копируем высоту dy
3:  mov     r3, @r4
    movb    r2, @r1      /; сплошная заливка октета
    add     2(sp), r3
    sob     r5, 3b

    mov     4(sp), r3              /; восстанавливаем верх колонки
    inc     r3                    /; шаг вправо (+1 байт)
    mov     r3, 4(sp)              /; сохраняем новый верх
    sob     r0, 2b                /; цикл по колонкам (r0)

    mov     (sp)+, r1

    tst     (sp)+
    /; --- 3. ПОСЛЕДНЯЯ КОЛОНКА (Правый край) ---
DrawRightEdge:
    tst     (sp)+                 /; снимаем сохранённый адрес колонки
    mov     (sp)+, r5             /; r5 = восстанавливаем bit_end

table_rightmask2 = . + 2
    movb    0(r5), r2             /; r2 = RightMask

    mov     $0177024, r5 

4:  mov     r3, @r4
    movb    r2, @r5
    add     $80, r3
    sob     r1, 4b                /; используем r1 (dy) в последнем цикле

FillRectExit:
    mov     (sp)+, r5             /; восстанавливаем изначальный r5
    jmp     end_fillrect



/;=========================SetTextColorPPU==============================================================
SetTextColorPPU:
    mov   PixelColor,  @r4
    mov   @r5, @$0177016
    jmp   end_settextcolor

/;=========================PutCharPPU==============================================================
PutCharPPU:  
    mov   r5, -(sp)

    mov   PixelAddr, @r4
    mov   @r5, r0          /; r0 = базовый байтовый адрес VRAM

boldvalueLabel = . + 2
    mov   $0, @r4
    mov   @r5, bold

CharLabel = . + 2
    mov   $0, @r4
    mov   @r5, r1          /; адрес char'а

    dec   @r4              /;shift
    mov   @r5, r5          /; r5 = величина сдвига (0..7)

    mov   $0177024, -(sp)
    mov   $11, r2
1:   
    clr   r3
    bisb  (r1)+, r3        /; Считываем 1 байт строки шрифта
    ash   r5, r3           /; Сдвигаем 16-битное слово r3 влево на r5 бит

    tst bold
    beq 12f
/; --- Утолщение
    mov   r2, -(sp)
    mov   bold, r2
11:
    mov   r3, -(sp)        /; Сохраняем копию
    clc
    ror   (sp)             /; Сдвигаем копию на стеке на 1 бит вправо
    bis   (sp)+, r3        /; Объединяем (r3 = r3 | (r3 >> 1))
    sob   r2, 11b
    mov   (sp)+, r2

12:
    /; --- Запись первого (левого) байта ---
    mov   r0, @r4          
    movb  r3, @(sp)         /; Накладываем левую часть пикселей

    /; --- Запись второго (правого) байта ---
    swab  r3               /; Меняем байты местами (старший байт -> в младший)
    inc   @r4
    movb  r3, @(sp)         /; Накладываем правую часть пикселей

    /; --- Переход на следующую строку ---
    add   $80, r0          /; Смещение на строку вниз (+80 байт)
    sob   r2, 1b

    tst   (sp)+
    mov   (sp)+, r5
    jmp   end_putchar


/;=========================PutTextPPU==============================================================
PutTextPPU:  
    mov   r5, -(sp)

    mov   PixelAddr, @r4
    mov   @r5, r0          /; r0 = базовый байтовый адрес VRAM

    mov   PixelShift, @r4  /;shift
    mov   @r5, shftmp       /; shftmp = величина сдвига (0..7)

    mov   $0177024, r5

CharAddressesLabel = . + 2
    mov   $0, -(sp)
11: 
    mov   (sp), @r4   
    mov   @$0177014, r1
    beq   100f            /;нулевой адрес - признак конца строки

    mov   r0, -(sp)
    mov   $11, r2
1:   
    clr   r3
    bisb  (r1)+, r3        /; Считываем 1 байт строки шрифта
    ash   shftmp, r3       /; Сдвигаем 16-битное слово r3 влево на shftmp бит

    /; --- Запись первого (левого) байта ---
    mov   r0, @r4
    movb  r3, @r5    /; Накладываем левую часть пикселей

    /; --- Запись второго (правого) байта ---
    swab  r3               /; Меняем байты местами (старший байт -> в младший)
    inc   @r4
    movb  r3, @r5    /; Накладываем правую часть пикселей

    /; --- Переход на следующую строку ---
    add   $80, r0          /; Смещение на строку вниз (+80 байт)
    sob   r2, 1b
    
    mov   (sp)+, r0
    inc   r0               /;адрес в ВОЗУ для следующего символа

    inc   (sp)

    br    11b
100:
    tst   (sp)+
    mov   (sp)+, r5
    jmp   end_puttext


/;=========================CirclePPU==============================================================
CirclePPU:
    mov   r5, -(sp)

    mov   PixelColor , @r4
    mov   @r5, @$0177016

    mov   PixelXPPU, @r4
    mov   @r5, xc
    inc   (r4)             /;y
    mov   @r5, yc
    inc   (r4)             /;radius
    mov   @r5, r1          /; r1 = радиус

    clr     r0                /; r0 = X = 0

    /; --- Вычисление начальной ошибки: D = 3 - 2*R ---
    mov     $3, r2            /; r2 = 3
    mov     r1, r5
    asl     r5                /; r5 = 2*R
    sub     r5, r2            /; r2 = D = 3 - 2*R

CircleLoop:
    cmp     r0, r1            /; Пока X <= Y
    bgt     CircleExit        /; Если X > Y — закончили

    /; --- Отрисовка 8 симметричных точек ---
    jmp    Plot8Points
end_plot8point:

    /; --- Обновление ошибки D ---
    tst     r2                /; Проверяем знак D
    bge     1f

    /; --- Ветка D < 0: D += 4*X + 6 ---
    mov     r0, r5            /; r5 = X
    asl     r5
    asl     r5                /; r5 = 4*X
    add     r5, r2
    add     $6, r2            /; D += 4*X + 6
    br      2f

1:  /; --- Ветка D >= 0: D += 4*(X - Y) + 10, Y-- ---
    mov     r0, r5            /; r5 = X
    sub     r1, r5            /; r5 = X - Y
    asl     r5
    asl     r5                /; r5 = 4*(X - Y)
    add     r5, r2
    add     $10, r2           /; D += 4*(X - Y) + 10

    dec     r1                /; Y--

2:
    inc     r0                /; X++
    br      CircleLoop

CircleExit:
    mov     (sp)+, r5
    jmp     end_circle

/; ============================================================================
/; Plot8Points — Отрисовка 8 точек по симметрии
/; ============================================================================
Plot8Points:
    mov     r0, -(sp)         /; (sp)   = Y (после 2-го push)
    mov     r1, -(sp)         /; 2(sp)  = X

    /; --- Октант 1: (Xc + X, Yc + Y) ---
    mov     xc, r0
    add     2(sp), r0
    mov     yc, r1
    add     (sp), r1
    jsr     pc, PutPixel

    /; --- Октант 2: (Xc - X, Yc + Y) ---
    mov     xc, r0
    sub     2(sp), r0
    mov     yc, r1
    add     (sp), r1
    jsr     pc, PutPixel

    /; --- Октант 3: (Xc + X, Yc - Y) ---
    mov     xc, r0
    add     2(sp), r0
    mov     yc, r1
    sub     (sp), r1
    jsr     pc, PutPixel

    /; --- Октант 4: (Xc - X, Yc - Y) ---
    mov     xc, r0
    sub     2(sp), r0
    mov     yc, r1
    sub     (sp), r1
    jsr     pc, PutPixel

    /; --- Меняем местами X и Y для оставшихся 4 октантов ---

    /; --- Октант 5: (Xc + Y, Yc + X) ---
    mov     xc, r0
    add     (sp), r0
    mov     yc, r1
    add     2(sp), r1
    jsr     pc, PutPixel

    /; --- Октант 6: (Xc - Y, Yc + X) ---
    mov     xc, r0
    sub     (sp), r0
    mov     yc, r1
    add     2(sp), r1
    jsr     pc, PutPixel

    /; --- Октант 7: (Xc + Y, Yc - X) ---
    mov     xc, r0
    add     (sp), r0
    mov     yc, r1
    sub     2(sp), r1
    jsr     pc, PutPixel

    /; --- Октант 8: (Xc - Y, Yc - X) ---
    mov     xc, r0
    sub     (sp), r0
    mov     yc, r1
    sub     2(sp), r1
    jsr     pc, PutPixel

    mov     (sp)+, r1
    mov     (sp)+, r0
    jmp     end_plot8point

/;r0 - x, r1 - y
PutPixel: 
    mov r0, -(sp)   
    asl     r1                      /; r1 = Y * 2 (индекс слова в таблице)
table_80mul1 = . + 2
    mov     0(r1), r1       /; r1 = Y * 80

    /;деление координаты x на 8
    asr r0
    asr r0
    asr r0

    add r1, r0
    add offsetVPPU, r0
    mov  r0,  @r4

    /;вычисление маски пикселя
    mov (sp), r0
    bic $0b1111111111111000, r0 ;/ В r0 номер точки в октете
    /; Подготовка маски для вывода пикселя
    mov     $1, r3
    ash     r0, r3

    movb r3, @$0177024

    tst (sp)+
    rts pc

/;=========================FillCirclePPU==============================================================
FillCirclePPU:
/; ============================================================================
/; FillCircle — Отрисовка закрашенного круга
/; Вход:
/;   xc, yc, radius — координаты центра и радиус
/; Внешняя подпрограмма:
/;   DrawHLine — закраска отрезка (r0 = x_left, r1 = x_right, r2 = y)
/; ============================================================================

FillCircle:
    mov     r4, -(sp)
    mov     r5, -(sp)

    mov   PixelColor , @r4
    mov   @r5, @$0177016

    mov   PixelXPPU, @r4
    mov   @r5, xc
    inc   (r4)             /;y
    mov   @r5, yc
    inc   (r4)             /;radius
    mov   @r5, r1          /; r1 = радиус

    clr     r0                /; r0 = X = 0

    /; D = 3 - 2*R
    mov     $3, r3
    mov     r1, r5
    asl     r5
    sub     r5, r3

FillLoopCircle:
    cmp     r0, r1            /; Пока X <= Y
    bgt     FillCircleExit

    /; --- Рисуем 4 горизонтальные линии ---
    jmp     Draw4Lines
end_Draw4Lines:
    /; --- Пересчет ошибки D ---
    tst     r3
    bge     1f

    /; D < 0
    mov     r0, r5
    asl     r5
    asl     r5
    add     r5, r3
    add     $6, r3
    br      2f

1:  /; D >= 0
    mov     r0, r5
    sub     r1, r5
    asl     r5
    asl     r5
    add     r5, r3
    add     $10, r3
    dec     r1                /; Y--

2:
    inc     r0                /; X++
    br      FillLoopCircle

FillCircleExit:
    mov     (sp)+, r5
    mov     (sp)+, r4
    jmp     end_fillcircle


/; ============================================================================
/; Draw4Lines — Построение 4 сканирующих линий
/; ============================================================================
Draw4Lines:
    mov     r0, -(sp)         /; (sp)  = X
    mov     r1, -(sp)         /; 2(sp) = Y

    /; --- Линия 1: Y = Yc + Y, X в диапазоне [Xc - X .. Xc + X] ---
    mov     xc, r0
    sub     2(sp), r0         /; r0 = Xc - X
    mov     xc, r1
    add     2(sp), r1         /; r1 = Xc + X
    mov     yc, r2
    add     (sp), r2          /; r2 = Yc + Y
    jsr     pc, DrawHLine

    /; --- Линия 2: Y = Yc - Y, X в диапазоне [Xc - X .. Xc + X] ---
    mov     xc, r0
    sub     2(sp), r0         /; r0 = Xc - X
    mov     xc, r1
    add     2(sp), r1         /; r1 = Xc + X
    mov     yc, r2
    sub     (sp), r2          /; r2 = Yc - Y
    jsr     pc, DrawHLine

    cmp 2(sp), (sp)
    beq    11f
    /; --- Линия 3: Y = Yc + X, X в диапазоне [Xc - Y .. Xc + Y] ---
    mov     xc, r0
    sub     (sp), r0          /; r0 = Xc - Y
    mov     xc, r1
    add     (sp), r1          /; r1 = Xc + Y
    mov     yc, r2
    add     2(sp), r2         /; r2 = Yc + X
    jsr     pc, DrawHLine

    cmp 2(sp), (sp)
    beq    11f
    /; --- Линия 4: Y = Yc - X, X в диапазоне [Xc - Y .. Xc + Y] ---
    mov     xc, r0
    sub     (sp), r0          /; r0 = Xc - Y
    mov     xc, r1
    add     (sp), r1          /; r1 = Xc + Y
    mov     yc, r2
    sub     2(sp), r2         /; r2 = Yc - X
    jsr     pc, DrawHLine

11:
    mov     (sp)+, r1
    mov     (sp)+, r0
    jmp     end_Draw4Lines


/; ============================================================================
/; DrawHLine — Закраска горизонтального отрезка (1 bpp)
/; Вход:
/;   r0 = x_left
/;   r1 = x_right
/;   r2 = y
/; Разрушаемые регистры: сохраняются на стек (r3, r4, r5)
/; ============================================================================
DrawHLine:
    mov     r3, -(sp)
    mov     r5, -(sp)

    /; --- 1. Корректировка: гарантируем x_left <= x_right ---
    cmp     r0, r1
    ble     1f
    mov     r0, r3            /; Swap r0, r1
    mov     r1, r0
    mov     r3, r1
1:

    mov r2, r3   /;r3 - Y
    asl     r3                      /; r3 = Y * 2 (индекс слова в таблице)
table_80mul2 = . + 2
    mov     0(r3), r3       /; r3 = Y * 80

    /; --- 3. Вычисление байтовых смещений и битовых индексов ---
    /; X_left -> r4 = байт, r0 = бит
    mov r0, r4
    asr r4
    asr r4
    asr r4

    bic     $0177770, r0      /; r0 = x_left % 8 (индекс бита 0..7)

    /; X_right -> r5 = байт, r1 = бит
    mov r1, r5
    asr r5
    asr r5
    asr r5

    bic     $0177770, r1      /; r1 = x_right % 8 (индекс бита 0..7)

    add r4, r3
    add offsetVPPU, r3
    /; r3 = адрес байта левого края в VRAM
    mov     r3, @$0177010
    sub     r4, r5            /; r5 = длина отрезка в байтах (0 = 1 байт)
    bne     MultiByte

    /; ========================================================================
    /; Случай 1: Весь отрезок помещается в один байт (r5 == 0)
    /; ========================================================================
SingleByte:
table_leftmask3 = . + 2
    movb    0(r0), r0          /; r0 = маска левой границы
table_rightmask3 = . + 2
    movb    0(r1), r1          /; r1 = маска правой границы

    /; Итоговая маска = LeftMask AND RightMask
    /; В PDP-11 AND делается через BIC: A AND B == A BIC (NOT B)
    com     r1
    bic     r1, r0            /; r0 = LeftMask & RightMask

    movb    r0, @$0177024

    br      HLineDone

    /; ========================================================================
    /; Случай 2: Отрезок пересекает несколько байт (r5 > 0)
    /; ========================================================================
MultiByte:
    /; --- Левый край ---
table_leftmask4 = . + 2
    movb    0(r0), r4          /; r4 = маска первого байта
    mov     r3, @$0177010
    movb    r4, @$0177024     /; Закрашиваем и переходим к следующему байту
    inc     r3
    dec     r5                /; Уменьшаем счетчик оставшихся байт
    beq     LastByte          /; Если остался только последний байт

    /; --- Промежуточные целые байты (скоростной цикл) ---    
FillLoop:
    mov     r3, @$0177010
    movb    $0377, @$0177024      /; Заполняем по 8 пикселей за 1 слово команды
    inc     r3
    sob     r5, FillLoop      /; Цикл по r5

    /; --- Правый край ---
LastByte:
table_rightmask4 = . + 2
    movb    0(r1), r4          /; r4 = маска последнего байта
    mov     r3, @$0177010
    movb    r4, @$0177024          /; Закрашиваем правый край

HLineDone:
    mov     (sp)+, r5
    mov     (sp)+, r3
    rts     pc

//===============================SetPalettePPU=======================================
SetPalettePPU:
    mov  $rp0CPU, r0
    clc
    ror     r0                 
    mov     r0, @r4
    mov     @r5, r0   /;В r0 rp0CPU
    inc     @r4
    mov     @r5, r1   /;В r1 rp2CPU

    /;возвращаем текущую палитру в CPU
    mov     @$02472, @r5
    dec     @r4
    mov     @$02470, @r5

    mov     r0, @$02470
    mov     r1, @$02472

    rts     pc

//===============================DrawSpritePPU=======================================
DrawSpritePPU:
    mov PixelAddr, @r4
    mov @r5, r0          //;В r0 готовый адрес из ЦП

    mov  addr_sprPPU, @r4
    mov  @r5, r1          //;r1 - адрес памяти для спрайта

    mov  $0177012, r3
    mov  $16, r2
    mov  r0, @r4
1:
    mov  (r1)+, @r5
    mov  (r1)+, @r3

    inc  @r4       

    mov  (r1)+, @r5
    mov  (r1)+, @r3

    add  $79, @r4
    sob  r2, 1b

    rts  pc

//====================ДАННЫЕ ПП======================================================
offsetVPPU:   .word 0         /;адрес верхней видеостроки пользовательского экрана
modeScreen:       .word 0         /;видережим
rp0:    .word 0     /;сохраненный регистр 02470
rp2:    .word 0     /;сохраненный регистр 02472

r12: .word 0
r11: .word 0
r14: .word 0
x0:   .word 0
y0:   .word 0
x1:   .word 0
y1:   .word 0

xc:   .word 0
yc:   .word 0

shftmp:     .word 0     /;сдвиг в PutTextPPU
bold:       .word 0     /;величина утолщения символа
RunProcPPU: .word 0     /;битовая карта подпрограмм
PixelAddr:  .word 0
PixelColor: .word 0
LineColorPPU:  .word 0
PixelXPPU:     .word 0
PixelShift:    .word 0
ShakeShiftPPU: .word 0    /;адрес (>>1) переменной ShakeShift в памяти ЦП
addr_sprPPU:   .word 0

FntTable: .word 0117430

MaskTable: .byte 01, 02, 04, 010, 020, 040, 0100, 0200

/; Биты от N до 7 включительно (левая граница прямоугольника)
LeftMaskTable:
    .byte 0377, 0376, 0374, 0370, 0360, 0340, 0300, 0200

/; Биты от 0 до N включительно (правая граница прямоугольника)
RightMaskTable:
    .byte 0001, 0003, 0007, 0017, 0037, 0077, 0177, 0377

TAddr:  /; Таблица адресов
TMaskTable:      .word MaskTable - LT
TLeftMaskTable:  .word LeftMaskTable - LT
TRightMaskTable: .word RightMaskTable - LT
TLineTable:   .word LineTable - LT
.word 0

str_buff:         .byte 0
str_buffer:       .fill 40, 1, 0  /; Буфер для строки

LineTable:  .fill 286, 2, 0 ;/286 строк

.even


pp.end:

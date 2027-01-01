#!/usr/bin/bash

~/data/develop/UKNC/GCC-UKNC-RT11/gcc/bin/pdp11-uknc-rt11-gcc \
    -std=gnu23 -fomit-frame-pointer -O2 \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    -c clock2.c -o clock2.o

~/data/develop/UKNC/GCC-UKNC-RT11/gcc/bin/pdp11-uknc-rt11-gcc \
    -Wl,-Map=clock2.map \
    ./../libkeyb/libkeyb.o \
    ./../libgraph/libgraph.o \
    ./../ftoa/ftoa.o \
    ./clock2.o \
    -o clock2.sav

cp -f ./clock2.sav ../../../../dsk/clock2.sav

cd ../../../../dsk

./builddsk_clock2.sh


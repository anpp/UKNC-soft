#!/usr/bin/bash

~/data/develop/UKNC/GCC-UKNC-RT11/gcc/bin/pdp11-uknc-rt11-gcc \
    -std=gnu23 -fomit-frame-pointer -O2 \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    -c spline.c -o spline.o

~/data/develop/UKNC/GCC-UKNC-RT11/gcc/bin/pdp11-uknc-rt11-gcc \
    -Wl,-Map=spline.map \
    ./../libkeyb/libkeyb.o \
    ./../libmouse/libmouse.o \
    ./../libgraph/libgraph.o \
    ./../ftoa/ftoa.o \
    ./spline.o \
    -o spline.sav

cp -f ./spline.sav ../../../../dsk/spline.sav

cd ../../../../dsk

./builddsk_spline.sh


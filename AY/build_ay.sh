#!/usr/bin/bash

set -e

cd "$(dirname "$0")"

GCC=~/data/develop/UKNC/GCC-UKNC-RT11/gcc/bin/pdp11-uknc-rt11-gcc
AS=~/data/develop/UKNC/GCC-UKNC-RT11/gcc/bin/pdp11-uknc-rt11-as

# libppu (исходник мог меняться)
$AS ./../libppu/libppu.s -o ./../libppu/libppu.o

# ПП-плеер
$AS ./ayplayer.s -o ./ayplayer.o

# ЦП-часть
$GCC -std=gnu23 -fomit-frame-pointer -O2 \
    -ffunction-sections -fdata-sections \
    -c ./aydemo.c -o ./aydemo.o

# Линковка
$GCC -Wl,-Map=aydemo.map \
    ./aydemo.o ./ayplayer.o ./../libppu/libppu.o \
    -o ./aydemo.sav

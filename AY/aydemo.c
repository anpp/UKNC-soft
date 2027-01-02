// Пример проигрывания одиночного AYFX-эффекта eff01.afx на УКНЦ.
//
// Сам эффект хранится в памяти ЦП (массив eff01_data), выделяется
// память в ПП через getmemPPU() и эффект копируется туда через
// copyMem(). Плеер (ayplayer.s) также лежит в памяти ЦП в виде
// позиционно-независимого блока и запускается в ПП через runPPU().
//
// runPPU() возвращает управление после того, как плеер ПП завершит
// проигрывание и вернётся в монитор ПП (команда освобождения памяти
// обрабатывается монитором после возврата из кода ПП).

#include "../libppu/libppu.h"

// Содержимое AY/eff01.afx (19 байт) + нулевой байт до чётного размера.
// Выравнивание на слово: copyMem()/монитор ПП копируют слова.
static const unsigned char eff01_data[20] __attribute__((aligned(2))) = {
    0x6f, 0xec, 0x00, 0x1f,
    0xef, 0x35, 0x01, 0x00,
    0xaf, 0x03, 0x02,
    0xad, 0xbc, 0x01,
    0xa9, 0x7d, 0x01,
    0xd0, 0x20,
    0x00
};

extern unsigned char ayplayer_beg[];
extern unsigned char ayplayer_end[];
extern unsigned short ayplayer_effect_addr;

int main(void)
{
    unsigned int ppu_effect;

    ppu_effect = getmemPPU(sizeof(eff01_data));
    if (ppu_effect == 0)
        return 1;

    if (!copyMem((unsigned int)eff01_data, ppu_effect,
                 sizeof(eff01_data) / 2)) {
        freememPPU(ppu_effect);
        return 2;
    }

    // Сообщить плееру ПП адрес эффекта в памяти ПП.
    ayplayer_effect_addr = (unsigned short)ppu_effect;

    // Запустить плеер; он сам вернётся в монитор ПП по окончании эффекта.
    runPPU(ayplayer_beg, (unsigned int)(ayplayer_end - ayplayer_beg));

    freememPPU(ppu_effect);
    return 0;
}

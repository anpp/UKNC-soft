#ifndef LIB_PPU_H
#define LIB_PPU_H

extern void runPPU(void* func_adr, unsigned int size);
extern unsigned int getmemPPU(unsigned int size);
extern void freememPPU(unsigned int adr);
//Копирует words слов (2*words байт) в ПП по адресу ppuAddr.
//cpuAddr - адрес данных в памяти ЦП (должен быть чётным),
//ppuAddr - адрес, выделенный getmemPPU().
//Возвращает 1 при успехе, 0 при ошибке.
extern unsigned int copyMem(unsigned int cpuAddr, unsigned int ppuAddr,
                            unsigned int words);
//Запускает код в ПП по уже загруженному адресу ppuAddr (команда 030).
//Возвращает 1 при успехе, 0 при ошибке.
extern unsigned int runPPUAt(unsigned int ppuAddr);

#endif //LIB_PPU_H

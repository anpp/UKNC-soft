#include "../libgraph/libgraph.h"
#include "../libkeyb/libkeyb.h"
#include "../libmouse/libmouse.h"
#include "../libppu/libppu.h"
#include "../common/random.h"
#include "../common/lfsr.h"
#include "cell.h"
#include "segments7digit.h"

// Звук проигрыша: streets_of_rage_2/noname012.afx (364 байта, чётный размер).
// Лежит в памяти ЦП и копируется в ПП через copyMem().
static const unsigned char lose_sound_data[364] __attribute__((aligned(2))) = {
    0xef, 0x50, 0x01, 0x1f, 0xaf, 0xf7, 0x01, 0xaf,
    0x7b, 0x02, 0xaf, 0xf8, 0x03, 0x90, 0x90, 0x7f,
    0xa8, 0x08, 0x10, 0x1f, 0x1f, 0xef, 0xf7, 0x01,
    0x1f, 0xaf, 0x7b, 0x02, 0xaf, 0xf8, 0x03, 0x7f,
    0xa8, 0x08, 0x10, 0x90, 0x5f, 0x1f, 0x1f, 0x1f,
    0x5e, 0x10, 0x1e, 0x1e, 0xee, 0xf7, 0x01, 0x1f,
    0xae, 0x7b, 0x02, 0xae, 0xf8, 0x03, 0x7e, 0xa8,
    0x08, 0x10, 0x90, 0x5e, 0x1f, 0x1e, 0x1e, 0x5d,
    0x10, 0x1d, 0x1d, 0xed, 0xf7, 0x01, 0x1f, 0xad,
    0x7b, 0x02, 0xad, 0xf8, 0x03, 0x7d, 0xa8, 0x08,
    0x10, 0x90, 0x5d, 0x1f, 0x1d, 0x1d, 0x5c, 0x10,
    0x1c, 0x1c, 0xec, 0xf7, 0x01, 0x1f, 0xac, 0x7b,
    0x02, 0xac, 0xf8, 0x03, 0x7c, 0xa8, 0x08, 0x10,
    0x90, 0x5c, 0x1f, 0x1c, 0x1c, 0x5b, 0x10, 0x1b,
    0x1b, 0xeb, 0xf7, 0x01, 0x1f, 0xab, 0x7b, 0x02,
    0xab, 0xf8, 0x03, 0x7b, 0xa8, 0x08, 0x10, 0x90,
    0x5b, 0x1f, 0x1b, 0x1b, 0x5a, 0x10, 0x1a, 0x1a,
    0xea, 0xf7, 0x01, 0x1f, 0xaa, 0x7b, 0x02, 0xaa,
    0xf8, 0x03, 0x7a, 0xa8, 0x08, 0x10, 0x90, 0x5a,
    0x1f, 0x1a, 0x1a, 0x59, 0x10, 0x19, 0x19, 0xe9,
    0xf7, 0x01, 0x1f, 0xa9, 0x7b, 0x02, 0xa9, 0xf8,
    0x03, 0x79, 0xa8, 0x08, 0x10, 0x90, 0x59, 0x1f,
    0x19, 0x19, 0x58, 0x10, 0x18, 0x18, 0xe8, 0xf7,
    0x01, 0x1f, 0xa8, 0x7b, 0x02, 0xa8, 0xf8, 0x03,
    0x78, 0xa8, 0x08, 0x10, 0x90, 0x58, 0x1f, 0x18,
    0x18, 0x57, 0x10, 0x17, 0x17, 0xe7, 0xf7, 0x01,
    0x1f, 0xa7, 0x7b, 0x02, 0xa7, 0xf8, 0x03, 0x77,
    0xa8, 0x08, 0x10, 0x90, 0x57, 0x1f, 0x17, 0x17,
    0x56, 0x10, 0x16, 0x16, 0xe6, 0xf7, 0x01, 0x1f,
    0xa6, 0x7b, 0x02, 0xa6, 0xf8, 0x03, 0x76, 0xa8,
    0x08, 0x10, 0x90, 0x56, 0x1f, 0x16, 0x16, 0x55,
    0x10, 0x15, 0x15, 0xe5, 0xf7, 0x01, 0x1f, 0xa5,
    0x7b, 0x02, 0xa5, 0xf8, 0x03, 0x75, 0xa8, 0x08,
    0x10, 0x90, 0x55, 0x1f, 0x15, 0x15, 0x54, 0x10,
    0x14, 0x14, 0xe4, 0xf7, 0x01, 0x1f, 0xa4, 0x7b,
    0x02, 0xa4, 0xf8, 0x03, 0x74, 0xa8, 0x08, 0x10,
    0x90, 0x54, 0x1f, 0x14, 0x14, 0x53, 0x10, 0x13,
    0x13, 0xe3, 0xf7, 0x01, 0x1f, 0xa3, 0x7b, 0x02,
    0xa3, 0xf8, 0x03, 0x73, 0xa8, 0x08, 0x10, 0x90,
    0x53, 0x1f, 0x13, 0x13, 0x52, 0x10, 0x12, 0x12,
    0xe2, 0xf7, 0x01, 0x1f, 0xa2, 0x7b, 0x02, 0xa2,
    0xf8, 0x03, 0x72, 0xa8, 0x08, 0x10, 0x90, 0x52,
    0x1f, 0x12, 0x12, 0x51, 0x10, 0x11, 0x11, 0xe1,
    0xf7, 0x01, 0x1f, 0xa1, 0x7b, 0x02, 0xa1, 0xf8,
    0x03, 0x71, 0xa8, 0x08, 0x10, 0x90, 0x51, 0x1f,
    0x11, 0x11, 0xd0, 0x20
};

// AY-плеер (AY/ayplayer.s, линкуется как ayplayer.o)
extern unsigned char ayplayer_beg[];
extern unsigned char ayplayer_end[];
extern unsigned char ayplayer_start_bg[];
extern unsigned short ayplayer_effect_addr;
extern unsigned short ayplayer_done_addr;

volatile unsigned short ay_done = 1;
unsigned int ay_effect_ppu = 0;
unsigned int ay_player_ppu = 0;
bool ay_ready = false;

#define SCREEN_W   640
#define SCREEN_H   264

#define SMILE_W    28
#define SMILE_H    28
#define CELL_SIZE  16

#define HEADER_H 30
#define MAX_FIELD_W  (SCREEN_W / CELL_SIZE)
#define MAX_FIELD_H  ((SCREEN_H - HEADER_H) / CELL_SIZE)

#define MAX_CELLS  (MAX_FIELD_W * MAX_FIELD_H)

#define MENU_BTN_W 160
#define MENU_BTN_H 30
#define MENU_BTN_STEP 34

typedef enum
{
    STATE_MENU,
    STATE_GAME,
    STATE_EXIT,
    STATE_INIT,
} GameState;

typedef enum
{
    SMILE_INIT,
    SMILE_NORMAL,
    SMILE_WIN,
    SMILE_DEAD,
    SMILE_SCARED
} SmileState;


const char *menuLabels[] = {
    "BEGINNER",
    "AMATEUR",
    "PROFESSIONAL",
    "EXIT"
};

typedef struct
{
    unsigned char x;
    unsigned char y;
} Point;

unsigned int cell_sprite_addr = 0;
unsigned int opened_cell_sprite_addr = 0;

Point currentCell;
bool  hasCurrentCell = false;
bool  needClear = false;

int field_w = 9;
int field_h = 9;
int total_mines = 10;
int flags = 0;
int innercellcolor = COLOR_WHITE;
int seconds = 0;

Point queue[MAX_FIELD_W * MAX_FIELD_H];

Cell board[MAX_FIELD_W][MAX_FIELD_H];
Cell board_copy[MAX_FIELD_W][MAX_FIELD_H];

bool gameOver = false;
bool gameWon = false;
bool firstClick = true;
volatile GameState currentState = STATE_MENU;
char currentMode = -1;
bool initBySmile = false;

int smileX, smileY;

char* emptystr = "                                 ";


// Глобальные переменные для передачи клика из обработчика в main
volatile bool hasPendingClick = false;
volatile int pendingX = 0;
volatile int pendingY = 0;
volatile bool pendingLeft = true;
volatile bool pendingDown;

int offset_x, offset_y; 


volatile unsigned int frameCounter = 0;

// ВЗРЫВ МИНЫ: вертикальная тряска экрана (величина сдвига в строках, шаг = 1 кадр).
// Только ПОЛОЖИТЕЛЬНЫЕ значения: отрицательный сдвиг в ПП запрещён (цепочка списка
// видеострок уйдёт ниже $02500 - в разделитель и регистры управления -> зависание).
// Экран дёргается вверх, снизу появляется чёрная полоса.
#define SHAKE_STEPS 24
const int shakePattern[SHAKE_STEPS] = {
      7,  7,  0,  0,  6,  6,  0,  0,
      5,  5,  0,  0,  4,  4,  0,  0,
      2,  2,  0,  0,  1,  1,  0,  0
};
volatile int shakeStep = -1;   // -1 = тряски нет; 0..SHAKE_STEPS-1 = идёт тряска

void stopTimer();   //определение ниже

void OnFrameEvent()
{
    frameCounter++;

    if (shakeStep >= 0)
    {
        if (shakeStep < SHAKE_STEPS)
        {
            setScreenShift(shakePattern[shakeStep]);   // величина в строках
            shakeStep++;
        }
        else
        {
            // тряска закончена - вернуть экран и остановить таймер
            setScreenShift(0);
            shakeStep = -1;
            stopTimer();
        }
    }
}

void stopTimer()
{
    setOnFrame(nullptr);
    frameCounter = 0;
}

void startTimer()
{
    setOnFrame(OnFrameEvent);
}

// Запуск звука проигрыша. Вызывается при остановленном (через pauseGraph)
// основном цикле ПП: монитор ПП в этот момент обрабатывает команды К2.
void startLoseSound()
{
    unsigned int size;

    if (!ay_ready)
    {
        ay_effect_ppu = getmemPPU(sizeof(lose_sound_data));
        if (!ay_effect_ppu)
            return;

        if (!copyMem((unsigned int)lose_sound_data, ay_effect_ppu,
                     sizeof(lose_sound_data) / 2)) {
            freememPPU(ay_effect_ppu);
            ay_effect_ppu = 0;
            return;
        }

        // Адреса для ПП-плеера: эффект в ПП и флаг завершения в ЦП.
        ayplayer_effect_addr = (unsigned short)ay_effect_ppu;
        ayplayer_done_addr = (unsigned short)(((unsigned int)&ay_done) >> 1);

        size = (unsigned int)(ayplayer_end - ayplayer_beg);
        ay_player_ppu = getmemPPU(size);
        if (!ay_player_ppu) {
            freememPPU(ay_effect_ppu);
            ay_effect_ppu = 0;
            return;
        }

        if (!copyMem((unsigned int)ayplayer_beg, ay_player_ppu, size / 2)) {
            freememPPU(ay_player_ppu);
            freememPPU(ay_effect_ppu);
            ay_player_ppu = 0;
            ay_effect_ppu = 0;
            return;
        }

        ay_ready = true;
    }

    ay_done = 0;
    if (!runPPUAt(ay_player_ppu +
                  (unsigned int)(ayplayer_start_bg - ayplayer_beg)))
        ay_done = 1;
}

void drawFlag(int x, int y)
{
    fillRect(x, y, x + 1, y + 8, COLOR_BLACK);
    fillRect(x - 4, y + 8, x + 5, y + 8, COLOR_BLACK);
    fillRect(x - 6, y, x, y + 3, COLOR_RED);
}


void drawButton(int x1, int y1, int x2, int y2)
{
    rect(x1, y1, x2, y2, COLOR_BLACK);
    fillRect(x1 + 1, y1 + 1, x2 - 1, y2 - 1, COLOR_CYAN);
    fillRect(x1 + 1, y1 + 1, x2 - 1, y1 + 2, COLOR_WHITE);
    fillRect(x1 + 1, y2 - 2, x2 - 1, y2 - 1, COLOR_MAGENTA);
    fillRect(x2 - 2, y1 + 2, x2 - 1, y2 - 1, COLOR_MAGENTA);
    fillRect(x1 + 1, y1 + 1, x1 + 2, y2 - 1, COLOR_WHITE);
}

void drawPressedButton(int x1, int y1, int x2, int y2)
{
    rect(x1, y1, x2, y2, COLOR_BLACK);
    fillRect(x1 + 1, y1 + 1, x2 - 1, y2 - 1, COLOR_CYAN);
    fillRect(x1 + 1, y1 + 1, x2 - 1, y1 + 2, COLOR_MAGENTA);
    fillRect(x1 + 1, y2 - 2, x2 - 1, y2 - 1, COLOR_WHITE);
    fillRect(x2 - 2, y1 + 2, x2 - 1, y2 - 1, COLOR_WHITE);
    fillRect(x1 + 1, y1 + 1, x1 + 2, y2 - 1, COLOR_MAGENTA);
}

void drawSmile(int x, int y, SmileState st)
{
    int xc = x + (SMILE_W / 2);
    int yc = y + (SMILE_H / 2);
    fillCircle(xc, yc, (SMILE_W / 2) - 6, COLOR_YELLOW);
    circle(xc, yc, (SMILE_W / 2) - 6, COLOR_BLUE);

    switch(st)
    {
    case SMILE_INIT:
        fillCircle(xc - 4, yc - 2, 1, COLOR_BLACK);
        fillCircle(xc + 4, yc - 2, 1, COLOR_BLACK);
        fillRect(xc - 3, yc + 5, xc + 3, yc + 5, COLOR_BLACK);
        break;
    case SMILE_DEAD:
        putChar('*', xc - 8, yc - 6, COLOR_BLACK, 0);
        putChar('*', xc + 0, yc - 6, COLOR_BLACK, 0);
 
        fillRect(xc - 1, yc + 3, xc + 1, yc + 3, COLOR_BLACK);
        putPixel(xc - 2, yc + 4, COLOR_BLACK);
        putPixel(xc - 3, yc + 5, COLOR_BLACK);
        putPixel(xc + 2, yc + 4, COLOR_BLACK);
        putPixel(xc + 3, yc + 5, COLOR_BLACK);
        break;
    case SMILE_NORMAL:
        fillCircle(xc - 4, yc - 2, 1, COLOR_BLACK);
        fillCircle(xc + 4, yc - 2, 1, COLOR_BLACK);

        fillRect(xc - 1, yc + 5, xc + 1, yc + 5, COLOR_BLACK);
        putPixel(xc - 2, yc + 4, COLOR_BLACK);
        putPixel(xc - 3, yc + 3, COLOR_BLACK);
        putPixel(xc + 2, yc + 4, COLOR_BLACK);
        putPixel(xc + 3, yc + 3, COLOR_BLACK);
        break;
    case SMILE_SCARED:
        fillCircle(xc - 4, yc - 2, 1, COLOR_BLACK);
        fillCircle(xc + 4, yc - 2, 1, COLOR_BLACK);

        circle(xc, yc + 3, 3, COLOR_BLACK);
        break;
    case SMILE_WIN:
        fillCircle(xc - 4, yc - 2, 3, COLOR_BLACK);
        fillCircle(xc + 4, yc - 2, 3, COLOR_BLACK);
        fillRect(xc - 2, yc - 4, xc + 2, yc - 3, COLOR_BLACK);

        fillRect(xc - 1, yc + 4, xc + 1, yc + 4, COLOR_BLACK);
        fillRect(xc - 1, yc + 5, xc + 1, yc + 5, COLOR_BLACK);
        putPixel(xc - 2, yc + 4, COLOR_BLACK);
        putPixel(xc - 3, yc + 3, COLOR_BLACK);
        putPixel(xc + 2, yc + 4, COLOR_BLACK);
        putPixel(xc + 3, yc + 3, COLOR_BLACK);

        break;
    default:
        break;
    }
}

void drawMenuButton(int index, bool pressed)
{
    unsigned int x1 = (SCREEN_W - MENU_BTN_W) / 2;
    unsigned int y1 = (SCREEN_H - (4 * MENU_BTN_STEP)) / 2 + index * MENU_BTN_STEP;
    unsigned int x2 = x1 + MENU_BTN_W;
    unsigned int y2 = y1 + MENU_BTN_H;

    if(pressed)
      drawPressedButton(x1, y1, x2, y2);
    else
      drawButton(x1, y1, x2, y2);
    
    const char *label = menuLabels[index];
    int textLen = 0;
    while (label[textLen] != '\0') textLen++;
    unsigned int textX = x1 + (MENU_BTN_W - textLen * 8) / 2;
    unsigned int textY = y1 + (MENU_BTN_H - 8) / 2;
    
    if(pressed)
    {
      textX += 2;
      textY += 2;
    }    

    putText1(label, textX, textY, COLOR_BLACK, 1);
}

void drawMenu()
{
    hideMouse();
    if (needClear) clearScreen();
    printTop(1, emptystr);
    printTop(1, "MINESWEEPER - MAIN MENU");
    
    drawMenuButton(0, false);
    drawMenuButton(1, false);
    drawMenuButton(2, false);
    drawMenuButton(3, false);
    showMouse();
}

void drawPressedCell(int cx, int cy)
{
    int x1 = offset_x + cx * CELL_SIZE;
    int y1 = offset_y + cy * CELL_SIZE;
    int x2 = x1 + CELL_SIZE - 1;
    int y2 = y1 + CELL_SIZE - 1;

    Cell *c = &board[cx][cy];
    drawPressedButton(x1, y1, x2, y2);
}


void drawCell(int cx, int cy)
{
    int x1 = offset_x + cx * CELL_SIZE;
    int y1 = offset_y + cy * CELL_SIZE;
    int x2 = x1 + CELL_SIZE - 1;
    int y2 = y1 + CELL_SIZE - 1;

    Cell *c = &board[cx][cy];
    
    if(!Cell_isOpen(c))
    {
        //drawButton(x1, y1, x2, y2);
        drawSprite(x1, y1, cell_sprite_addr);
        if (Cell_isFlagged(c))
            drawFlag(x1 + 8, y1 + 4);
    } 
    else
    {
        if(innercellcolor == COLOR_RED)
        {
           fillRect(x1, y1, x2, y2, innercellcolor);
           rect(x1, y1, x2, y2, COLOR_BLACK);
        }
        else
           drawSprite(x1, y1, opened_cell_sprite_addr);

        if (Cell_isMine(c))
        {
            fillCircle(x1 + CELL_SIZE / 2, y1 + CELL_SIZE / 2, 4, COLOR_BLACK);
            putPixel(x1 + CELL_SIZE / 2, y1 + CELL_SIZE / 2, COLOR_RED);
        }
        else 
        if (Cell_getNeighborMines(c) > 0)
        {
            char digit = (char)('0' + Cell_getNeighborMines(c));
            
            unsigned int color = COLOR_BLUE;
            switch(Cell_getNeighborMines(c))
            {
            case 1: 
                color = COLOR_BLUE;
                break;
            case 2: 
                color = COLOR_GREEN;
                break;
            case 3: 
                color = COLOR_RED;
                break;
            default:
              color = COLOR_BLACK;
            }
            putChar(digit, x1 + 5, y1 + 3, color, 2);
        }
    }
}

// Перечёркнутый флаг - неверная метка, показывается при проигрыше
void drawWrongFlag(int cx, int cy)
{
    int x1 = offset_x + cx * CELL_SIZE;
    int y1 = offset_y + cy * CELL_SIZE;
    int x2 = x1 + CELL_SIZE - 1;
    int y2 = y1 + CELL_SIZE - 1;

    drawCell(cx, cy);  // закрытая клетка с флагом

    // чёрный крест поверх
    line(x1 + 2, y1 + 2, x2 - 2, y2 - 2, COLOR_BLACK);
    line(x2 - 2, y1 + 2, x1 + 2, y2 - 2, COLOR_BLACK);
}

unsigned int cells_to_draw[MAX_CELLS];

void drawInitialBoard()
{
    currentState = STATE_INIT;
    printTop(1, emptystr);
    printTop(1, "MINESWEEPER - ");
    printTop(15, menuLabels[currentMode]);

    stopTimer();
    //сброс тряски экрана (на случай перезапуска во время/после взрыва)
    shakeStep = -1;
    setScreenShift(0);

    printBottom(1, emptystr);
    printBottom(1, "LOADING...");

    gameOver = false;
    gameWon = false;
    firstClick = true;
    flags = 0;
    seconds = 0;

    offset_x = ((SCREEN_W / 2) - (field_w * CELL_SIZE / 2)) & 0177770;
    offset_y = ((SCREEN_H + 30) / 2) - (field_h * CELL_SIZE / 2); //по вертикале оставляем свободное место наверху

    smileX = (SCREEN_W / 2) - (SMILE_W / 2);
    smileY = offset_y - SMILE_H;

    drawButton(smileX, smileY, smileX + SMILE_W, smileY + SMILE_H);
    drawSmile(smileX, smileY, SMILE_INIT);

    drawNumberDisplay(offset_x, offset_y - TOTALHEIGHT, total_mines);
    drawNumberDisplay(offset_x + (field_w * CELL_SIZE) - TOTALWIDTH, offset_y - TOTALHEIGHT, seconds);

    //копия поля
    for (int x = 0; x < field_w; x++)
        for (int y = 0; y < field_h; y++)
            board_copy[x][y] = board[x][y];
    
    //сброс игрового поля
    for (int x = 0; x < field_w; x++)
        for (int y = 0; y < field_h; y++)
            Cell_init(&board[x][y]);

    //отрисовка 
    int count = 0;

    // индексы только тех ячеек, которые нужно нарисовать
    for (int x = 0; x < field_w; x++)
    {
        for (int y = 0; y < field_h; y++)
        {
            if (initBySmile && !(Cell_isOpen(&board_copy[x][y]) || Cell_isFlagged(&board_copy[x][y])))
                continue;
            cells_to_draw[count++] = (y * field_w) + x;
        }
    }

    if (count > 0)
    {
        for (int i = count - 1; i > 0; i--)
        {
            int j = lfsr() % (i + 1);

            // swap
            unsigned int temp = cells_to_draw[i];
            cells_to_draw[i] = cells_to_draw[j];
            cells_to_draw[j] = temp;
        }

        for (int i = 0; i < count; i++)
        {
            unsigned int idx = cells_to_draw[i];
            int x = idx % field_w;
            int y = idx / field_w;

            //drawCell(x, y);
            drawSprite(offset_x + x * CELL_SIZE, offset_y + y * CELL_SIZE, cell_sprite_addr);
        }
    }

    drawSmile(smileX, smileY, SMILE_NORMAL);
    currentState = STATE_GAME;

    printBottom(1, emptystr);
    printBottom(1, "ESC(AR2) - back");
    printBottom(18, "SPACE - palette");
}

void checkWinCondition()
{
    int closedOrFlaggedCount = 0;
    for (int x = 0; x < field_w; x++)
    {
        for (int y = 0; y < field_h; y++)
        {
            if (!Cell_isOpen(&board[x][y]))
                closedOrFlaggedCount++;
        }
    }
    if (closedOrFlaggedCount == total_mines)
    {
        gameWon = true;
        gameOver = true;
        stopTimer();
        printTop(1, emptystr);
        printTop(1, "YOU WIN!");
        drawSmile(smileX, smileY, SMILE_WIN);
    }
}

void generateMines(int safeX, int safeY)
{
    random_init(getFrameCount());

    // Безопасная зона 3x3 вокруг первого клика.
    // Если мин слишком много для такой зоны - исключаем только саму клетку клика
    int safeR = (total_mines <= field_w * field_h - 9) ? 1 : 0;

    int placed = 0;
    while (placed < total_mines)
    {
        int rx = random_range(0, field_w - 1);
        int ry = random_range(0, field_h - 1);
        
        // Не ставим мину в безопасную зону первого клика
        if (rx >= safeX - safeR && rx <= safeX + safeR &&
            ry >= safeY - safeR && ry <= safeY + safeR) continue;

        if (!Cell_isMine(&board[rx][ry]))
        {
            Cell_setMine(&board[rx][ry], true);
            placed++;
        }
    }

    // Расчет цифр-соседей
    for (int x = 0; x < field_w; x++)
    {
        for (int y = 0; y < field_h; y++)
        {
            if (Cell_isMine(&board[x][y])) continue;
            
            unsigned int count = 0;
            for (int dx = -1; dx <= 1; dx++)
            {
                for (int dy = -1; dy <= 1; dy++)
                {
                    int nx = x + dx;
                    int ny = y + dy;
                    if (nx >= 0 && nx < field_w && ny >= 0 && ny < field_h)
                        if (Cell_isMine(&board[nx][ny])) count++;
                }
            }
            Cell_setNeighborMines(&board[x][y], count);
        }
    }
}

void openCell(int startX, int startY)
{
    if (startX < 0 || startX >= field_w || startY < 0 || startY >= field_h) return;
    if (Cell_isOpen(&board[startX][startY]) || Cell_isFlagged(&board[startX][startY])) return;

    if (Cell_isMine(&board[startX][startY]))
    {
        Cell_setOpen(&board[startX][startY], true);
        innercellcolor = COLOR_RED;
        drawCell(startX, startY);
        innercellcolor = COLOR_WHITE;
        gameOver = true;

        // Запустить звук проигрыша в фоне (ПП EVNT), пока идёт тряска.
        // pauseGraph ненадолго останавливает MainPPU, чтобы монитор ПП
        // принял команды getmemPPU/copyMem/runPPUAt; затем графика
        // продолжает работать, а звук идёт параллельно.
        pauseGraph(true);
        startLoseSound();
        pauseGraph(false);

        // не останавливаем таймер сразу - запустить анимацию тряски;
        // по её окончании OnFrameEvent сам вызовет stopTimer()
        shakeStep = 0;
        printTop(1, emptystr);
        printTop(1, "BOOM!");

        for (int i = 0; i < field_w; i++)
        {
            for (int j = 0; j < field_h; j++)
            {
                if (Cell_isOpen(&board[i][j])) continue;

                if (Cell_isMine(&board[i][j]))
                {
                    Cell_setOpen(&board[i][j], true);
                    drawCell(i, j);
                }
                else if (Cell_isFlagged(&board[i][j]))
                {
                    // неверный флаг - перечеркнуть
                    drawWrongFlag(i, j);
                }
            }
        }
        drawSmile(smileX, smileY, SMILE_DEAD);
        return;
    }
    else
        drawSmile(smileX, smileY, SMILE_NORMAL);

    int head = 0;
    int tail = 0;

    Cell_setOpen(&board[startX][startY], true);
    drawCell(startX, startY);

    queue[tail].x = startX;
    queue[tail].y = startY;
    tail++;

    while (head < tail)
    {
        Point p = queue[head++];

        if(Cell_getNeighborMines(&board[p.x][p.y]) == 0)
        {
            for (int dx = -1; dx <= 1; dx++)
            {
                for (int dy = -1; dy <= 1; dy++)
                {
                    if (dx == 0 && dy == 0) continue;

                    int nx = p.x + dx;
                    int ny = p.y + dy;

                    if (nx >= 0 && nx < field_w && ny >= 0 && ny < field_h)
                    {
                        if (!Cell_isOpen(&board[nx][ny]) && !Cell_isFlagged(&board[nx][ny]))
                        {
                            Cell_setOpen(&board[nx][ny], true);
                            drawCell(nx, ny);

                            queue[tail].x = nx;
                            queue[tail].y = ny;
                            tail++;
                        }
                    }
                }
            }
        }
    }
}

// Легковесный обработчик: передает клик в главный цикл
void OnMouseEvent(int x, int y, bool isLeft, bool down) 
{
    if(currentState == STATE_INIT) return;
    pendingX = x;
    pendingY = y;
    pendingLeft = isLeft;
    hasPendingClick = true;
    pendingDown = down;
}

void processMenuClick(int x, int y)
{
    int btnX1 = (SCREEN_W - MENU_BTN_W) / 2;
    int btnX2 = btnX1 + MENU_BTN_W;

    if (x < btnX1 || x > btnX2) return;

    for (int i = 0; i < 4; i++)
    {
        int btnY1 = (SCREEN_H - (4 * MENU_BTN_STEP)) / 2 + i * MENU_BTN_STEP;
        int btnY2 = btnY1 + MENU_BTN_H;

        if (y >= btnY1 && y <= btnY2)
        {
            currentMode = i;
            hideMouse();
            drawMenuButton(i, true);
            showMouse(); 
            if (i == 0)
            {
                field_w = 9;
                field_h = 9;
                total_mines = 10;
                currentState = STATE_GAME;
            }
            else if (i == 1)
            {
                field_w = 20;
                field_h = 12;
                total_mines = 37;
                currentState = STATE_GAME;
            }
            else if (i == 2)
            {
                field_w = 35;
                field_h = 14;
                total_mines = 90;
                currentState = STATE_GAME;
            }
            else if (i == 3)
                currentState = STATE_EXIT;
            break;
        }
    }
}

void releaseCurrentCell()
{
    if(hasCurrentCell)
    {
        hideMouse();
        drawCell(currentCell.x, currentCell.y);
        drawSmile(smileX, smileY, SMILE_NORMAL);
        showMouse();
        hasCurrentCell = false;
    }
}


void processClick(int x, int y, bool isRight, bool isDown) 
{
    if (currentState == STATE_MENU)
    {
        if (!isRight)
            {
                if(!isDown) return;
                processMenuClick(x, y);
            }
        return;
    }

    if (x >= smileX && x < (smileX + SMILE_W) && y >= smileY && y < (smileY + SMILE_H))
    {
        releaseCurrentCell();

        if(!isDown || isRight) return;
        hideMouse();

        drawPressedButton(smileX, smileY, smileX + SMILE_W, smileY + SMILE_H);
        drawSmile(smileX + 2, smileY + 2, SMILE_NORMAL);
        drawButton(smileX, smileY, smileX + SMILE_W, smileY + SMILE_H);
        drawSmile(smileX, smileY, SMILE_NORMAL);

        initBySmile = true;
        drawInitialBoard();
        showMouse();
        return;
    }

    if (gameOver) return;

    if (x < offset_x || y < offset_y) 
    {
        releaseCurrentCell();
        return;
    }

    int cx = (x - offset_x) / CELL_SIZE;
    int cy = (y - offset_y) / CELL_SIZE;

    if (cx < 0 || cx >= field_w || cy < 0 || cy >= field_h)
    {
        releaseCurrentCell();
        return;
    }

    if((currentCell.x != cx || currentCell.y != cy) && !isDown)
    {
        releaseCurrentCell();
        return;
    }

    hideMouse();

    if (isRight && isDown) 
    { 
        if(!Cell_isOpen(&board[cx][cy])) 
        {
            if((Cell_isFlagged(&board[cx][cy]) || flags < total_mines))
            {
                Cell_toggleFlag(&board[cx][cy]);
                drawCell(cx, cy);
                flags += Cell_isFlagged(&board[cx][cy]) ? 1 : -1;
                drawNumberDisplay(offset_x, offset_y - TOTALHEIGHT, total_mines - flags);
            }
        }
    }
    else 
    {
        if(!Cell_isFlagged(&board[cx][cy]) && !Cell_isOpen(&board[cx][cy]) && !isRight) 
        { 
            if(isDown)
            {
                currentCell.x = cx;
                currentCell.y = cy;
                drawSmile(smileX, smileY, SMILE_SCARED);
                drawPressedCell(cx, cy);
                hasCurrentCell = true;
            }
            else
            if(hasCurrentCell)
            {
                hasCurrentCell = false;
                if (firstClick)
                {
                    generateMines(cx, cy);
                    firstClick = false;
                    startTimer();
                } 

                openCell(cx, cy);

                if (!gameOver)
                    checkWinCondition();
            }
        }
    }
    showMouse();
}

volatile long unsigned int palette = 0;
void OnKeyEvent(bool Up, unsigned char key_code)
{
    if(key_code == KEY_AR2 && !Up)
    {
        switch(currentState)
        {
        case STATE_MENU:
            currentState = STATE_EXIT;
            break;
        case STATE_GAME:
            currentState = STATE_MENU;
            break;
        default:
            break;
        }
    }
    if(key_code == KEY_SPACE && !Up)
    {
        if(palette == 0)
            palette = setPalette(0115230, 0177174);
        else
            palette = setPalette((palette >> 16) & 65535, palette & 65535);
    }
}


void initCellSprites(void)
{
//  закрытая клетка
    drawButton(0, 0, CELL_SIZE - 1, CELL_SIZE - 1);

    pauseGraph(true);
    cell_sprite_addr = getmemPPU(128);
    copySprite(0100000, cell_sprite_addr);

    pauseGraph(false);

//  открытая клетка
    fillRect(0, 0, CELL_SIZE - 1, CELL_SIZE - 1, innercellcolor);
    rect(0, 0, CELL_SIZE - 1, CELL_SIZE - 1, COLOR_BLACK);

    pauseGraph(true);

    opened_cell_sprite_addr = getmemPPU(128);
    copySprite(0100000, opened_cell_sprite_addr);

    pauseGraph(false);
}

void main() 
{
    resetScreen();

    if (!initMouse()) return;
    if (!initKeyb()) return;
    //for(volatile unsigned tmp = 65535; tmp > 0; tmp--); //задержка
    if (!initGraph()) return;

    setOnClick(OnMouseEvent);
    setOnKeyEvent(OnKeyEvent);
    
    //незаметное "мгновенное" заполнение черным
    unsigned long tmpPalette = setPalette(0, 0);
    initCellSprites();
    clearScreen();
    setPalette((tmpPalette >> 16) & 65535, tmpPalette & 65535);

    while (currentState != STATE_EXIT)
    {
        if (currentState == STATE_MENU)
        {
            stopTimer();
            drawMenu();
            needClear = true;

            printBottom(1, emptystr);
            printBottom(1, "ESC(AR2) - exit");
            printBottom(18, "SPACE - palette");

            while (currentState == STATE_MENU)
            {
                if (hasPendingClick)
                {
                    hasPendingClick = false;
                    processClick(pendingX, pendingY, !pendingLeft, pendingDown);
                }
            }
        }
        else if (currentState == STATE_GAME)
        {
            hideMouse();
            clearScreen();

            initBySmile = false;
            drawInitialBoard();
            hasPendingClick = false;

            showMouse();

            while (currentState == STATE_GAME)
            {
                if (frameCounter >= 50)
                {
                    frameCounter -= 50;

                    // не обновлять счётчик времени, пока идёт тряска/проигрыш
                    if (!gameOver)
                    {
                        seconds++;
            
                        if (seconds > 999) seconds = 999;

                        drawNumberDisplay(offset_x + (field_w * CELL_SIZE) - TOTALWIDTH, offset_y - TOTALHEIGHT, seconds);
                    }
                }
                if(hasPendingClick)
                {
                    hasPendingClick = false;
                    processClick(pendingX, pendingY, !pendingLeft, pendingDown);
                }
            }
        }
    }

    printTop(1, emptystr);
    printBottom(1, emptystr);

    hideMouse();

    // Дождаться завершения AY-эффекта, чтобы обработчик ПП вернул вектор
    // EVNT до остановки графика и освобождения памяти ПП.
    while (!ay_done) { }

    finishGraph();
    finishMouse();
    finishKeyb();
     
    if(cell_sprite_addr)
      freememPPU(cell_sprite_addr);
    if(opened_cell_sprite_addr)
      freememPPU(opened_cell_sprite_addr);
    if(ay_player_ppu)
      freememPPU(ay_player_ppu);
    if(ay_effect_ppu)
      freememPPU(ay_effect_ppu);

    resetScreen();
}

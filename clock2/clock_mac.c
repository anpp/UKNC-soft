/*
 * clock2.c — Часы с тремя циферблатами (порт QBasic clock2.bas на C + SDL2).
 *
 * Сборка:
 *   gcc -O2 -o clock2_c clock2.c $(sdl2-config --cflags --libs)
 */

#include <SDL.h>
#include <math.h>
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define W 640
#define H 480
#define CX 320
#define CY 240
#define PI 3.14159265358979323846

static SDL_Window   *win;
static SDL_Renderer *ren;
static SDL_Texture  *tex;
static Uint32 pal[16];
static Uint32 fb[W * H];   /* текущий кадр */
static Uint32 bg[W * H];   /* статичный фон */

/* ---------------- примитивы ---------------- */

static void px(int x, int y, int c) {
    if (x >= 0 && x < W && y >= 0 && y < H) fb[y * W + x] = pal[c];
}

static void line(int x0, int y0, int x1, int y1, int c) {
    int dx = abs(x1 - x0), sx = x0 < x1 ? 1 : -1;
    int dy = -abs(y1 - y0), sy = y0 < y1 ? 1 : -1;
    int e = dx + dy, e2;
    for (;;) {
        px(x0, y0, c);
        if (x0 == x1 && y0 == y1) break;
        e2 = 2 * e;
        if (e2 >= dy) { e += dy; x0 += sx; }
        if (e2 <= dx) { e += dx; y0 += sy; }
    }
}

static void box(int x0, int y0, int x1, int y1, int c) {
    int x, y, t;
    if (x0 > x1) { t = x0; x0 = x1; x1 = t; }
    if (y0 > y1) { t = y0; y0 = y1; y1 = t; }
    for (y = y0; y <= y1; y++)
        for (x = x0; x <= x1; x++)
            px(x, y, c);
}

static void circle(int cx, int cy, int r, int c) {
    int x = r, y = 0, e = 1 - r;
    while (x >= y) {
        px(cx + x, cy + y, c); px(cx - x, cy + y, c);
        px(cx + x, cy - y, c); px(cx - x, cy - y, c);
        px(cx + y, cy + x, c); px(cx - y, cy + x, c);
        px(cx + y, cy - x, c); px(cx - y, cy - x, c);
        y++;
        if (e < 0) e += 2 * y + 1;
        else { x--; e += 2 * (y - x) + 1; }
    }
}

/* залить внутренность круга (вместо общего flood-fill) */
static void fill_circle(int cx, int cy, int r, int c) {
    int y;
    for (y = -r; y <= r; y++) {
        int dx = (int)sqrt((double)r * r - y * y);
        line(cx - dx, cy + y, cx + dx, cy + y, c);
    }
}

/* ---------------- шрифт 5x7 ---------------- */

static const unsigned char FONT[128][7] = {
    ['0']={0x0E,0x11,0x13,0x15,0x19,0x11,0x0E},
    ['1']={0x04,0x0C,0x04,0x04,0x04,0x04,0x0E},
    ['2']={0x0E,0x11,0x01,0x02,0x04,0x08,0x1F},
    ['3']={0x0E,0x11,0x01,0x06,0x01,0x11,0x0E},
    ['4']={0x02,0x06,0x0A,0x12,0x1F,0x02,0x02},
    ['5']={0x1F,0x10,0x1E,0x01,0x01,0x11,0x0E},
    ['6']={0x06,0x08,0x10,0x1E,0x11,0x11,0x0E},
    ['7']={0x1F,0x01,0x02,0x04,0x08,0x08,0x08},
    ['8']={0x0E,0x11,0x11,0x0E,0x11,0x11,0x0E},
    ['9']={0x0E,0x11,0x11,0x0F,0x01,0x02,0x0C},
    ['A']={0x0E,0x11,0x11,0x1F,0x11,0x11,0x11},
    ['B']={0x1E,0x11,0x11,0x1E,0x11,0x11,0x1E},
    ['C']={0x0E,0x11,0x10,0x10,0x10,0x11,0x0E},
    ['D']={0x1E,0x11,0x11,0x11,0x11,0x11,0x1E},
    ['E']={0x1F,0x10,0x10,0x1E,0x10,0x10,0x1F},
    ['F']={0x1F,0x10,0x10,0x1E,0x10,0x10,0x10},
    ['G']={0x0E,0x11,0x10,0x17,0x11,0x11,0x0F},
    ['H']={0x11,0x11,0x11,0x1F,0x11,0x11,0x11},
    ['I']={0x0E,0x04,0x04,0x04,0x04,0x04,0x0E},
    ['K']={0x11,0x12,0x14,0x18,0x14,0x12,0x11},
    ['L']={0x10,0x10,0x10,0x10,0x10,0x10,0x1F},
    ['M']={0x11,0x1B,0x15,0x15,0x11,0x11,0x11},
    ['N']={0x11,0x19,0x15,0x13,0x11,0x11,0x11},
    ['O']={0x0E,0x11,0x11,0x11,0x11,0x11,0x0E},
    ['R']={0x1E,0x11,0x11,0x1E,0x14,0x12,0x11},
    ['S']={0x0F,0x10,0x10,0x0E,0x01,0x01,0x1E},
    ['T']={0x1F,0x04,0x04,0x04,0x04,0x04,0x04},
    ['U']={0x11,0x11,0x11,0x11,0x11,0x11,0x0E},
    [':']={0x00,0x04,0x04,0x00,0x04,0x04,0x00},
    ['-']={0x00,0x00,0x00,0x1F,0x00,0x00,0x00},
};

/* вывести строку шрифтом 5x7 */
static void text(int x, int y, const char *s, int c) {
    for (; *s; s++) {
        const unsigned char *g = FONT[(unsigned char)*s];
        int row, bit;
        for (row = 0; row < 7; row++)
            for (bit = 0; bit < 5; bit++)
                if (g[row] & (0x10 >> bit))
                    px(x + bit, y + row, c);
        x += 6;
    }
}

/* ---------------- семисегментные цифры ---------------- */

static void seg(int cx, int cy, int d, int c) {
    if (d == 1) { box(cx - 1, cy - 8, cx + 1, cy + 8, c); return; }
    if (d==0||d==2||d==3||d==5||d==6||d==7||d==8||d==9) box(cx-3, cy-8, cx+3, cy-6, c);
    if (d==0||d==2||d==3||d==4||d==7||d==8||d==9) box(cx+3, cy-6, cx+5, cy-1, c);
    if (d==0||d==3||d==4||d==5||d==6||d==7||d==8||d==9) box(cx+3, cy+1, cx+5, cy+6, c);
    if (d==0||d==2||d==3||d==5||d==6||d==8||d==9) box(cx-3, cy+6, cx+3, cy+8, c);
    if (d==0||d==2||d==6||d==8) box(cx-5, cy+1, cx-3, cy+6, c);
    if (d==0||d==4||d==5||d==6||d==8||d==9) box(cx-5, cy-6, cx-3, cy-1, c);
    if (d==2||d==3||d==4||d==5||d==6||d==8||d==9) box(cx-3, cy-1, cx+3, cy+1, c);
}

static void digit(int cx, int cy, int d, int c) {
    if (d >= 10) { seg(cx - 5, cy, 1, c); seg(cx + 5, cy, d - 10, c); }
    else seg(cx, cy, d, c);
}

/* ---------------- элементы часов ---------------- */

static void ticks(int r, int step, int c) {
    int i;
    for (i = 0; i < 360; i += step) {
        int x1 = CX + (int)lround((r - 19) * cos(PI / 180 * i));
        int y1 = CY - (int)lround((r - 19) * sin(PI / 180 * i));
        int x2 = CX + (int)lround((r - 15) * cos(PI / 180 * i));
        int y2 = CY - (int)lround((r - 15) * sin(PI / 180 * i));
        line(x1, y1, x2, y2, c);
    }
}

/* стрелка-треугольник на вершине циферблата */
static void arrow(int r, int c) {
    int apex = 258 - r, y;
    for (y = 0; y <= 7; y++)
        box(CX - y, apex + y, CX + y, apex + y, c);
}

/* угол цифры (формула fugol) */
static double fugol(int h, int m, int s, int z, char mode) {
    if (mode == 'c') return 90 + z * 30 - s * 6;
    if (mode == 'm') return 90 + z * 30 - m * 6 - s / 10;
    return 90 + z * 30 - h * 30 - m / 2;   /* 'h' */
}

/* нарисовать 12 цифр одного циферблата */
static void draw_digits(int r, int col, char mode, int h, int m, int s) {
    int z;
    for (z = 12; z >= 1; z--) {
        double t = fugol(h, m, s, z, mode);
        int x = CX + (int)lround(r * cos(PI / 180 * t));
        int y = CY - (int)lround(r * sin(PI / 180 * t));
        digit(x, y, z, col);
    }
}

/* статичный фон: кольца, деления, стрелки, подписи */
static void draw_background(void) {
    fill_circle(CX, CY, 203, 8);  circle(CX, CY, 203, 7);
    fill_circle(CX, CY, 175, 0);  circle(CX, CY, 175, 7);
    fill_circle(CX, CY, 158, 8);  circle(CX, CY, 158, 7);
    fill_circle(CX, CY, 130, 0);  circle(CX, CY, 130, 7);
    fill_circle(CX, CY, 113, 8);  circle(CX, CY, 113, 7);
    fill_circle(CX, CY, 85,  0);  circle(CX, CY, 85,  7);

    ticks(100, 6, 10);
    ticks(145, 6, 10);
    ticks(190, 6, 10);

    arrow(100, 4);
    arrow(145, 4);
    arrow(190, 4);

    /*
    text(90,  452, "SECONDS", 7);
    text(260, 452, "MINUTES", 7);
    text(430, 452, "HOURS",   7);
    */
}

/* ---------------- main ---------------- */

int main(void) {
    static const Uint32 RGB[16] = {
        0x000000, 0x0000AA, 0x00AA00, 0x00AAAA,
        0xAA0000, 0xAA00AA, 0xAA5500, 0xAAAAAA,
        0x555555, 0x5555FF, 0x55FF55, 0x55FFFF,
        0xFF5555, 0xFF55FF, 0xFFFF55, 0xFFFFFF
    };
    int i, running = 1, last = -1;

    SDL_Init(SDL_INIT_VIDEO);
    win = SDL_CreateWindow("Clock", SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED, W, H, 0);
    ren = SDL_CreateRenderer(win, -1, 0);
    tex = SDL_CreateTexture(ren, SDL_PIXELFORMAT_ARGB8888, SDL_TEXTUREACCESS_STREAMING, W, H);
    for (i = 0; i < 16; i++) pal[i] = 0xFF000000 | RGB[i];

    draw_background();
    memcpy(bg, fb, sizeof fb);

    while (running) {
        time_t now = time(NULL);
        struct tm *t = localtime(&now);

        if (t->tm_sec != last) {
            char tb[16], db[16];
            last = t->tm_sec;

            memcpy(fb, bg, sizeof fb);              /* стереть старые цифры */
            draw_digits(190, 2,  'h', t->tm_hour, t->tm_min, t->tm_sec);
            draw_digits(145, 14, 'm', t->tm_hour, t->tm_min, t->tm_sec);
            draw_digits(100, 5,  'c', t->tm_hour, t->tm_min, t->tm_sec);

            snprintf(tb, sizeof tb, "%02d:%02d:%02d", t->tm_hour, t->tm_min, t->tm_sec);
            snprintf(db, sizeof db, "%02d-%02d-%04d", t->tm_mon + 1, t->tm_mday, t->tm_year + 1900);
            text(288, 224, tb, 15);
            text(280, 240, db, 15);
    

            SDL_UpdateTexture(tex, NULL, fb, W * 4);
            SDL_RenderCopy(ren, tex, NULL, NULL);
            SDL_RenderPresent(ren);
        }

        SDL_Event ev;
        while (SDL_PollEvent(&ev))
            if (ev.type == SDL_QUIT || ev.type == SDL_KEYDOWN) running = 0;

        SDL_Delay(10);
    }

    SDL_DestroyTexture(tex);
    SDL_DestroyRenderer(ren);
    SDL_DestroyWindow(win);
    SDL_Quit();
    return 0;
}

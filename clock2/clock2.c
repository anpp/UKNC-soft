/*
 * clock2.c — Часы с тремя циферблатами для УКНЦ.
 *
 * Порт clock_mac.c (SDL2, 640x480) на платформу УКНЦ (640x264).
 * Вместо SDL используется libgraph, вместо time.h — отсчёт секунд
 * по кадровому прерыванию 50 Гц (как в mines).
 * Синус/косинус — целочисленная таблица (без math.h и плавающей точки).
 */

#include "../libgraph/libgraph.h"
#include "../libkeyb/libkeyb.h"

#define SCREEN_W 640
#define SCREEN_H 264

#define CX 320
#define CY 132

#define HOUR_RADIUS   118
#define MINUTE_RADIUS  90
#define SECOND_RADIUS  62

#define BG_BAND    COLOR_BLUE
#define RING_COLOR COLOR_WHITE
#define TICK_COLOR COLOR_CYAN
#define ARROW_COLOR COLOR_RED

#define HOUR_COLOR   COLOR_GREEN
#define MINUTE_COLOR COLOR_YELLOW
/* В палитре mines/УКНЦ цвет 3 (COLOR_MAGENTA) совпадает с цветом фона 1
 * (COLOR_BLUE), поэтому секунды рисуем красным. */
#define SECOND_COLOR COLOR_RED
#define TEXT_COLOR   COLOR_WHITE

/* ---------------- тригонометрия (целочисленная таблица) ---------------- */

/* sin(0..90 градусов) в масштабе 256.
 * Произведение r * table <= 127 * 256 = 32512, помещается в int. */
static const int sin_tab[91] = {
      0,   4,   9,  13,  18,  22,  27,  31,  36,  40,
     44,  49,  53,  58,  62,  66,  71,  75,  79,  83,
     88,  92,  96, 100, 104, 108, 112, 116, 120, 124,
    128, 132, 136, 139, 143, 147, 150, 154, 158, 161,
    165, 168, 171, 175, 178, 181, 184, 187, 190, 193,
    196, 199, 202, 204, 207, 210, 212, 215, 217, 219,
    222, 224, 226, 228, 230, 232, 234, 236, 237, 239,
    241, 242, 243, 245, 246, 247, 248, 249, 250, 251,
    252, 253, 254, 254, 255, 255, 255, 256, 256, 256,
    256
};

static int sin_deg(int deg) {
    deg %= 360;
    if (deg < 0)
        deg += 360;

    if (deg <= 90)
        return sin_tab[deg];
    if (deg <= 180)
        return sin_tab[180 - deg];
    if (deg <= 270)
        return -sin_tab[deg - 180];
    return -sin_tab[360 - deg];
}

static int cos_deg(int deg) {
    return sin_deg(deg + 90);
}

/* округлить r * sv / 256 */
static int trig_round(int r, int sv) {
    int v = r * sv;
    if (v >= 0)
        return (v + 128) >> 8;
    return -(((-v) + 128) >> 8);
}

static int rcos(int r, int deg) {
    return trig_round(r, cos_deg(deg));
}

static int rsin(int r, int deg) {
    return trig_round(r, sin_deg(deg));
}

/* ---------------- семисегментные цифры ---------------- */

/* маска сегментов цифр 0..9 (бит0=a, ... бит6=g); для 1 — отдельная вертикаль */
static const unsigned char digit_seg_mask[10] = {
    0b00111111, /* 0: a,b,c,d,e,f */
    0b00000110, /* 1: b,c (рисуется вертикальной палочкой) */
    0b01011011, /* 2: a,b,d,e,g */
    0b01001111, /* 3: a,b,c,d,g */
    0b01100110, /* 4: b,c,f,g */
    0b01101101, /* 5: a,c,d,f,g */
    0b01111101, /* 6: a,c,d,e,f,g */
    0b00000111, /* 7: a,b,c */
    0b01111111, /* 8: все */
    0b01101111  /* 9: a,b,c,d,f,g */
};

static void seg(int cx, int cy, int d, int c) {
    unsigned char m;

    if (d == 1) {
        fillRect(cx - 1, cy - 5, cx + 1, cy + 5, c);
        return;
    }

    m = digit_seg_mask[d];
    if (m & 0x01) fillRect(cx - 2, cy - 5, cx + 2, cy - 4, c); /* a */
    if (m & 0x02) fillRect(cx + 2, cy - 4, cx + 3, cy - 1, c); /* b */
    if (m & 0x04) fillRect(cx + 2, cy + 1, cx + 3, cy + 4, c); /* c */
    if (m & 0x08) fillRect(cx - 2, cy + 4, cx + 2, cy + 5, c); /* d */
    if (m & 0x10) fillRect(cx - 3, cy + 1, cx - 2, cy + 4, c); /* e */
    if (m & 0x20) fillRect(cx - 3, cy - 4, cx - 2, cy - 1, c); /* f */
    if (m & 0x40) fillRect(cx - 2, cy - 1, cx + 2, cy, c);     /* g */
}

static void digit(int cx, int cy, int d, int c) {
    if (d >= 10) {
        seg(cx - 3, cy, 1, c);
        seg(cx + 3, cy, d - 10, c);
    } else {
        seg(cx, cy, d, c);
    }
}

/* ---------------- элементы часов ---------------- */

/* угол цифры (формула fugol из оригинала):
 * кольца вращаются по часовой стрелке, цифры идут в обратном порядке. */
static int fugol(int h, int m, int s, int z, char mode) {
    if (mode == 'c')
        return 90 + z * 30 - s * 6;
    if (mode == 'm')
        return 90 + z * 30 - m * 6 - s / 10;
    return 90 + z * 30 - h * 30 - m / 2;
}

/* нарисовать 12 цифр одного циферблата */
static void draw_digits(int r, int col, char mode, int h, int m, int s) {
    int z;
    for (z = 12; z >= 1; z--) {
        int t = fugol(h, m, s, z, mode);
        int x = CX + rcos(r, t);
        int y = CY - rsin(r, t);
        digit(x, y, z, col);
    }
}

/* стереть старые цифры одного циферблата (старый метод — для внутреннего круга) */
static void erase_digits(int r, char mode, int h, int m, int s) {
    int z;
    for (z = 12; z >= 1; z--) {
        int t = fugol(h, m, s, z, mode);
        int x = CX + rcos(r, t);
        int y = CY - rsin(r, t);
        int hw = (z >= 10) ? 6 : 3;
        fillRect(x - hw, y - 5, x + hw, y + 5, BG_BAND);
    }
}

/* обновить циферблат старым методом (стереть старые цифры, нарисовать новые) */
static void redraw_face(int r, int col, char mode,
                        int oh, int om, int os,
                        int nh, int nm, int ns) {
    erase_digits(r, mode, oh, om, os);
    draw_digits(r, col, mode, nh, nm, ns);
}

/* деления на внутренней границе кольца */
static void ticks(int r_inner, int step, int c) {
    int i;
    for (i = 0; i < 360; i += step) {
        int x1 = CX + rcos(r_inner - 3, i);
        int y1 = CY - rsin(r_inner - 3, i);
        int x2 = CX + rcos(r_inner, i);
        int y2 = CY - rsin(r_inner, i);
        line(x1, y1, x2, y2, c);
    }
}

/* стрелка-треугольник на вершине циферблата */
static void arrow(int r, int c) {
    int apex = CY - (r - 11);
    int y;
    for (y = 0; y <= 4; y++)
        fillRect(CX - y, apex + y, CX + y, apex + y, c);
}

/* статичный фон: кольца, деления, стрелки */
static void draw_background(void) {
    fillCircle(CX, CY, 127, BG_BAND);
    circle(CX, CY, 127, RING_COLOR);
    fillCircle(CX, CY, 109, COLOR_BLACK);
    circle(CX, CY, 109, RING_COLOR);
    fillCircle(CX, CY,  99, BG_BAND);
    circle(CX, CY,  99, RING_COLOR);
    fillCircle(CX, CY,  81, COLOR_BLACK);
    circle(CX, CY,  81, RING_COLOR);
    fillCircle(CX, CY,  71, BG_BAND);
    circle(CX, CY,  71, RING_COLOR);
    fillCircle(CX, CY,  53, COLOR_BLACK);
    circle(CX, CY,  53, RING_COLOR);

    ticks(53, 6, TICK_COLOR);
    ticks(81, 6, TICK_COLOR);
    ticks(109, 6, TICK_COLOR);

    arrow(HOUR_RADIUS, ARROW_COLOR);
    arrow(MINUTE_RADIUS, ARROW_COLOR);
    arrow(SECOND_RADIUS, ARROW_COLOR);
}

/* ---------------- время ---------------- */

static int hours = 0;
static int minutes = 0;
static int seconds = 0;
static int day = 1;
static int month = 1;
static int year = 2027;

static volatile unsigned int frameCounter = 0;
static volatile bool running = true;

static void OnFrameEvent(void) {
    frameCounter++;
}

static void OnKeyEvent(bool Up, unsigned char key_code) {
    (void)key_code;
    if (!Up)
        running = false;
}

static int days_in_month(int m, int y) {
    if (m == 2) {
        if ((y % 4 == 0 && y % 100 != 0) || (y % 400 == 0))
            return 29;
        return 28;
    }
    if (m == 4 || m == 6 || m == 9 || m == 11)
        return 30;
    return 31;
}

/* ---------------- системное время RT-11 ---------------- */

/*
 * .GTIM — EMT 375, код 021(8):
 *   area[0] = код запроса, area[1] = адрес двух слов результата.
 * Время возвращается в тиках от полуночи: первое слово — старшее,
 * второе — младшее.
 *
 * .DATE — EMT 374, код 012(8): в R0 возвращается слово даты:
 *   биты 0..4   — год - 1972 (младшие 5 бит),
 *   биты 5..9   — день (1..31),
 *   биты 10..13 — месяц (1..12),
 *   биты 14..15 — "age" (добавка 32 года к 1972).
 *
 * Частота тиков (50/60 Гц) определяется битом CLK50$ (бит 5) в слове
 * конфигурации $CNFG1 по смещению 0300(8) от начала RMON. Адрес начала
 * RMON лежит в слове по адресу 000054(8).
 */
static void rt11_gtime(unsigned long *ticks) {
    unsigned short t[2];
    unsigned short area[2];
    register unsigned short r0 asm("r0");

    area[0] = (unsigned short)(021 << 8);
    area[1] = (unsigned short)t;
    r0 = (unsigned short)area;
    asm volatile("emt 0375" : "+r"(r0) : : "cc", "memory");

    *ticks = ((unsigned long)t[0] << 16) | (unsigned long)t[1];
}

static unsigned short rt11_date(void) {
    register unsigned short r0 asm("r0") = (unsigned short)(012 << 8);

    asm volatile("emt 0374" : "+r"(r0) : : "cc", "memory");
    return r0;
}

static unsigned int rt11_ticks_per_second(void) {
    unsigned short rmon;
    unsigned short cfg;

#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Warray-bounds"
    /* $SYPTR (000054(8)) — абсолютный адрес начала RMON */
    rmon = *(volatile unsigned short *)000054;
#pragma GCC diagnostic pop
    if (!rmon)
        return 60;
    cfg = *(volatile unsigned short *)(unsigned int)(rmon + 0300);
    return (cfg & (1 << 5)) ? 50 : 60;
}

static void init_time_from_rt11(void) {
    unsigned long ticks = 0;
    unsigned long total;
    unsigned int tps;
    unsigned short dw;
    int y, m, d;

    tps = rt11_ticks_per_second();
    rt11_gtime(&ticks);
    total = ticks / (unsigned long)tps;

    seconds = (int)(total % 60UL);
    minutes = (int)((total / 60UL) % 60UL);
    hours = (int)((total / 3600UL) % 24UL);

    dw = rt11_date();
    if (dw) {
        m = (int)((dw >> 10) & 15);
        d = (int)((dw >> 5) & 31);
        y = 1972 + (int)(((dw >> 14) & 3) * 32) + (int)(dw & 31);
        if (m >= 1 && m <= 12 && d >= 1 && d <= 31) {
            month = m;
            day = d;
            year = y;
        }
    }
}

static void advance_second(void) {
    seconds++;
    if (seconds < 60)
        return;
    seconds = 0;
    minutes++;
    if (minutes < 60)
        return;
    minutes = 0;
    hours++;
    if (hours < 24)
        return;
    hours = 0;
    day++;
    if (day <= days_in_month(month, year))
        return;
    day = 1;
    month++;
    if (month <= 12)
        return;
    month = 1;
    year++;
}

static char prev_tb[9];
static char prev_db[11];

static void format_time_text(char *tb, char *db) {
    tb[0] = '0' + hours / 10;
    tb[1] = '0' + hours % 10;
    tb[2] = ':';
    tb[3] = '0' + minutes / 10;
    tb[4] = '0' + minutes % 10;
    tb[5] = ':';
    tb[6] = '0' + seconds / 10;
    tb[7] = '0' + seconds % 10;
    tb[8] = '\0';

    db[0] = '0' + month / 10;
    db[1] = '0' + month % 10;
    db[2] = '-';
    db[3] = '0' + day / 10;
    db[4] = '0' + day % 10;
    db[5] = '-';
    db[6] = '0' + year / 1000;
    db[7] = '0' + (year / 100) % 10;
    db[8] = '0' + (year / 10) % 10;
    db[9] = '0' + year % 10;
    db[10] = '\0';
}

static void draw_time_text(void) {
    char tb[9];
    char db[11];
    int i;

    format_time_text(tb, db);

    /* стереть старый текст в центре (внутри чёрного круга) */
    fillRect(CX - 44, CY - 22, CX + 44, CY + 19, COLOR_BLACK);
    putText(tb, 288, CY - 19, TEXT_COLOR);
    putText(db, 280, CY + 1, TEXT_COLOR);

    for (i = 0; i < 9; i++)
        prev_tb[i] = tb[i];
    for (i = 0; i < 11; i++)
        prev_db[i] = db[i];
}

/* перерисовать только изменившиеся символы строки */
static void update_text_line(char *cur, char *prev, int x, int y, int len) {
    char one[2];
    int i;

    one[1] = '\0';
    for (i = 0; i < len; i++) {
        if (cur[i] == prev[i])
            continue;
        fillRect(x + i * 8, y, x + i * 8 + 7, y + 16, COLOR_BLACK);
        one[0] = cur[i];
        putText(one, x + i * 8, y, TEXT_COLOR);
        prev[i] = cur[i];
    }
}

static void update_time_text(void) {
    char tb[9];
    char db[11];

    format_time_text(tb, db);
    update_text_line(tb, prev_tb, 288, CY - 19, 8);
    update_text_line(db, prev_db, 280, CY + 1, 10);
}

static void draw_all_digits(void) {
    draw_digits(HOUR_RADIUS,   HOUR_COLOR,   'h', hours, minutes, seconds);
    draw_digits(MINUTE_RADIUS, MINUTE_COLOR, 'm', hours, minutes, seconds);
    draw_digits(SECOND_RADIUS, SECOND_COLOR, 'c', hours, minutes, seconds);
}

/* ---------------- main ---------------- */

void main(void) {
    resetScreen();

    if (!initKeyb())
        return;
    if (!initGraph())
        return;

    setOnKeyEvent(OnKeyEvent);

    init_time_from_rt11();

    clearScreen();
    draw_background();
    draw_all_digits();
    draw_time_text();

    frameCounter = 0;
    setOnFrame(OnFrameEvent);

    while (running) {
        if (frameCounter >= 50) {
            int oh, om, os;

            frameCounter -= 50;

            oh = hours;
            om = minutes;
            os = seconds;

            advance_second();

            /* Внешние кольца перерисовываем только когда их угол реально
             * изменился (часы — раз в 2 минуты, минуты — раз в 10 секунд
             * и при смене минуты), иначе они мерцают впустую. */
            if (hours * 30 + minutes / 2 != oh * 30 + om / 2)
                redraw_face(HOUR_RADIUS, HOUR_COLOR, 'h',
                            oh, om, os, hours, minutes, seconds);

            if (minutes * 6 + seconds / 10 != om * 6 + os / 10)
                redraw_face(MINUTE_RADIUS, MINUTE_COLOR, 'm',
                            oh, om, os, hours, minutes, seconds);

            redraw_face(SECOND_RADIUS, SECOND_COLOR, 'c',
                        oh, om, os, hours, minutes, seconds);

            update_time_text();
        }
    }

    setOnFrame(0);
    setOnKeyEvent(0);

    finishGraph();
    finishKeyb();

    resetScreen();
}

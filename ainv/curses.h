/*
 * Minimal curses emulation for UKNC (Elektronika MS-0511) on top of libgraph.
 *
 * The terminal is an 80x24 character grid:
 *   - 8 pixels per character horizontally (640 / 8 = 80)
 *   - 11 pixels per line vertically     (264 / 11 = 24)
 *
 * Drawing is buffered: curses primitives update an in-memory cell buffer,
 * refresh() flushes only changed cells to the UKNC screen via libgraph.
 * Input and timing are handled by the application itself (setOnKeyEvent,
 * setOnFrame), not by this compatibility layer.
 */

#ifndef CURSES_H
#define CURSES_H

#include <stdbool.h>
#include <stdarg.h>

#include "../libgraph/libgraph.h"
#include "../libkeyb/libkeyb.h"

#define COLS 80
#define LINES 24

#define TRUE 1
#define FALSE 0
#define OK 0
#define ERR (-1)
#ifndef NULL
#define NULL 0
#endif

#define stdscr 0

#define KEY_LEFT  0x101
#define KEY_RIGHT 0x102
#define KEY_UP    0x103
#define KEY_DOWN  0x104

/* libgraph.h already defines COLOR_BLACK..COLOR_WHITE (0..7). */
#define COLOR_PAIR(n) ((n) << 8)

/* ------------------------------------------------------------------ */
/* Screen buffer                                                       */
/* ------------------------------------------------------------------ */

static unsigned char cs_ch[LINES][COLS];
static unsigned char cs_col[LINES][COLS];
static signed char cs_dirty_min[LINES];
static signed char cs_dirty_max[LINES];
static int cs_y, cs_x;
static int cs_cur_color;
static unsigned char cs_pair_fg[8];
static int cs_full_clear;
static int cs_active;

static void cs_mark(int y, int x)
{
    if (y < 0 || y >= LINES || x < 0 || x >= COLS)
        return;
    if (cs_dirty_min[y] < 0 || x < cs_dirty_min[y])
        cs_dirty_min[y] = (signed char)x;
    if (cs_dirty_max[y] < x)
        cs_dirty_max[y] = (signed char)x;
}

static void cs_put(int y, int x, unsigned char ch, unsigned char col)
{
    if (y < 0 || y >= LINES || x < 0 || x >= COLS)
        return;
    cs_ch[y][x] = ch;
    cs_col[y][x] = col;
    cs_mark(y, x);
}

static void cs_clear_buffer(void)
{
    int y, x;
    for (y = 0; y < LINES; y++) {
        for (x = 0; x < COLS; x++) {
            cs_ch[y][x] = ' ';
            cs_col[y][x] = COLOR_WHITE;
        }
        cs_dirty_min[y] = -1;
        cs_dirty_max[y] = -1;
    }
    cs_y = 0;
    cs_x = 0;
    cs_cur_color = COLOR_WHITE;
}

/* ------------------------------------------------------------------ */
/* Tiny text formatting (only what the game needs)                     */
/* ------------------------------------------------------------------ */

static void cs_buf_putc(char *out, int *pos, int cap, char c)
{
    if (*pos < cap - 1) {
        out[*pos] = c;
        (*pos)++;
    }
}

static void cs_format(char *out, int cap, const char *fmt, va_list ap)
{
    int pos = 0;

    while (*fmt && pos < cap - 1) {
        char c = *fmt++;
        if (c != '%') {
            cs_buf_putc(out, &pos, cap, c);
            continue;
        }
        if (*fmt == '%') {
            cs_buf_putc(out, &pos, cap, '%');
            fmt++;
            continue;
        }

        int left = 0, zero = 0, width = 0;
        while (*fmt == '-' || *fmt == '0') {
            if (*fmt == '-') left = 1;
            else zero = 1;
            fmt++;
        }
        while (*fmt >= '0' && *fmt <= '9') {
            width = width * 10 + (*fmt - '0');
            fmt++;
        }
        while (*fmt == 'l') fmt++;

        char spec = *fmt++;
        char tmp[16];
        int len = 0;
        const char *s = tmp;
        int slen = 0;

        if (spec == 's') {
            const char *str = va_arg(ap, const char *);
            if (!str) str = "";
            while (*str)
                cs_buf_putc(out, &pos, cap, *str++);
            continue;
        } else if (spec == 'c') {
            tmp[0] = (char)va_arg(ap, int);
            slen = 1;
        } else if (spec == 'd' || spec == 'i' || spec == 'u') {
            unsigned int uv;
            if (spec == 'u') {
                uv = va_arg(ap, unsigned int);
            } else {
                int v = va_arg(ap, int);
                if (v < 0) {
                    tmp[len++] = '-';
                    uv = (unsigned int)(-(v + 1)) + 1;
                } else {
                    uv = (unsigned int)v;
                }
            }
            {
                char rev[12];
                int rn = 0;
                do {
                    rev[rn++] = (char)('0' + (uv % 10));
                    uv /= 10;
                } while (uv && rn < 12);
                while (rn > 0 && len < 15)
                    tmp[len++] = rev[--rn];
            }
            slen = len;
        } else {
            tmp[0] = spec;
            slen = 1;
        }

        int pad = width > slen ? width - slen : 0;
        if (!left) {
            while (pad-- > 0)
                cs_buf_putc(out, &pos, cap, zero ? '0' : ' ');
        }
        for (int i = 0; i < slen; i++)
            cs_buf_putc(out, &pos, cap, s[i]);
        if (left) {
            while (pad-- > 0)
                cs_buf_putc(out, &pos, cap, ' ');
        }
    }
    if (cap > 0)
        out[pos] = '\0';
}

static void cs_addch(int ch);

static void cs_vprintw_fmt(const char *fmt, va_list ap)
{
    char buf[256];
    cs_format(buf, (int)sizeof(buf), fmt, ap);
    for (char *p = buf; *p; p++)
        cs_addch((unsigned char)*p);
}

static void cs_vprintw(const char *fmt, va_list ap)
{
    /* fast path for the very common printw("%s", str) */
    if (fmt[0] == '%' && fmt[1] == 's' && fmt[2] == '\0') {
        const char *s = va_arg(ap, const char *);
        if (s) {
            while (*s)
                cs_addch((unsigned char)*s++);
        }
        return;
    }

    cs_vprintw_fmt(fmt, ap);
}

/* ------------------------------------------------------------------ */
/* Rendering                                                           */
/* ------------------------------------------------------------------ */

static void cs_draw_span(int y, int start, int end)
{
    char buf[COLS + 1];
    int x;

    if (end >= COLS)
        end = COLS - 1;

    while (start <= end && cs_ch[y][start] == ' ')
        start++;
    while (end >= start && cs_ch[y][end] == ' ')
        end--;
    if (start > end)
        return;

    x = start;
    while (x <= end) {
        unsigned char col = cs_col[y][x];
        int run_start = x;

        while (x <= end && cs_col[y][x] == col)
            x++;

        int len = x - run_start;
        for (int off = 0; off < len; ) {
            int part = len - off;
            /* putText() keeps a table for 80 pointers, last one is the
               terminator, so draw at most 79 characters per call. */
            if (part > 79)
                part = 79;
            for (int i = 0; i < part; i++)
                buf[i] = (char)cs_ch[y][run_start + off + i];
            buf[part] = '\0';
            putText(buf, (run_start + off) * 8, y * 11, col);
            off += part;
        }
    }
}

static void cs_flush_row(int y, int skip_clear)
{
    int start = cs_dirty_min[y];
    int end = cs_dirty_max[y];

    if (start < 0)
        return;

    if (skip_clear) {
        /* the screen was already cleared by clearScreen() */
        int a = start, b = end;
        while (a <= b && cs_ch[y][a] == ' ')
            a++;
        if (a > b) {
            cs_dirty_min[y] = -1;
            cs_dirty_max[y] = -1;
            return;
        }
    } else {
        /* clear only the really changed cells; putText() is transparent
           and only writes 1-bits, so old glyphs must be erased first */
        fillRect(start * 8, y * 11, (end + 1) * 8 - 1, y * 11 + 10,
                 COLOR_BLACK);
    }

    cs_draw_span(y, start, end);
    cs_dirty_min[y] = -1;
    cs_dirty_max[y] = -1;
}

static void refresh(void)
{
    int full = cs_full_clear;

    if (full) {
        clearScreen();
        cs_full_clear = 0;
    }
    for (int y = 0; y < LINES; y++) {
        if (cs_dirty_min[y] >= 0)
            cs_flush_row(y, full);
    }
}

/* ------------------------------------------------------------------ */
/* Curses API used by the game                                         */
/* ------------------------------------------------------------------ */

static void clear(void)
{
    cs_clear_buffer();
    for (int y = 0; y < LINES; y++) {
        cs_dirty_min[y] = 0;
        cs_dirty_max[y] = COLS - 1;
    }
    cs_full_clear = 1;
}

static void move(int y, int x)
{
    if (y < 0) y = 0;
    if (y >= LINES) y = LINES - 1;
    if (x < 0) x = 0;
    if (x >= COLS) x = COLS - 1;
    cs_y = y;
    cs_x = x;
}

static void cs_addch(int ch)
{
    unsigned char c;

    if (ch == '\n') {
        cs_x = 0;
        if (cs_y < LINES - 1)
            cs_y++;
        return;
    }
    if (ch == '\r') {
        cs_x = 0;
        return;
    }

    c = (ch >= 32 && ch < 127) ? (unsigned char)ch : (unsigned char)' ';
    cs_put(cs_y, cs_x, c, (unsigned char)cs_cur_color);

    if (++cs_x >= COLS) {
        cs_x = 0;
        if (cs_y < LINES - 1)
            cs_y++;
    }
}

static void addch(int ch)
{
    cs_addch(ch);
}

static void mvaddch(int y, int x, int ch)
{
    move(y, x);
    cs_addch(ch);
}

static void printw(const char *fmt, ...)
{
    va_list ap;
    va_start(ap, fmt);
    cs_vprintw(fmt, ap);
    va_end(ap);
}

static void mvprintw(int y, int x, const char *fmt, ...)
{
    va_list ap;
    move(y, x);
    va_start(ap, fmt);
    cs_vprintw(fmt, ap);
    va_end(ap);
}

static void clrtoeol(void)
{
    for (int x = cs_x; x < COLS; x++)
        cs_put(cs_y, x, ' ', COLOR_WHITE);
}

static void deleteln(void)
{
    int y, x;
    for (y = cs_y; y < LINES - 1; y++) {
        for (x = 0; x < COLS; x++) {
            cs_ch[y][x] = cs_ch[y + 1][x];
            cs_col[y][x] = cs_col[y + 1][x];
        }
        cs_dirty_min[y] = 0;
        cs_dirty_max[y] = COLS - 1;
    }
    for (x = 0; x < COLS; x++) {
        cs_ch[LINES - 1][x] = ' ';
        cs_col[LINES - 1][x] = COLOR_WHITE;
    }
    cs_dirty_min[LINES - 1] = 0;
    cs_dirty_max[LINES - 1] = COLS - 1;
}

static int has_colors(void)
{
    return 1;
}

static void start_color(void) { }
static void cbreak(void) { }
static void noecho(void) { }
static void curs_set(int n) { (void)n; }
static void keypad(int w, int b) { (void)w; (void)b; }

static void init_pair(short pair, short fg, short bg)
{
    (void)bg;
    cs_pair_fg[pair & 7] = (unsigned char)(fg & 7);
}

static void attron(int attr)
{
    int pair = (attr >> 8) & 7;
    cs_cur_color = cs_pair_fg[pair];
}

/* ------------------------------------------------------------------ */
/* Init / shutdown                                                     */
/* ------------------------------------------------------------------ */

static void initscr(void)
{
    resetScreen();
    if (!initKeyb())
        return;
    if (!initGraph())
        return;

    cs_clear_buffer();
    for (int i = 0; i < 8; i++)
        cs_pair_fg[i] = COLOR_WHITE;
    cs_pair_fg[0] = COLOR_WHITE;

    cs_full_clear = 0;
    cs_active = 1;

    clearScreen();
}

static void endwin(void)
{
    if (!cs_active)
        return;
    finishGraph();
    finishKeyb();
    resetScreen();
    cs_active = 0;
}

/* Standard helpers used by the game (no libc in freestanding build). */
static int abs(int v)
{
    return v < 0 ? -v : v;
}

#endif /* CURSES_H */

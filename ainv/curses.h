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

#include "../light_libgraph/light_libgraph.h"
#include "../libkeyb/libkeyb.h"
#include "../libppu/libppu.h"

#define COLS 80
#define LINES 24

#define TRUE 1
#define FALSE 0
#ifndef NULL
#define NULL 0
#endif

#define stdscr 0

/* libgraph.h / light_libgraph.h defines COLOR_BLACK..COLOR_WHITE (0..7). */
#define COLOR_PAIR(n) ((n) << 8)

#define CS_TEXT_BIT 8

/* ------------------------------------------------------------------ */
/* Screen buffer: character + attribute (color 0..7, text flag 8)      */
/* ------------------------------------------------------------------ */

static unsigned char cs_ch[LINES][COLS];
static unsigned char cs_attr[LINES][COLS];
static unsigned char cs_mode_text;
static signed char cs_dirty_min[LINES];
static signed char cs_dirty_max[LINES];
static int cs_y, cs_x;
static int cs_cur_color;
static unsigned char cs_pair_fg[8];
static unsigned int cs_used_colors;
static int cs_full_clear;
static int cs_active;
static int score_line_initialized;
static unsigned int cs_sprite_base[8];
static unsigned char cs_sprite_tried;

static char cs_linebuf[COLS + 1];
static char cs_fmtbuf[128];

#define SPRITE_W 8
#define SPRITE_H 11
#define SPRITE_BYTES (11 * 4)
#define FIRST_CHAR 32
#define LAST_CHAR  126

/* Only characters really used by game sprites. All other output uses
   printw_text()/putText(). */
static const char cs_sprite_chars[] =
    " !\"$%&'+,-./;@AMOVWZ\\^_abcdehimnopqrsuv{|}~";
#define NUM_SPRITE_CHARS (sizeof(cs_sprite_chars) - 1)

static unsigned char cs_char_to_sprite[128];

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
    cs_attr[y][x] = (unsigned char)((col & 7) |
                                    (cs_mode_text ? CS_TEXT_BIT : 0));
    cs_mark(y, x);
}

static void cs_clear_buffer(void)
{
    int y, x;
    for (y = 0; y < LINES; y++) {
        for (x = 0; x < COLS; x++) {
            cs_ch[y][x] = ' ';
            cs_attr[y][x] = COLOR_WHITE;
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

static void cs_format(char *out, int cap, const char *fmt, va_list ap)
{
    int pos = 0;

    while (*fmt && pos < cap - 1) {
        char c = *fmt++;
        if (c != '%') {
            out[pos++] = c;
            continue;
        }
        if (*fmt == '%') {
            out[pos++] = '%';
            fmt++;
            continue;
        }

        int width = 0;
        while (*fmt >= '0' && *fmt <= '9') {
            width = width * 10 + (*fmt - '0');
            fmt++;
        }
        char spec = *fmt++;

        if (spec == 's') {
            const char *str = va_arg(ap, const char *);
            if (!str) str = "";
            while (*str && pos < cap - 1)
                out[pos++] = *str++;
        } else if (spec == 'd') {
            int v = va_arg(ap, int);
            unsigned int uv;
            char rev[8];
            int n = 0, neg = 0, total, pad;

            if (v < 0) {
                neg = 1;
                uv = (unsigned int)(-(v + 1)) + 1;
            } else {
                uv = (unsigned int)v;
            }
            do {
                rev[n++] = (char)('0' + uv % 10);
                uv /= 10;
            } while (uv && n < 8);

            total = n + neg;
            pad = width > total ? width - total : 0;
            while (pad-- > 0 && pos < cap - 1)
                out[pos++] = ' ';
            if (neg && pos < cap - 1)
                out[pos++] = '-';
            while (n > 0 && pos < cap - 1)
                out[pos++] = rev[--n];
        } else {
            if (pos < cap - 1)
                out[pos++] = spec;
        }
    }
    if (cap > 0)
        out[pos] = '\0';
}

static void cs_addch(int ch);
static void move(int y, int x);

static void cs_vprintw_fmt(const char *fmt, va_list ap)
{
    cs_format(cs_fmtbuf, (int)sizeof(cs_fmtbuf), fmt, ap);
    for (char *p = cs_fmtbuf; *p; p++)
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

static void cs_mark_all_rows(void)
{
    for (int y = 0; y < LINES; y++) {
        cs_dirty_min[y] = 0;
        cs_dirty_max[y] = COLS - 1;
    }
    cs_full_clear = 1;
}

static int cs_build_color_sprites(unsigned char color)
{
    int i, nchars;
    unsigned int base;

    color &= 7;
    if (cs_sprite_tried & ((unsigned char)1 << color))
        return cs_sprite_base[color] != 0;
    cs_sprite_tried |= (unsigned char)1 << color;

    nchars = (int)NUM_SPRITE_CHARS;
    putText(cs_sprite_chars, 0, 0, color);

    pauseGraph(1);
    base = getmemPPU((unsigned int)nchars * SPRITE_BYTES);
    cs_sprite_base[color] = base;
    if (base) {
        for (i = 0; i < nchars; i++) {
            copySprite(0100000 + i,
                       base + (unsigned int)i * SPRITE_BYTES);
        }
    }
    pauseGraph(0);
    clearScreen();

    /* The temporary sprite-rendering text was drawn over the screen. */
    cs_mark_all_rows();
    return base != 0;
}

static void cs_vprintw_text(const char *fmt, va_list ap)
{
    int i;

    cs_format(cs_fmtbuf, (int)sizeof(cs_fmtbuf), fmt, ap);
    cs_mode_text = 1;
    for (i = 0; cs_fmtbuf[i]; i++)
        cs_addch((unsigned char)cs_fmtbuf[i]);
    cs_mode_text = 0;
}

static void printw_text(const char *fmt, ...)
{
    va_list ap;

    va_start(ap, fmt);
    cs_vprintw_text(fmt, ap);
    va_end(ap);
}

static void mvprintw_text(int y, int x, const char *fmt, ...)
{
    va_list ap;

    move(y, x);
    va_start(ap, fmt);
    cs_vprintw_text(fmt, ap);
    va_end(ap);
}

static void cs_draw_sprite_span(int y, int start, int end, int trim)
{
    char *buf = cs_linebuf;

    if (end >= COLS)
        end = COLS - 1;

    if (trim) {
        while (start <= end && cs_ch[y][start] == ' ')
            start++;
        while (end >= start && cs_ch[y][end] == ' ')
            end--;
        if (start > end)
            return;
    }

    for (int x = start; x <= end; ) {
        unsigned char c = cs_ch[y][x];
        unsigned char attr = cs_attr[y][x];
        unsigned char col = attr & 7;

        if (attr & CS_TEXT_BIT) {
            /* Pure text cells: draw the whole run with one putText(). */
            int run_start = x;
            int len;

            while (x <= end && (cs_attr[y][x] & CS_TEXT_BIT) &&
                   (cs_attr[y][x] & 7) == col)
                x++;
            len = x - run_start;
            for (int off = 0; off < len; ) {
                int part = len - off;
                if (part > 79)
                    part = 79;
                for (int i = 0; i < part; i++) {
                    unsigned char ch = cs_ch[y][run_start + off + i];
                    if (ch < FIRST_CHAR || ch > LAST_CHAR)
                        ch = ' ';
                    buf[i] = (char)ch;
                }
                buf[part] = '\0';
                putText(buf, (run_start + off) * 8, y * 11, col);
                off += part;
            }
        } else {
            unsigned int base = cs_sprite_base[col];
            unsigned char idx = 0;

            if (c >= FIRST_CHAR && c <= LAST_CHAR)
                idx = cs_char_to_sprite[c];
            if (base && idx) {
                drawSprite(x * 8, y * 11,
                           base + (unsigned int)(idx - 1) * SPRITE_BYTES);
            } else {
                char one[2];
                if (c < FIRST_CHAR || c > LAST_CHAR)
                    c = ' ';
                one[0] = (char)c;
                one[1] = '\0';
                putText(one, x * 8, y * 11, col);
            }
            x++;
        }
    }
}

static void cs_flush_row(int y, int skip_clear)
{
    int start = cs_dirty_min[y];
    int end = cs_dirty_max[y];

    if (start < 0)
        return;

    cs_draw_sprite_span(y, start, end, skip_clear);
    cs_dirty_min[y] = -1;
    cs_dirty_max[y] = -1;
}

static void refresh(void)
{
    /* Build missing color sprite sets before touching the screen. */
    for (int c = 0; c < 8; c++) {
        if ((cs_used_colors & ((unsigned int)1 << c)) &&
            !(cs_sprite_tried & ((unsigned char)1 << c)))
            cs_build_color_sprites((unsigned char)c);
    }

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
    score_line_initialized = 0;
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
    cs_used_colors |= (unsigned int)1 << (cs_cur_color & 7);
}

/* Draw one sprite character cell directly, without marking the row dirty.
   Used for high-frequency objects (aliens) that are drawn only when their
   cells actually change. */
static void curses_put_cell(int y, int x, unsigned char c)
{
    unsigned char attr = (unsigned char)(cs_cur_color & 7);
    unsigned char idx;
    unsigned int base;

    if (y < 0 || y >= LINES || x < 0 || x >= COLS)
        return;
    if (c < FIRST_CHAR || c > LAST_CHAR)
        c = ' ';
    if (cs_ch[y][x] == c && cs_attr[y][x] == attr)
        return;

    cs_ch[y][x] = c;
    cs_attr[y][x] = attr;
    cs_used_colors |= (unsigned int)1 << attr;

    idx = cs_char_to_sprite[c];
    base = cs_sprite_base[attr];
    if (base && idx) {
        drawSprite(x * 8, y * 11,
                   base + (unsigned int)(idx - 1) * SPRITE_BYTES);
    } else {
        char one[2];
        one[0] = (char)c;
        one[1] = '\0';
        putText(one, x * 8, y * 11, attr);
    }
}

/* ------------------------------------------------------------------ */
/* Init / shutdown                                                     */
/* ------------------------------------------------------------------ */

static void initscr(void)
{
    int i;

    resetScreen();
    if (!initKeyb())
        return;
    if (!initGraph())
        return;

    for (i = 0; cs_sprite_chars[i]; i++)
        cs_char_to_sprite[(unsigned char)cs_sprite_chars[i]] =
            (unsigned char)(i + 1);

    cs_clear_buffer();
    for (i = 0; i < 8; i++)
        cs_pair_fg[i] = COLOR_WHITE;

    /* Preload sprite sets for all game colors. */
    cs_used_colors =
        ((unsigned int)1 << (COLOR_GREEN & 7)) |
        ((unsigned int)1 << (COLOR_RED & 7)) |
        ((unsigned int)1 << (COLOR_YELLOW & 7)) |
        ((unsigned int)1 << (COLOR_WHITE & 7));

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
    for (int i = 0; i < 8; i++) {
        if (cs_sprite_base[i]) {
            freememPPU(cs_sprite_base[i]);
            cs_sprite_base[i] = 0;
        }
    }
    cs_sprite_tried = 0;
    resetScreen();
    cs_active = 0;
}

/* Standard helpers used by the game (no libc in freestanding build). */
static int abs(int v)
{
    return v < 0 ? -v : v;
}

#endif /* CURSES_H */

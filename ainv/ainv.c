/**
 * ascii invaders - A curses clone of the classic video game Space Invaders
 * (c) 2001 Thomas Munro
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA
 *
 * https://github.com/macdice/ascii-invaders
 * Thomas Munro <thomas.munro@gmail.com>
 *
 * $Id: invaders.c,v 1.20 2002/07/21 21:52:13 munro Exp $
 */

#include "invaders.h"
#include "curses.h"
#include "../common/random.h"

static const Sprite sprites[][2][2] = {
  [ALIEN30] = {
    [ASCII] = {
      {
        {
          " {@@} ",
          " /\"\"\\ ",
          "      "
        }
      },
      {
        {
          " {@@} ",
          "  \\/  ",
          "      "
        }
      }
    },
      },
  [ALIEN20] = {
    [ASCII] = {
      {
        {
          " dOOb ",
          " ^/\\^ ",
          "      "
        }
      },
      {
        {
          " dOOb ",
          " ~||~ ",
          "      "
        }
      }
    },
      },
  [ALIEN10] = {
    [ASCII] = {
      {
        {
          " /MM\\ ",
          " |~~| ",
          "      "
        }
      },
      {
        {
          " /MM\\ ",
          " \\~~/ ",
          "       "
        }
      }
    },
      },
  [MA] = {
    [ASCII] = {
      {
        {
          "_/MMM\\_",
          "qWAVAWp"
        }
      }
    },
      },
  [GUNNER] = {
    [ASCII] = {
      {
        {
          "  mAm  ",
          " MAZAM "
        }
      }
    },
      },
  [GUNNER_EXPLODE] = {
    [ASCII] = {
      {
        {
          " ,' %  ",
          " ;&+,! "
        }
      },
      {
        {
          " -,+$! ",
          " +  ^~ "
        }
      }
    },
      },
  [ALIEN_EXPLODE] = {
    [ASCII] = {
      {
        {
          " \\||/ ",
          " /||\\ ",
          "       "
        }
      }
    },
      },
  [SHELTER] = {
    [ASCII] = {
      {
        {
          "/MMMMM\\",
          "MMMMMMM",
          "MMM MMM"
        }
      }
    },
      }
};

const char *alienBlank =  "      ";

const char *bombAnim =   "\\|/-";

static int ctype = ASCII;

// We have to use global variables becase our main loop is driven by
// an alarm signal - so we put them into tidy structures.
// TODO!  Define the structs, but declare the game state objects on
// the stack of main.  Down with globalisation!

struct {
    int score;
    int lives;
    int state;
    int screenCols;         // screen columns
    int screenRows;         // screen rows
    int timer;              // timer used to switch between game states
} game;

struct {
    int rows, cols;         // how many rows and columns of aliens are there?
    int x, y;               // alien position
    int *table;             // the table of aliens
    // which rows and columns have been cleared?
    int emptyLeft, emptyRight, emptyTop, emptyBottom;
    int direction;
    int paintRow;           // cursor for repainting row by row
    int paintWait;          // counter for repainting row by row
    int sideAnim;           // staggered sideways movement
    int count;              // how many aliens are left?
    int anim;               // used for wiggling
    struct Bomb *headBomb;  // linked list of bombs
} aliens;

#define MAX_MISSILES 2

typedef struct {
    int x;                  // x position
    int y;                  // y position
} Missile;

struct {
    int x;                  // x position
    int move;               // buffered moves
    int explodeTimer;       // timer used when gunner explodes
    Missile missile[MAX_MISSILES];
    char *shields;          // pointer to shield table
} gun;

struct {
    int x;                  // x position
    int pointsTimer;        // how long to leave the points on the screen
} ma;

#define MAX_BOMBS 32
static int alienTableBuf[(COLS / ALIEN_WIDTH) * (LINES / ALIEN_HEIGHT)];
static char shieldsBuf[COLS * SHELTER_HEIGHT];
static struct Bomb bombPool[MAX_BOMBS];
static unsigned char bombUsed[MAX_BOMBS];

/* UKNC keyboard scancodes (octal in documentation), see
   chibiakumas.com/pdp11/uknc.php and libkeyb.h */
#define SC_AR2   006   /* Esc */
#define SC_J     027   /* Latin J */
#define SC_K     052   /* Latin K */
#define SC_Q     067   /* Latin Q */
#define SC_SPACE 0113  /* Space */
#define SC_LEFT  0116  /* Left arrow */
#define SC_RIGHT 0133  /* Right arrow */

static volatile unsigned char pendingTicks;
static volatile unsigned char pendingSpace;
static volatile unsigned char quitRequested;
static volatile unsigned char spaceHeld;
static volatile unsigned char heldLeft;
static volatile unsigned char heldRight;
static unsigned char timerAcc;

static void OnFrameEvent(void)
{
    timerAcc = (unsigned char)(timerAcc + FPS);
    if (timerAcc >= 50) {
        timerAcc = (unsigned char)(timerAcc - 50);
        pendingTicks++;
    }
}

static void OnKeyEvent(bool Up, unsigned char code)
{
    unsigned char low = code & 0x0F;

    if (Up) {
        /* key release carries only the low 4 bits of the scancode */
        if (low == (SC_J & 0x0F) || low == (SC_LEFT & 0x0F))
            heldLeft = 0;
        if (low == (SC_K & 0x0F) || low == (SC_RIGHT & 0x0F))
            heldRight = 0;
        if (low == (SC_SPACE & 0x0F))
            spaceHeld = 0;
        return;
    }

    switch (code) {
    case SC_AR2:
    case SC_Q:
        quitRequested = 1;
        break;
    case SC_J:
    case SC_LEFT:
        heldLeft = 1;
        heldRight = 0;
        break;
    case SC_K:
    case SC_RIGHT:
        heldRight = 1;
        heldLeft = 0;
        break;
    case SC_SPACE:
        if (!spaceHeld) {
            spaceHeld = 1;
            pendingSpace = 1;
        }
        break;
    }
}

void paintShelters();
void resetAliens();
void resetShields();
void initGame();
void cleanUp();
void handleTimer(int signal);
void paintAlienRow(int row, int clean);
void paintGunner();
void paintIntro();
void paintExplodingAlien(int y, int x);
void removeAlien(int y, int x);
void paintScore();
void trimAliens();
void addBomb(int x, int y);
int removeBomb(struct Bomb *b);
void freeBombs();
void moveAliensDown();

int main(void) {

    // set up curses library
    initscr();
    random_init((unsigned long)getFrameCount() + 0x9E37UL);
    cbreak();
    noecho();
#ifdef USE_COLORS
    curs_set(0); // hide cursor
#endif
#ifdef USE_KEYS
    keypad(stdscr, TRUE);
#endif
#ifdef USE_COLORS
    if (has_colors()) {
        start_color();
        init_pair(0, COLOR_BLACK, COLOR_BLACK);
        init_pair(1, COLOR_GREEN, COLOR_BLACK);
        init_pair(2, COLOR_RED, COLOR_BLACK);
        init_pair(3, COLOR_CYAN, COLOR_BLACK);
        init_pair(4, COLOR_WHITE, COLOR_BLACK);
        init_pair(5, COLOR_MAGENTA, COLOR_BLACK);
        init_pair(6, COLOR_BLUE, COLOR_BLACK);
        init_pair(7, COLOR_YELLOW, COLOR_BLACK);
    }
#endif
    game.screenCols = COLS;


    initGame();
    paintIntro();
    refresh();
    game.state = STATE_INTRO;

    // keys and frame timer are handled by callbacks in this file
    setOnKeyEvent(OnKeyEvent);
    setOnFrame(OnFrameEvent);

    while (!quitRequested) {
        if (pendingSpace) {
            pendingSpace = 0;
            if (game.state == STATE_INTRO) {
                game.lives = 3;
                game.score = 0;
                game.state = STATE_PLAY;
                resetShields();

                resetAliens();
                game.timer = 0;
                clear();
                paintShelters();
                refresh();
            } else if (game.state == STATE_PLAY
                    && game.timer > GUNNER_ENTRANCE) {
                int slot;
                for (slot = 0; slot < MAX_MISSILES; slot++) {
                    if (gun.missile[slot].y == 0) {
                        gun.missile[slot].x = gun.x;
                        gun.missile[slot].y = LINES - GUNNER_HEIGHT - 1;
                        break;
                    }
                }
            }
        }

        if (pendingTicks) {
            pendingTicks--;
            handleTimer(0);
        }
    }

    cleanUp();
    return 0;
}

void paintShelters() {
    int n, y, x;

#ifdef USE_COLORS
    if (has_colors()) attron(COLOR_PAIR(1));
#endif
    n = 0;
    for (y = 0; y < SHELTER_HEIGHT; y++) {
        move(LINES - 1 - SHELTER_HEIGHT - GUNNER_HEIGHT + y, 0);
        for (x = 0; x < game.screenCols; x++) {
            addch(gun.shields[n++]);
        }
    }
}

/**
 * Handle timer signal.  This is the logic that moves all the sprites
 * around the screen.
 */
void handleTimer(int signal) {
    // TODO!  This should take a pointer to the game state, which points
    // to object on the stack of main, instead of accessing evil
    // global variables.
    int x;
    struct Bomb *b;

    // check which state the game is in
    if (game.state == STATE_INTRO) {
        // intro anim
        return;
    } else if (game.state == STATE_WAIT) {
        if (game.timer++ == 10) {
            game.state = STATE_PLAY;
            paintScore();
            refresh();
        }
        return;
    } else if (game.state == STATE_GAMEOVER) {
        if (game.timer++ == 40) {
            game.state = STATE_INTRO;
            paintIntro();
            refresh();
        }
        // game over anim
        return;
    } else if (game.state == STATE_EXPLODE) {
        // explode anim
        if (gun.explodeTimer++ % 4 == 0) {
            paintGunner();
        }
        if (gun.explodeTimer == 40) {
            if (game.lives-- == 0) {
                // game over
                game.state = STATE_GAMEOVER;
                game.timer = 0;
                mvprintw(LINES / 2, (COLS / 2) - 5, "GAME OVER");
                refresh();
                return;
            } else {
                // start next life
                // if the aliens have reached the shields
                // then move them back up to the top of the screen
                int lastLine = aliens.y + (ALIEN_HEIGHT * aliens.emptyBottom) - 1;
                int shieldTop = LINES - GUNNER_HEIGHT - SHELTER_HEIGHT - 1;
                if (lastLine >= shieldTop) aliens.y = 0;

                game.timer = 0;
                game.state = STATE_WAIT;
                ma.x = 0;   // just in case she was there at the time
                freeBombs();    // get rid of any bombs
                clear();
                paintShelters();
                refresh();
                aliens.paintRow = aliens.rows;
                return;
            }
        }
    }

    // otherwise handle game play...
    game.timer++;
   
    if (game.timer == GUNNER_ENTRANCE && game.state == STATE_PLAY) {
        paintGunner();
    }

    // decide if it's time to send on ma
    if (game.timer % MA_ENTRANCE == MA_ENTRANCE - 1 && aliens.y > 5) {
        ma.x = COLS - ALIEN_WIDTH - 1;
    }

    // if ma is currently on, display
    if (ma.x > 0) {
        int i;
        
#ifdef USE_COLORS
        if (has_colors()) attron(COLOR_PAIR(2));
#endif
        if (ma.pointsTimer != 0) {
            // ma has been shot and is now just showing points
            if (ma.pointsTimer++ == 20) {
                mvprintw(2, ma.x, "%s", alienBlank);
                ma.pointsTimer = 0;
                ma.x = 0;
            }
        } else {
            // ma is grooving across the top of the screen
            ma.x--;
            for (i = 0; i < MA_HEIGHT; i++)
                mvprintw(2 + i, ma.x, "%s ", sprites[MA][ctype][0].lines[i]);
            // if we have reach the edge then remove ma
            if (ma.x == 0) {
                for (i = 0; i < MA_HEIGHT; i++)
                    mvprintw(2 + i, ma.x, "%s ", alienBlank);
            }
        }
    }

    // drop bombs
    if (game.timer > GUNNER_ENTRANCE) {
        for (x = aliens.emptyLeft; x < aliens.emptyRight; x++) {
            int y;
            // find the first alien from the bottom
            for (y = aliens.emptyBottom - 1; y >= 0; y--) {
                if (aliens.table[(aliens.cols * y) + x] > ALIEN_EMPTY) {
                    /* ~1/50 without expensive 32-bit modulo:
                       1311 / 65536 = 0.020004 */
                    if (((unsigned int)random_u32() & 0xFFFF) < 1311) {
                        addBomb(aliens.x + (x * ALIEN_WIDTH) + (ALIEN_WIDTH / 2), 
                            aliens.y + (y * ALIEN_HEIGHT) + ALIEN_HEIGHT - 1);
                    }
                    break;
                }
            }
        }
    }

    // handle gunner movements
    if (game.state == STATE_PLAY && game.timer > GUNNER_ENTRANCE) {
        if (heldLeft)
            gun.move = -2;
        if (heldRight)
            gun.move = 2;
        if (gun.move < 0 && gun.x > GUNNER_WIDTH / 2) {
            gun.move++;
            gun.x--;
            paintGunner();
        }
        if (gun.move > 0 && gun.x < COLS - (GUNNER_WIDTH / 2)) {
            gun.move--;
            gun.x++;
            paintGunner();
        }
    }

    // handle alien movements
    if (--aliens.paintWait <= 0) {
        // time to repaint one row of aliens (speeds up as you shoot aliens)
        aliens.paintWait = (PAINT_WAIT * aliens.count)
            / (aliens.cols * aliens.rows);
        aliens.paintRow--;
        paintAlienRow(aliens.paintRow, 0);
        if (aliens.paintRow <= aliens.emptyTop) {
            // time to move the block of aliens
            aliens.paintRow = aliens.emptyBottom;               // reset counter
            aliens.anim = (aliens.anim ? 0 : 1);    // wiggle
            if (aliens.direction == -1) {
                if (--aliens.x + (aliens.emptyLeft * ALIEN_WIDTH) == 0) {
                    // change direction, clear top line, shuffle down
                    aliens.direction = 1;
                    move(aliens.y, 0);
                    clrtoeol();
                    moveAliensDown();
                }
            } else if (aliens.direction == 1) {
                if (++aliens.x + (aliens.emptyRight * ALIEN_WIDTH) == COLS) {
                    // change direction, clear top line, shuffle down
                    aliens.direction = -1;
                    move(aliens.y, 0);
                    clrtoeol();
                    moveAliensDown();
                }
            }
            paintScore();
/*
            // see if the aliens have hit the bottom
            if (game.state == STATE_PLAY
                    && aliens.y + (ALIEN_HEIGHT * 
                            (aliens.rows - aliens.emptyBottom)) 
                    > LINES - 1 - GUNNER_HEIGHT - SHELTER_HEIGHT) {
                game.state = STATE_EXPLODE;
                gun.explodeTimer = 0;
            }
*/
        }
    }

#ifdef USE_COLORS
    // use white for missiles and bombs
    if (has_colors()) attron(COLOR_PAIR(4));
#endif

    // handle bomb movements
    for (b = aliens.headBomb; b != NULL; ) {
        struct Bomb *next = b->next;
        move(b->y, b->x);
        addch(' ');
        if (++(b->y) < LINES) {
            int hitMissile = -1;
            int mi;
            for (mi = 0; mi < MAX_MISSILES; mi++) {
                if (gun.missile[mi].y != 0
                        && abs(b->x - gun.missile[mi].x) < 2
                        && abs(b->y - gun.missile[mi].y) < 2) {
                    hitMissile = mi;
                    break;
                }
            }
            if (hitMissile >= 0) {
                // collision with missile
                removeBomb(b);
                move(gun.missile[hitMissile].y, gun.missile[hitMissile].x);
                addch(' ');
                gun.missile[hitMissile].y = 0;
            } else if (game.state == STATE_PLAY
                    && game.timer > GUNNER_ENTRANCE
                    && b->y >= LINES - GUNNER_HEIGHT
                    && b->x > (gun.x - (GUNNER_WIDTH / 2))
                    && b->x < (gun.x + (GUNNER_WIDTH / 2))) {
                // collision with gunner
                removeBomb(b);
#ifndef BULLET_PROOF
                game.state = STATE_EXPLODE;
                gun.explodeTimer = 0;
#endif
            } else if (b->y < LINES - 1 - GUNNER_HEIGHT 
                && b->y >= LINES - 1 - GUNNER_HEIGHT - SHELTER_HEIGHT
                && gun.shields[((b->y - (LINES - 1 - GUNNER_HEIGHT - SHELTER_HEIGHT))
                    * game.screenCols) + b->x] != ' ') {
                // collision with shield
                gun.shields[((b->y - (LINES - 1 - GUNNER_HEIGHT 
                                - SHELTER_HEIGHT))
                    * game.screenCols) + b->x] = ' ';
                mvaddch(b->y, b->x, ' ');
                removeBomb(b);
            } else {
                // advance bomb
                move(b->y, b->x);
                addch(bombAnim[b->anim++]);
                if (b->anim == BOMB_ANIM_SIZE) {
                    b->anim = 0;
                }
            }
        } else {
            removeBomb(b);
        }
            
        b = next;
    }

    // handle missile movements
    for (int mi = 0; mi < MAX_MISSILES; mi++) {
        Missile *m = &gun.missile[mi];

        if (m->y == 0)
            continue;

        move(m->y, m->x);
        addch(' ');
        if ((m->y -= 2) > 0) {
            move(m->y, m->x);
            addch('!');
        } else {
            m->y = 0;
        }

        // test for collision with shield
        if (m->y < LINES - 1 - GUNNER_HEIGHT 
                && m->y >= LINES - 1 - GUNNER_HEIGHT 
                - SHELTER_HEIGHT) {
            if (gun.shields[((m->y - (LINES - 1 - GUNNER_HEIGHT 
                    - SHELTER_HEIGHT))
                    * game.screenCols) + m->x] != ' ') {
                gun.shields[((m->y - (LINES - 1 - GUNNER_HEIGHT 
                    - SHELTER_HEIGHT))
                    * game.screenCols) + m->x] = ' ';

                mvaddch(m->y, m->x, ' ');
                m->y = 0;
            }
        }

        // test for collision with aliens
        else if (m->x >= aliens.x && m->x < aliens.x 
                + (ALIEN_WIDTH * aliens.cols)
            && m->y < aliens.y + ALIEN_HEIGHT * aliens.rows && 
                m->y >= aliens.y) {
            int alien;
            int x = m->x - aliens.x;
            int y = m->y - aliens.y;
            if (x % ALIEN_WIDTH != 0 && x % ALIEN_WIDTH != ALIEN_WIDTH -1) {
                // it didn't sneak between two aliens
                x /= ALIEN_WIDTH;
                y /= ALIEN_HEIGHT;
                alien = aliens.table[(y * aliens.cols) + x];
                if (alien > ALIEN_EMPTY) {
                    game.score += alien * 10;
                    paintExplodingAlien(y, x);
                    paintScore();
                    m->y = 0;   // no more missile
                    aliens.table[(y * aliens.cols) + x] = ALIEN_EXPLODE1;
                    if (--aliens.count == 0) {
                        resetAliens();
                        game.timer = 0;
                        clear();
                        paintShelters();
                    }
                    trimAliens();
                }
            }
        }

        // test for collection with ma
        else if (ma.x != 0
                && m->y <= 2 + MA_HEIGHT 
                && m->x >= ma.x 
                && m->x <= ma.x + ALIEN_WIDTH) {
            // chose a 'random' number of points, either 50, 100 or 150
            int points = random_range(1, 3) * 50;
            int i;
            game.score += points;
            // remove ma
            for (i = 0; i < MA_HEIGHT; i++)
                mvprintw(2 + i, ma.x, "%s ", alienBlank);
            // draw the number of points
            mvprintw(2, ma.x, "  %d", points);
            ma.pointsTimer = 1;
            paintScore();
        }
    }

    refresh();
}

/**
 * Move aliens down one row.
 */
void moveAliensDown() {
    // figure out which screen row the bottom alien is one
    // and if it's over the sheilds then clear the line of
    // the shields or at the bottom of the screen
    int lastLine = ++aliens.y + (ALIEN_HEIGHT * aliens.emptyBottom) - 1;
    int topShield = LINES - GUNNER_HEIGHT - SHELTER_HEIGHT - 1;
    int gunnerTop = LINES - GUNNER_HEIGHT - 1;

    if (lastLine >= topShield && lastLine < topShield + SHELTER_HEIGHT) {
        // clear the shield line
        int i = (lastLine - topShield) * game.screenCols;
        int j;
        for (j = 0; j < game.screenCols; j++) {
            gun.shields[i + j] = ' ';   // DEBUG
        }
        paintShelters();
    }
    if (lastLine == gunnerTop) {
        // blow up gunner if not already blowing up
        if (game.state != STATE_EXPLODE) {
            game.state = STATE_EXPLODE;
            gun.explodeTimer = 0;
        }
    }
}

/**
 * Adjusts the size of the block of aliens for left and right (the bottom
 * adjustment is made by the alien drawing code).
 */
void trimAliens() {
    // update empty line pointers
    int found = 0;
    for (;;) {
        int i;
        for (i = 0; i < aliens.rows; i++) {
            if (aliens.table[(i * aliens.cols) + aliens.emptyLeft] 
                    != ALIEN_EMPTY) {
                found = 1;
                break;
            }
        }
        if (found) break;
        else aliens.emptyLeft++;
    } 

    found = 0;
    for (;;) {
        int i;
        for (i = 0; i < aliens.rows; i++) {
            if (aliens.table[(i * aliens.cols) + aliens.emptyRight - 1] 
                    != ALIEN_EMPTY) {
                found = 1;
                break;
            }
        }
        if (found) break;
        else aliens.emptyRight--;
    }

    found = 0;
    for (;;) {
        int i;
        for (i = 0; i < aliens.cols; i++) {
            if (aliens.table[((aliens.emptyBottom - 1) * aliens.cols) + i] 
                    != ALIEN_EMPTY) {
                found = 1;
                break;
            }
        }
        if (found) break;
        else aliens.emptyBottom--;
    }
}

/**
 * Ends and tidies up.
 */
void cleanUp() {
    setOnKeyEvent(0);
    setOnFrame(0);
    freeBombs();
    endwin();
}

void paintGunner() {
    int i;
#ifdef USE_COLORS
    if (has_colors()) attron(COLOR_PAIR(1));
#endif
    for (i = 0; i < GUNNER_HEIGHT; i++) {
        move(LINES - GUNNER_HEIGHT + i, gun.x - (GUNNER_WIDTH / 2));
        if (game.state == STATE_PLAY) {
            printw("%s", sprites[GUNNER][ctype][0].lines[i]);
        } else if (game.state == STATE_EXPLODE) {
          printw("%s", sprites[GUNNER_EXPLODE][ctype][(game.timer / 4) % 2].lines[i]);
        }
    }
}

void paintExplodingAlien(int y, int x) {
    int i;
    for (i = 0; i < ALIEN_HEIGHT; i++) {
        move((y * ALIEN_HEIGHT) + aliens.y + i, (x * ALIEN_WIDTH) + aliens.x
            + (y > aliens.paintRow ? aliens.direction : 0));    
                // adjustment because of
                // alien drawing technique
        printw("%s", sprites[ALIEN_EXPLODE][ctype][0].lines[i]);
    }
}

void removeAlien(int y, int x) {
    int i;
    for (i = 0; i < ALIEN_HEIGHT; i++) {
        move((y * ALIEN_HEIGHT) + aliens.y + i, (x * ALIEN_WIDTH) + aliens.x);
        printw("%s", alienBlank);
    }
}

void paintScore() {
#ifdef USE_COLORS
    if (has_colors()) attron(COLOR_PAIR(4));
#endif
    if (aliens.y > 0) {
        /* The static part of the line is drawn once; clear() resets
           score_line_initialized. Number fields are at fixed columns:
           score at 23, lives at 45. */
        if (!score_line_initialized) {
            move(0, 0);
            printw_text("Ascii-Invaders  Score:      Lives remaining:  ");
            score_line_initialized = 1;
        }

        move(0, 23);
        printw("%3d", game.score);

        move(0, 45);
        printw("%d", game.lives);
    }
}

/**
 * Paints a row of aliens (but doesn't call refresh).
 * @param row which row of aliens to draw
 * @param clean whether to paint the line above this row of aliens white
 */
void paintAlienRow(int row, int clean) {
    int x, i;

    if (clean) {
        move((row * ALIEN_HEIGHT) + aliens.y - 1, 0);
        deleteln();
    }
    // draw the alien space ships
#ifdef USE_COLORS
    if (has_colors()) attron(COLOR_PAIR(4));
#endif
    // this is a slight kludge - occasionally bits of explosion were left
    // behind when the aliens were moving and exploding at the same time, so:
    // if we are not right against the left or right of the screen,
    // we delete the column immediately before and after each line
    if (aliens.x > 0) {
        for (i = 0; i < ALIEN_HEIGHT; i++) {
            move((row * ALIEN_HEIGHT) + aliens.y + i,
                    (aliens.emptyLeft * ALIEN_WIDTH) + aliens.x - 1);
            addch(' ');
        }
    }
    if (aliens.x + (ALIEN_WIDTH * aliens.emptyRight) < game.screenCols) {
        for (i = 0; i < ALIEN_HEIGHT; i++) {
            move((row * ALIEN_HEIGHT) + aliens.y + i,
                    (aliens.emptyRight * ALIEN_WIDTH) + aliens.x);
            addch(' ');
        }
    }

    // draw the aliens
    for (x = aliens.emptyLeft; x < aliens.emptyRight; x++) {
        int alien = aliens.table[(row * aliens.cols) + x];
        for (i = 0; i < ALIEN_HEIGHT; i++) {
            move((row * ALIEN_HEIGHT) + aliens.y + i, 
                    (x * ALIEN_WIDTH) + aliens.x);
            switch (alien) {
                case ALIEN10:
                case ALIEN20:
                case ALIEN30:
                    printw("%s", sprites[alien][ctype][aliens.anim].lines[i]);
                    break;
                case ALIEN_EXPLODE1:
                    //printw("%s", alienExplode[i]);
                    // do nothing, to leave the explosion on the screen
                    break;
                case ALIEN_EXPLODE2:
                case ALIEN_EMPTY:
                    // wipe out
                    printw("%s", alienBlank);
            }
        }
        // if the alien is exploding then advance its explosion state
        if (alien == ALIEN_EXPLODE1) {
            aliens.table[(row * aliens.cols) + x] = ALIEN_EXPLODE2;
        } else if (alien == ALIEN_EXPLODE2) {
            aliens.table[(row * aliens.cols) + x] = ALIEN_EMPTY;
            trimAliens();
        }
    }
}

void initGame() {

    // how many aliens?
    aliens.cols = (COLS / ALIEN_WIDTH) - 4;
    aliens.rows = (LINES / ALIEN_HEIGHT) - 4;
    aliens.table = alienTableBuf;
    gun.shields = shieldsBuf;
    freeBombs();
}

void paintIntro() {
    clear();

#ifdef USE_COLORS
    if (has_colors()) attron(COLOR_PAIR(4));
#endif
    mvprintw(2, (COLS / 2) - 30, "                _ _   _                     _               ");
    mvprintw(3, (COLS / 2) - 30, "  __ _ ___  ___(_|_) (_)_ ____   ____ _  __| | ___ _ __ ___ ");
    mvprintw(4, (COLS / 2) - 30, " / _` / __|/ __| | | | | '_ \\ \\ / / _` |/ _` |/ _ \\ '__/ __|");
    mvprintw(5, (COLS / 2) - 30, "| (_| \\__ \\ (__| | | | | | | \\ V / (_| | (_| |  __/ |  \\__ \\");
    mvprintw(6, (COLS / 2) - 30, " \\__,_|___/\\___|_|_| |_|_| |_|\\_/ \\__,_|\\__,_|\\___|_|  |___/");


#ifdef USE_COLORS
    if (has_colors()) attron(COLOR_PAIR(2));
#endif
    mvprintw( 9, (COLS / 2) - 9, sprites[MA][ctype][0].lines[0]);
    mvprintw(10, (COLS / 2) - 9, sprites[MA][ctype][0].lines[1]);
#ifdef USE_COLORS
    if (has_colors()) attron(COLOR_PAIR(4));
#endif
    mvprintw( 9, (COLS / 2), "= ?  points");

    mvprintw(12, (COLS / 2) - 8, sprites[ALIEN30][ctype][0].lines[0]);
    mvprintw(13, (COLS / 2) - 8, sprites[ALIEN30][ctype][0].lines[1]);
    mvprintw(12, (COLS / 2), "= 30 points");

    mvprintw(15, (COLS / 2) - 8, sprites[ALIEN20][ctype][0].lines[0]);
    mvprintw(16, (COLS / 2) - 8, sprites[ALIEN20][ctype][0].lines[1]);
    mvprintw(15, (COLS / 2), "= 20 points");

    mvprintw(18, (COLS / 2) - 8, sprites[ALIEN10][ctype][0].lines[0]);
    mvprintw(19, (COLS / 2) - 8, sprites[ALIEN10][ctype][0].lines[1]);
    mvprintw(18, (COLS / 2), "= 10 points");

#ifdef USE_COLORS
    if (has_colors()) attron(COLOR_PAIR(1));
#endif
    mvprintw(LINES - 1, (COLS - 41) / 2, "https://github.com/macdice/ascii-invaders");
}

void resetAliens() {
    int x, y = 0;

    // we make one row of alien30s...
    for (x = 0; x < aliens.cols; x++)
        aliens.table[x] = ALIEN30;

    // next we fill half of the remaining rows with alien20s...
    while (++y < (aliens.rows / 2))
        for (x = 0; x < aliens.cols; x++)
            aliens.table[(y * aliens.cols) + x] = ALIEN20;

    // next we stick in some alien10s...
    do
        for (x = 0; x < aliens.cols; x++)
            aliens.table[(y * aliens.cols) + x] = ALIEN10;
    while (++y < aliens.rows);

    aliens.emptyLeft = aliens.emptyTop = 0;
    aliens.emptyRight = aliens.cols;
    aliens.emptyBottom = aliens.rows;

    aliens.x = aliens.y = 0;
    aliens.direction = 1;
    aliens.paintWait = PAINT_WAIT;
    aliens.paintRow = aliens.rows;
    aliens.count = aliens.cols * aliens.rows;
    freeBombs();

    ma.x = 0;

    gun.x = COLS / 2;
    for (x = 0; x < MAX_MISSILES; x++) {
        gun.missile[x].x = 0;
        gun.missile[x].y = 0;
    }
}

/**
 * Sets up the shields.
 */
void resetShields() {
    int x, y;
    for (y = 0; y < SHELTER_HEIGHT * game.screenCols; gun.shields[y++] = ' ');
    for (x = 0; x < game.screenCols - 10; x += 10) {
        for (y = 0; y < SHELTER_HEIGHT; y++) {
            int i = 0;
            const Sprite *sprite = &sprites[SHELTER][ctype][0];
            while (sprite->lines[y][i] != 0) {
                gun.shields[(y * game.screenCols) + x + i] = sprite->lines[y][i];
                i++;
            }
        }
    }
}

/**
 * Add a bomb to the linked list of bombs.
 * @param x the x coordinate
 * @param y the y coordinate
 */
void addBomb(int x, int y) {
    struct Bomb *b = 0;
    int i;

    for (i = 0; i < MAX_BOMBS; i++) {
        if (!bombUsed[i]) {
            bombUsed[i] = 1;
            b = &bombPool[i];
            break;
        }
    }
    if (b == 0)
        return;

    b->x = x;
    b->y = y;
    b->anim = 0;
    b->next = aliens.headBomb;
    aliens.headBomb = b;
}

static void releaseBomb(struct Bomb *b)
{
    int i = (int)(b - bombPool);
    if (i >= 0 && i < MAX_BOMBS)
        bombUsed[i] = 0;
}

/**
 * Remove a bomb from the linked list of bombs.
 * @param b bomb pointer
 * @return whether the bomb was found
 */
int removeBomb(struct Bomb *b) {
    struct Bomb *this;
    struct Bomb *last;

    // see if it's illegal to search
    if (b == NULL || aliens.headBomb == NULL)
        return 0;

    // see if it's the first one
    if (aliens.headBomb == b) {
        aliens.headBomb = b->next;
        releaseBomb(b);
        return 1;
    }

    // no, look for it in the list
    for (this = aliens.headBomb, last = NULL; 
            this != NULL;
            last = this, this = this->next) {

        if (this == b) {
            last->next = this->next;
            releaseBomb(this);
            return 1;
        }
    }

    // couldn't find it
    return 0;
}

/**
 * Free all alien bombs.
 */
void freeBombs() {
    while (aliens.headBomb)
        removeBomb(aliens.headBomb);
}

/* mode: C; indent-tabs-mode: nil; tab-width: 4 */

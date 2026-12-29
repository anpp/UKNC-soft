/*
 * spline.c — сплайн через точки, расставленные мышью.
 *
 * Логика перенесена из spline/SPLINVGA.PAS (Turbo Pascal, VGA 640x480):
 *   - координатная сетка с центром в экране и осями;
 *   - точки ставятся ЛКМ с привязкой к ближайшему узлу сетки,
 *     дубликаты по X отбрасываются, на узле рисуется маркер "+";
 *   - по команде строится кубический сплайн (естественные условия,
 *     трёхдиагональная матрица, метод прогонки — как в процедуре compute);
 *   - узлы сортируются по X пузырьком, как в оригинале.
 *
 * Отличия от оригинала (адаптация к UKNC 640x264):
 *   - экран 640x264, центр сетки (320, 132);
 *   - привязка точки к сетке выполняется относительно центра
 *     (в оригинале абсолютная: 320 и 240 кратны 20, а 132 — нет);
 *   - завершение расстановки — ПРОБЕЛ (в оригинале — ПКМ),
 *     выход — AR2/ESC (в оригинале — ESC после отрисовки);
 *   - сплайн рисуется отрезками line() с шагом 2 пикселя
 *     (в оригинале — putpixel с шагом 0.0001; на UKNC каждый пиксель
 *     через ПП — это обмен по mail-box, отрезки заметно быстрее,
 *     а результат для гладкой кривой неотличим);
 *   - цвета: сетка — синий (в оригинале светло-серый VGA 8; серого
 *     в 8-цветной палитре UKNC нет), оси — зелёный, маркер — жёлтый,
 *     сплайн — белый.
 */

#include "../libgraph/libgraph.h"
#include "../libkeyb/libkeyb.h"
#include "../libmouse/libmouse.h"
#include "../ftoa/ftoa.h"

#define WIDTH   640
#define HEIGHT  264

#define ODIN        20                  /* размер клетки сетки (odin из SPLINVGA.PAS) */
#define CENTER_X    (WIDTH / 2)         /* 320 */
#define CENTER_Y    (HEIGHT / 2)        /* 132 */
#define MAX_POINTS  50                  /* n из SPLINVGA.PAS */

#define COLOR_GRID  COLOR_BLUE          /* сетка (оригинал: светло-серый, VGA 8) */
#define COLOR_AXIS  COLOR_GREEN         /* оси (оригинал: зелёный, VGA 4) */
#define COLOR_DOT   COLOR_YELLOW        /* маркер точки (оригинал: жёлтый, VGA 14) */
#define COLOR_CURVE COLOR_WHITE         /* сплайн (оригинал: белый, VGA 15) */
#define COLOR_LABEL COLOR_CYAN          /* подписи чисел на сетке */

#define POINT_RADIUS    4               /* радиус кружка-маркера точки, пикселей */
#define GRID_LABEL_STEP 10              /* шаг чисел на сетке (одна клетка = 10) */

#define SPLINE_STEP_PX  2               /* шаг выборки сплайна по X, пикселей */

/* коды событий клавиатуры для главного цикла */
#define KEY_NONE   0
#define KEY_EXIT   1                    /* AR2 / ESC */
#define KEY_DRAW   2                    /* ПРОБЕЛ */
#define KEY_OTHER  3

/* узлы сплайна в координатах сетки (аналоги MatrixOfNode из SPLINVGA.PAS;
 * X — номер узла относительно центра, Y — вверх положителен) */
static float nodeX[MAX_POINTS + 1];
static float nodeY[MAX_POINTS + 1];
static int nodeCount;

/* флаги, общие для обработчиков прерываний и главного цикла */
volatile bool hasPendingClick = false;
volatile int  pendingX = 0;
volatile int  pendingY = 0;
volatile bool pendingLeft = false;
volatile bool pendingDown = false;
volatile int  keyEvent = KEY_NONE;

static const char emptystr[] = "                                 ";

/*
 * Легковесные обработчики (вызываются из прерываний):
 * только передают события в главный цикл.
 */
void OnMouseEvent(int x, int y, bool isLeft, bool down)
{
    pendingX = x;
    pendingY = y;
    pendingLeft = isLeft;
    pendingDown = down;
    hasPendingClick = true;
}

void OnKeyEvent(bool Up, unsigned char key_code)
{
    if (Up)
        return;                         /* только нажатия */

    if (key_code == KEY_AR2 || key_code == 033)
        keyEvent = KEY_EXIT;            /* ESC(AR2), как в mines */
    else if (key_code == KEY_SPACE)
        keyEvent = KEY_DRAW;
    else
        keyEvent = KEY_OTHER;
}

/*
 * Округление d/ODIN к ближайшему узлу сетки.
 * Как round из SPLINVGA.PAS — к ближайшему, с симметричной
 * обработкой отрицательных значений (клики левее/выше центра).
 */
static int roundDiv(int d)
{
    if (d >= 0)
        return (d + ODIN / 2) / ODIN;
    return -((-d + ODIN / 2) / ODIN);
}

/* пиксель маркера с отсечением за пределами экрана
 * (в оригинале putpixel сам отбрасывал координаты вне экрана) */
static void putDot(int x, int y)
{
    if (x >= 0 && x < WIDTH && y >= 0 && y < HEIGHT)
        putPixel(x, y, COLOR_DOT);
}

/*
 * Поставить точку по координатам мыши:
 * привязка к ближайшему узлу, отбрасывание дубликата по X
 * (как в оригинале: сравнение только X-координаты узла).
 */
static void addPoint(int mx, int my)
{
    int kx = roundDiv(mx - CENTER_X);
    int ky = roundDiv(my - CENTER_Y);

    for (int i = 0; i < nodeCount; i++)
        if (nodeX[i] == (float)kx)
            return;                     /* дубликат — игнорируем */

    if (nodeCount >= MAX_POINTS)
        return;

    nodeX[nodeCount] = (float)kx;
    nodeY[nodeCount] = (float)(-ky);    /* ось Y направлена вверх */
    nodeCount++;

    /* маркер точки — крупный жёлтый кружок (circle с радиусом POINT_RADIUS)
     * и пиксель в центре; в оригинале перед прорисовкой курсор прячется
     * (int 33h ax=2) и показывается обратно (ax=1).
     * У circle() нет отсечения по границам экрана, поэтому для узлов
     * у самых краёв (где кружок не помещается) рисуем крестик "+" */
    int sx = CENTER_X + kx * ODIN;
    int sy = CENTER_Y + ky * ODIN;

    hideMouse();
    if (sx - POINT_RADIUS >= 0 && sx + POINT_RADIUS < WIDTH &&
        sy - POINT_RADIUS >= 0 && sy + POINT_RADIUS < HEIGHT) {
        circle(sx, sy, POINT_RADIUS, COLOR_DOT);
        putDot(sx, sy);
    } else {
        putDot(sx, sy);
        putDot(sx - 1, sy);
        putDot(sx + 1, sy);
        putDot(sx, sy - 1);
        putDot(sx, sy + 1);
    }
    showMouse();
}

/*
 * Подписи чисел по сетке: в узлах через клетку идут ±10, ±20, ±30...
 * (GRID_LABEL_STEP на клетку ODIN px), в центре — 0.
 * Как и в SPLINVGA.PAS, ось Y направлена вверх (вверх — плюс).
 * Подписи X ставятся в два ряда (чётные/нечётные линии), чтобы
 * соседние числа не накладывались при шаге линий 20 px и ширине
 * символа 8 px.
 */
static void drawGridLabels(void)
{
    char buf[16];

    /* подписи оси X — под горизонтальной осью */
    for (int k = -WIDTH / ODIN / 2; k <= WIDTH / ODIN / 2 - 1; k++) {
        int sx = CENTER_X + k * ODIN;
        if (k == 0 || sx < 0 || sx >= WIDTH)
            continue;

        ftoa((float)(k * GRID_LABEL_STEP), buf, 0);
        int len = 0;
        while (buf[len])
            len++;

        int tx = sx - len * 4;          /* центрируем под линией */
        if (tx < 0 || tx + len * 8 > WIDTH)
            continue;                   /* крайняя подпись не помещается */

        int ty = (k & 1) ? CENTER_Y + 3 : CENTER_Y + 15;
        putText(buf, tx, ty, COLOR_LABEL);
    }

    /* подписи оси Y — справа от вертикальной оси */
    for (int k = -HEIGHT / ODIN / 2; k <= HEIGHT / ODIN / 2; k++) {
        int sy = CENTER_Y + k * ODIN;
        if (k == 0 || sy < 0 || sy >= HEIGHT)
            continue;

        ftoa((float)(-k * GRID_LABEL_STEP), buf, 0);    /* вверх — плюс */
        putText(buf, CENTER_X + 4, sy - 5, COLOR_LABEL);
    }

    /* 0 в начале координат */
    ftoa(0.0f, buf, 0);
    putText(buf, CENTER_X + 4, CENTER_Y - 12, COLOR_LABEL);
}

/*
 * Координатная сетка с осями (аналог фрагмента graph из SPLINVGA.PAS):
 * линии сетки каждые ODIN пикселей от центра, оси — через центр.
 */
static void drawGrid(void)
{
    /* вертикальные линии: x = CENTER_X ± k*ODIN */
    for (int k = 1; k <= WIDTH / ODIN; k++) {
        int x1 = CENTER_X - k * ODIN;
        int x2 = CENTER_X + k * ODIN;
        if (x1 >= 0)
            fillRect(x1, 0, x1, HEIGHT - 1, COLOR_GRID);
        if (x2 < WIDTH)
            fillRect(x2, 0, x2, HEIGHT - 1, COLOR_GRID);
    }

    /* горизонтальные линии: y = CENTER_Y ± k*ODIN */
    for (int k = 1; k <= HEIGHT / ODIN; k++) {
        int y1 = CENTER_Y - k * ODIN;
        int y2 = CENTER_Y + k * ODIN;
        if (y1 >= 0)
            fillRect(0, y1, WIDTH - 1, y1, COLOR_GRID);
        if (y2 < HEIGHT)
            fillRect(0, y2, WIDTH - 1, y2, COLOR_GRID);
    }

    /* оси */
    fillRect(CENTER_X, 0, CENTER_X, HEIGHT - 1, COLOR_AXIS);
    fillRect(0, CENTER_Y, WIDTH - 1, CENTER_Y, COLOR_AXIS);

    drawGridLabels();
}

/*
 * Рабочие массивы расчёта сплайна (аналоги глобальных переменных
 * C, D, B, h, ThDMatrix, Vector из SPLINVGA.PAS).
 * Матрица ThDMatrix трёхдиагональна, поэтому хранится тремя векторами
 * диагоналей (значения те же, что в оригинале).
 */
static float h[MAX_POINTS + 1];
static float U[MAX_POINTS + 2], V[MAX_POINTS + 2], X[MAX_POINTS + 2];
static float Bvec[MAX_POINTS + 1];
static float Dc[MAX_POINTS + 1], Bcoef[MAX_POINTS + 1];
static float diagL[MAX_POINTS + 2], diagD[MAX_POINTS + 2], diagU[MAX_POINTS + 2];

/*
 * Метод прогонки (процедура compute из SPLINVGA.PAS).
 * n — размерность системы (индексация с 1);
 * dL/dD/dU — нижняя/главная/верхняя диагонали матрицы A.
 * U[0], V[0], dL[1] равны 0 — как в оригинале (обнулённая BSS),
 * что даёт верный результат и при n = 1.
 */
static void compute(int n)
{
    U[1] = Bvec[1] / diagD[1];
    V[1] = -diagU[1] / diagD[1];
    for (int i = 2; i <= n - 1; i++) {
        U[i] = (Bvec[i] - diagL[i] * U[i-1]) / (diagL[i] * V[i-1] + diagD[i]);
        V[i] = -diagU[i] / (diagL[i] * V[i-1] + diagD[i]);
    }
    U[n] = (Bvec[n] - diagL[n] * U[n-1]) / (diagL[n] * V[n-1] + diagD[n]);
    X[n] = U[n];
    V[n] = 0;
    for (int i = n - 1; i >= 1; i--)
        X[i] = U[i] + V[i] * X[i+1];
}

/* предыдущая точка кривой — для соединения отрезками */
static int prevPX, prevPY;
static bool hasPrev;

/* соединить предыдущую точку отрезком с текущей (с отсечкой за экран) */
static void connectPoint(int xe, int ye)
{
    if (hasPrev && (xe != prevPX || ye != prevPY)
        && xe >= 0 && xe < WIDTH && ye >= 0 && ye < HEIGHT
        && prevPX >= 0 && prevPX < WIDTH && prevPY >= 0 && prevPY < HEIGHT)
        line(prevPX, prevPY, xe, ye, COLOR_CURVE);

    hasPrev = true;
    prevPX = xe;
    prevPY = ye;
}

/*
 * Расчёт и отрисовка сплайна по узлам nodeX/nodeY (фрагменты
 * сортировки, расчёта B/C/D и отрисовки из SPLINVGA.PAS).
 * Вызывается при nodeCount >= 3.
 */
static void drawSpline(void)
{
    int MaxNode = nodeCount - 1;        /* число отрезков (MaxNode из оригинала) */
    int n = MaxNode - 1;                /* размерность трёхдиагональной системы */

    /* сортировка узлов по X пузырьком (как в оригинале).
     * Оригинальный цикл j downto 2 даёт на один проход меньше нужного
     * (MaxNode-1 вместо MaxNode), поэтому у точек, поставленных не по
     * возрастанию X, массив мог остаться неотсортированным. */
    for (int j = MaxNode; j >= 1; j--)
        for (int i = 0; i <= j - 1; i++)
            if (nodeX[i] > nodeX[i+1]) {
                float tx = nodeX[i]; nodeX[i] = nodeX[i+1]; nodeX[i+1] = tx;
                float ty = nodeY[i]; nodeY[i] = nodeY[i+1]; nodeY[i+1] = ty;
            }

    /* обнуление (в оригинале relies на обнулённые глобальные переменные) */
    for (int i = 0; i <= MAX_POINTS + 1; i++) {
        U[i] = 0; V[i] = 0; X[i] = 0;
        diagL[i] = 0; diagD[i] = 0; diagU[i] = 0;
    }

    /* h[i] = x[i] - x[i-1] */
    for (int i = 1; i <= MaxNode; i++)
        h[i] = nodeX[i] - nodeX[i-1];

    /* трёхдиагональная матрица ThDMatrix */
    for (int i = 1; i <= n - 1; i++)            /* A[i,i+1] = h[i] */
        diagU[i] = h[i];
    for (int i = 1; i <= n; i++)                /* A[i,i] = 2*(h[i]+h[i+1]) */
        diagD[i] = 2.0f * (h[i] + h[i+1]);
    for (int i = 2; i <= n; i++)                /* A[i,i-1] = h[i] */
        diagL[i] = h[i];

    /* правая часть Vector[i] */
    for (int i = 1; i <= n; i++)
        Bvec[i] = 6.0f * ((nodeY[i+1] - nodeY[i]) / h[i+1]
                        - (nodeY[i] - nodeY[i-1]) / h[i]);

    compute(n);                                /* X[] = C[] — вторые производные в узлах */

    /* коэффициенты D[i] и B[i] (X[0] = X[MaxNode] = 0 — естественные условия,
     * как в оригинале: X[0] и X[MaxNode] не заполняются и равны 0) */
    for (int i = 1; i <= MaxNode; i++) {
        Dc[i] = (X[i] - X[i-1]) / h[i];
        Bcoef[i] = (h[i] / 2.0f) * X[i]
                 - ((h[i] * h[i]) / 6.0f) * Dc[i]
                 + (nodeY[i] - nodeY[i-1]) / h[i];
    }

    /* отрисовка: для каждого отрезка i — полином
     * yp = y[i] + B[i]*(xp-x[i]) + (C[i]/2)*(xp-x[i])^2 + (D[i]/6)*(xp-x[i])^3,
     * выборка с шагом SPLINE_STEP_PX пикселей, соединение отрезками line() */
    float stepX = (float)SPLINE_STEP_PX / (float)ODIN;

    hasPrev = false;

    for (int i = 1; i <= MaxNode; i++) {
        float xp = nodeX[i-1];
        float xEnd = nodeX[i];

        for (;;) {
            float dx = xp - nodeX[i];
            float yp = nodeY[i] + Bcoef[i] * dx
                   + (X[i] / 2.0f) * dx * dx
                   + (Dc[i] / 6.0f) * dx * dx * dx;

            /* xe := Round(x + xp*odin); ye := Round(y - yp*odin) */
            connectPoint((int)(CENTER_X + xp * (float)ODIN + 0.5f),
                         (int)(CENTER_Y - yp * (float)ODIN + 0.5f));

            xp += stepX;
            if (xp >= xEnd)
                break;
        }

        /* правый узел отрезка точно (при dx = 0 yp = y[i]) —
         * кривая гарантированно доходит до последнего узла */
        connectPoint((int)(CENTER_X + xEnd * (float)ODIN + 0.5f),
                     (int)(CENTER_Y - nodeY[i] * (float)ODIN + 0.5f));
    }
}

void main()
{
    resetScreen();

    if (!initMouse()) return;
    if (!initKeyb()) return;
    if (!initGraph()) return;

    setOnClick(OnMouseEvent);
    setOnKeyEvent(OnKeyEvent);

    /* палитра та же, что в mines (8 цветов, индексы 0..7) */
    setPalette(0115230, 0177174);
    clearScreen();

    printBottom(1,  "LKM - point");
    printBottom(18, "SPACE - spline");
    printBottom(36, "AR2 - exit");

    while (true) {
        /* --- новая сессия: сетка и пустой список точек ---
         * курсор спрятан на время clearScreen/drawGrid
         * (в оригинале сетка рисуется до показа курсора) */
        hideMouse();
        clearScreen();
        drawGrid();
        showMouse();

        nodeCount = 0;
        hasPendingClick = false;
        keyEvent = KEY_NONE;

        /* --- расстановка точек --- */
        while (nodeCount < MAX_POINTS && keyEvent != KEY_EXIT) {
            if (hasPendingClick) {
                hasPendingClick = false;
                if (pendingLeft && pendingDown)
                    addPoint(pendingX, pendingY);
            }

            if (keyEvent == KEY_DRAW) {
                if (nodeCount >= 3)      /* как в оригинале: (km=2) and (j>2) */
                    break;
                keyEvent = KEY_NONE;     /* меньше 3 точек — команда игнорируется */
            }
            else if (keyEvent != KEY_NONE) {
                keyEvent = KEY_NONE;     /* прочие клавиши при расстановке игнорируются */
            }
        }

        if (keyEvent == KEY_EXIT)
            break;

        /* --- расчёт и отрисовка сплайна --- */
        hideMouse();
        drawSpline();
        showMouse();

        printBottom(1, emptystr);
        printBottom(1, "Any key - new spline, AR2 - exit");

        keyEvent = KEY_NONE;

        /* --- ожидание любой клавиши --- */
        while (keyEvent == KEY_NONE)
            ;

        if (keyEvent == KEY_EXIT)
            break;
        /* любая другая клавиша — новая сессия (цикл repeat..until оригинала) */
    }

    /* --- выход --- */
    printBottom(1, emptystr);
    hideMouse();

    setOnClick(0);
    setOnKeyEvent(0);

    finishGraph();
    finishMouse();
    finishKeyb();

    resetScreen();
}
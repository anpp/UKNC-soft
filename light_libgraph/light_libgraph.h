#ifndef LIGHT_LIBGRAPH_H
#define LIGHT_LIBGRAPH_H

#ifndef COLOR_BLACK
#define COLOR_BLACK   0
#define COLOR_BLUE    1
#define COLOR_RED     2
#define COLOR_MAGENTA 3
#define COLOR_GREEN   4
#define COLOR_CYAN    5
#define COLOR_YELLOW  6
#define COLOR_WHITE   7
#endif

extern bool initGraph();
extern void finishGraph();
extern void clearScreen();
extern void putText(const char *str, int x, int y, unsigned int color);
extern void drawSprite(int x, int y, unsigned int addr);
extern void copySprite(unsigned int addr_from, unsigned int addr_to);
extern void pauseGraph(unsigned int pause);
extern unsigned int getFrameCount();
extern void setOnFrame(void *addr_func);

void outK0(char *a)
{
    register char *regK0 = (char *)0177564;
    while (*a != 0)
    {
        while ((*regK0 & 0200) == 0);
        regK0[2] = (*a++);
    }
}

void resetScreen()
{
    outK0("\033%!3\f");
}

#endif // LIGHT_LIBGRAPH_H

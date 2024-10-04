/* Zach Sousa
Zss473
11302839

Keven Kelly
klk808
11243173 */

#include <stdio.h>
#include <stdlib.h>
#include "lab3.h"
#include <standards.h>
#include <os.h>
#include <synch.h>

extern int testing;

int mainp(int argc, char *argv[]) {
    int C;
    int n;

    testing = NewSem(1);

    printf("C > n test\n");
    C = 8;
    n = 7;
    start(C, n);

    printf("C is negative test\n");
    C = -1;
    n = 7;
    start(C, n);

    printf("C > n test\n");
    C = 8;
    n = -7;
    start(C, n);

    printf("Regular test\n");
    C = 8;
    n = 19;
    start(C, n);


    return 0;
}

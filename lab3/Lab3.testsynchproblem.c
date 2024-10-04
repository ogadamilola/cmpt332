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


    C = 8;
    n = 16;
    start(C, n);
    P(testing);


    C = 8;
    n = 19;
    start(C, n);

    return 0;
}

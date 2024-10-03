#include <stdio.h>
#include <stdlib.h>
#include "lab3.h"
#include <standards.h>
#include <os.h>
#include <synch.h>

int mainp(int argc, char *argv[]) {
    int C;
    int n;

    C = 8;
    n = 4;
    start(C, n);

    C = 8;
    n = 4;
    start(C, n);

    return 0;
}

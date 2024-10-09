/*Zach Sousa
ZSS473
11302839*/

/* intComp.c
 * Implementation of comparison function
 * @author Dwight Makaroff
 * @date: July 2023
 */


/* returns -1 if first < second
 * returns 0 if first == second
 * returns 1 if first > second
 */

#include <stdio.h>
#include <stdlib.h>


int compareInt(void *first, void *second)
{
    int a = atoi(first);
    int b = atoi(second);

    if (a < b) {
        return -1;
    }
    else if (a > b)
        return 1;
    else
        return 0;
}

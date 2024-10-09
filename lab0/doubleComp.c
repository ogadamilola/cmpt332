/*Zach Sousa
ZSS473
11302839*/

/* intComp.cd
 * Implementation of comparison function
 * @author Dwight Makaroff
 * @date: July 2023
 */

#include <stdio.h>
#include <stdlib.h>

/* returns -1 if first < second
 * returns 0 if first == second
 * returns 1 if first > second
 */
int compareDouble(void *first, void *second)
{
    double a = atof(first);
    double b = atof(second);

    if (a < b)
        return -1;
    else if (a > b)
        return 1;
    else
        return 0;
}




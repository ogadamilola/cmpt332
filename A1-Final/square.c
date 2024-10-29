/* Dami Adetula ola746 11279065
 *  Zach Sousa zss473 11302839
 */

#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#include <square.h>

int Square(int N)
{
        if(N ==0) return (0);
        return (Square(N-1) + N + N - 1);
}

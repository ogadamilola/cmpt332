/*Zach Sousa
ZSS473
11302839*/
/* complexComp.c
 * Implementation of comparison function
 * @author Dwight Makaroff
 * @date: July 2023
 */

#include <stdlib.h>
#include <math.h>
#include <qsort.h>

/* returns -1 if first < second
 * returns 0 if first == second
 * returns 1 if first > second

 * Note that these void pointers as input are strings. That's 
 * why strtol is being used to get the right values in the
 * structure.

 * a complex number is composed of 2 fields: real and imaginary, which are 
 * both doubles
 */
int compareComplex(void *first, void *second)
{
  Complex *cFirst;
  char *index;
  Complex *cSnd;

  int sizeFirst, sizeSecond;

  cFirst = (Complex*)malloc(sizeof(Complex));
  cSnd = (Complex*)malloc(sizeof(Complex));

  cFirst->real = strtol(first, &index, 10);
  cFirst->imag = strtol(index, NULL, 10);
  cSnd->real = strtol(second, &index, 10);
  cSnd->imag = strtol(index, NULL, 10);

  sizeFirst = sqrt(cFirst->real * cFirst->real + cFirst->imag * cFirst->imag);
  sizeSecond = sqrt(cSnd->real * cSnd->real + cSnd->imag * cSnd->imag);

  free(cFirst);
  free(cSnd);

  if (sizeFirst < sizeSecond)
    return(-1);
  else if (sizeFirst > sizeSecond)
    return(1);
  else
    return (0);
}



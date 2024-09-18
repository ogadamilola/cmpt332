//Zach Sousa
//ZSS473
//11302839

#ifndef QSORT_H
#define QSORT_H

typedef struct {
    double real;
    double imag;
} Complex;

typedef int (*Comparator)(void *, void *);

void swap(void *v[], int i, int j);

int compareInt(void *first, void *second);
int compareDouble(void *first, void *second);
int compareComplex(void *first, void *second);

int readlines(char *lineptr[], int maxlines);
void writelines(char *lineptr[], int nlines);
void myQsort(void *v[], int left, int right, Comparator comp);

#endif /* QSORT_H */

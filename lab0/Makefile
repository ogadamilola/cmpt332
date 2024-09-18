CC = gcc
CFLAGS = -g -O -I.

myQsort: complexComp.o doubleComp.o intComp.o qsort.o input-routines.o \
       	sortMain.o swap.o
	$(CC) -o myQsort complexComp.o doubleComp.o intComp.o qsort.o 
	\input-routines.o sortMain.o swap.o


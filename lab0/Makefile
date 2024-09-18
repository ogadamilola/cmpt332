#Zach Sousa
#ZSS473
#11302839

CC = gcc
CFLAGS = -g -O -I.

myQsort: complexComp.o doubleComp.o intComp.o qsort.o input-routines.o \
       	sortMain.o swap.o
	$(CC) -o myQsort complexComp.o doubleComp.o intComp.o qsort.o 
	\input-routines.o sortMain.o swap.o

doubleComp.o: doubleComp.c qsort.h
	$(CC) $(CFLAGS) -c doubleComp.c

complexComp.o: complexComp.c qsort.h
	$(CC) $(CFLAGS) -c complexComp.c

intComp.o: intComp.c qsort.h
	$(CC) $(CFLAGS) -c intComp.c

qsort.o: qsort.c qsort.h
	$(CC) $(CFLAGS) -c qsort.c

input-routines.o: input-routines.c qsort.h
	$(CC) $(CFLAGS) -c input-routines.c

sortMain.o: sortMain.c qsort.h
	$(CC) $(CFLAGS) -c sortMain.c

swap.o: swap.c qsort.h
	$(CC) $(CFLAGS) -c swap.c

clean:
	rm -f myQsort *.o

#Zach Sousa
#ZSS473
#11302839

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -L. -g -lm
CPPFLAGS = -Wall -Wextra -pedantic -std=gnu90 -g -c -I -lm

myQsort: complexComp.o doubleComp.o intComp.o qsort.o input-routines.o \
       	sortMain.o swap.o
	$(CC) $(CFLAGS) -o myQsort complexComp.o doubleComp.o intComp.o qsort.o \
		input-routines.o sortMain.o swap.o

doubleComp.o: doubleComp.c qsort.h
	$(CC) $(CPPFLAGS) -c doubleComp.c -I. -o doubleComp.o

complexComp.o: complexComp.c qsort.h
	$(CC) $(CPPFLAGS) -c complexComp.c -I. -o complexComp.o

intComp.o: intComp.c qsort.h
	$(CC) $(CPPFLAGS) -c intComp.c -I. -o intComp.o

qsort.o: qsort.c qsort.h
	$(CC) $(CPPFLAGS) -c qsort.c -I. -o qsort.o

input-routines.o: input-routines.c qsort.h
	$(CC) $(CPPFLAGS) -c input-routines.c -I. -o input-routines.o

sortMain.o: sortMain.c qsort.h
	$(CC) $(CPPFLAGS) -c sortMain.c -I. -o sortMain.o

swap.o: swap.c qsort.h
	$(CC) $(CPPFLAGS) -c swap.c -I. -o swap.o

clean:
	rm -f myQsort *.o

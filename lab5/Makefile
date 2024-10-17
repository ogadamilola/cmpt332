CPPFLAGS = -c -g -I. -I/student/cmpt332/pthreads
CFLAGS = -g
LFLAGS = -L. -L/student/cmpt332/pthreads/lib/Linuxx86_64 -llist -lpthreads
CC = gcc

all: sim

sim: sim.o list.h liblist.a
	$(CC) $(CFLAGS) sim.o -o sim $(LFLAGS)

sim.o: sim.c list.h
	$(CC) $(CPPFLAGS) sim.c -o sim.o
clean:
	rm -f *.o sim
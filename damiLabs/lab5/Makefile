# Dami Adetula ola746 11279065

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90 -I/student/cmpt332/pthreads
UBCPTHREADS = /student/cmpt332/pthreads


sim: sim.o liblist.a
	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -L$(UBCPTHREADS)/lib/Linuxx86_64 -L. \
	       	sim.o liblist.a -lpthreads -o sim

sim.o: sim.c
	$(CC) $(CFLAGS) -c sim.c -I. -o sim.o

clean:
	rm -f *.o sim

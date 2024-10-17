# Dami Adetula ola746 11279065

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90
UBCPTHREADS = /student/cmpt332/pthreads


sim: sim.o liblist.a
	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -L$(UBCPTHREADS)/lib/Linuxx86_64 -L. \
	       	-llist -o sim sim.o -lpthreads 

sim.o: sim.c
	$(CC) $(CFLAGS) -c sim.c -I. -o sim.o

clean:
	rm -f *.o sim

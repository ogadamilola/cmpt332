.PHONY: clean

CC = gcc
UBCPTHREADS = /student/cmpt332/pthreads
CPPFLAGS = -I. -I$(UBCPTHREADS)
CFLAGS = -std=gnu90 -Wall -Wextra -pedantic $(CPPFLAGS)
LLFLAGS = -L. -L$(UBCPTHREADS) -L$(UBCPTHREADS)/lib/Linuxx86_64/ -lpthreads

all: bestfit

liblist.a: list_adders.o list_movers.o list_removers.o
	ar rcs liblist.a list_adders.o list_movers.o list_removers.o

libMonitor.a: Monitor.o
	ar rcs libMonitor.a Monitor.o

Monitor.o: Monitor.c Monitor.h list.h
	$(CC) $(CFLAGS) -c Monitor.c -o Monitor.o

bestfit: BestFit.o BestFitMonitor.o liblist.a\
	libMonitor.a
	gcc $(CFLAGS) BestFit.o BestFitMonitor.o -o \
 	bestfit $(LLFLAGS) -lMonitor -llist

BestFit.o: BestFit.c Monitor.h BestFitMonitor.h list.h BestFit.h
	$(CC) $(CFLAGS) -c BestFit.c -o BestFit.o

BestFitMonitor.o: BestFitMonitor.c Monitor.h BestFit.h
	$(CC) $(CFLAGS)  -c BestFitMonitor.c -o BestFitMonitor.o

list_adders.o: list_adders.c list.h
	$(CC) $(CFLAGS) -c list_adders.c -o list_adders.o

list_movers.o: list_movers.c list.h
	$(CC) $(CFLAGS) -c list_movers.c -o list_movers.o

list_removers.o: list_removers.c list.h
	$(CC) $(CFLAGS) -c list_removers.c -o list_removers.o

clean:
	rm -f *.o *.a bestfit
# Dami Adetula ola746 11279065

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90
LIB = liblist.a
RTTHREADS = /student/cmpt332/rtt
TIRPC = /usr/include/tirpc

BestFit: BestFit.o BestFitMonitor.o liblist.a libmonitor.a
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
		-o reader-writer reader-writer.o \
		reader-writer-monitor.o -L. -lmonitor -llist \
		-L$(RTTHREADS)/lib/Linuxx86_64 -lRtt -lRttUtils -ltirpc

libmonitor.a: monitor.o
	ar rcs libmonitor.a monitor.o
liblist.a: list_adders.o list_movers.o list_removers.o
	ar rcs liblist.a list_adders.o list_movers.o list_removers.o

BestFit.o: BestFit.c BestFitMonitor.h monitor.h
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-c BestFit.c -I. -o BestFit.o

BestFitMonitor.o: BestFitMonitor.c BestFitMonitor.h monitor.h list.h
	$(CC) $(CFLAGS) -c BestFitMonitor.c -I. -o BestFitMonitor.o

list_adders.o: list_adders.c list.h
	$(CC) $(CFLAGS) -c list_adders.c -I. -o list_adders.o

list_movers.o: list_movers.c list.h
	$(CC) $(CFLAGS) -c list_movers.c -I. -o list_movers.o

list_removers.o: list_removers.c list.h
	$(CC) $(CFLAGS) -c list_removers.c -I. -o list_removers.o


reader-writer.o: reader-writer.c list.h monitor.h
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-c reader-writer.c -I. -o reader-writer.o

monitor.o: monitor.c monitor.h list.h
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
		-c monitor.c -I. -o monitor.o
# Clean
clean:
	rm -f *.o reader-writer libmonitor.a


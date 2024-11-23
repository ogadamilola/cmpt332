# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90 -I/student/cmpt332/rtt/include -I/usr/include/tirpc
LDFLAGS = -L/student/cmpt332/rtt/lib/Linuxx86_64
LDLIBS = -lRtt -lRttUtils -lrt -ltirpc
EXE = pageReplacementSim
CLEAN_CMD = rm -f *.o *.a $(EXE)

pageReplacementSim: Monitor.o pageReplacementSim.o list_adders.o list_movers.o list_removers.o
	$(CC) $(LDFLAGS) -o pageReplacementSim pageReplacementSim.o Monitor.o list_adders.o list_movers.o list_removers.o $(LDLIBS)

Monitor.o: Monitor.c Monitor.h
	$(CC) $(CFLAGS) -c Monitor.c -o Monitor.o -I.

pageReplacementSim.o: pageReplacementSim.c Monitor.h
	$(CC) $(CFLAGS) -c pageReplacementSim.c -o pageReplacementSim.o -I.

list_adders.o: list_adders.c list.h
	$(CC) $(CFLAGS) -c list_adders.c -o list_adders.o -I.

list_movers.o: list_movers.c list.h
	$(CC) $(CFLAGS) -c list_movers.c -o list_movers.o -I.

list_removers.o: list_removers.c list.h
	$(CC) $(CFLAGS) -c list_removers.c -o list_removers.o -I.



clean:
	$(CLEAN_CMD)

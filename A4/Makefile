# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90 -I/student/cmpt332/rtt/include \
	 -I/usr/include/tirpc
LDFLAGS = -L/student/cmpt332/rtt/lib/Linuxx86_64
LDLIBS = -lRtt -lRttUtils -lrt -ltirpc -lm
EXE = pageReplacementSim
CLEAN_CMD = rm -f *.o *.a $(EXE)

$(EXE): Monitor.o pageReplacementSim.o clock.o secondChance.o \
	pageReplacementSimCommon.o list_adders.o list_movers.o list_removers.o
	$(CC) $(LDFLAGS) -o $(EXE) pageReplacementSim.o Monitor.o clock.o \
		secondChance.o pageReplacementSimCommon.o list_adders.o \
		list_movers.o list_removers.o $(LDLIBS)

Monitor.o: Monitor.c Monitor.h
	$(CC) $(CFLAGS) -c Monitor.c -o Monitor.o -I.

pageReplacementSim.o: pageReplacementSim.c Monitor.h clock.h secondChance.h \
	pageReplacementSimCommon.h
	$(CC) $(CFLAGS) -c pageReplacementSim.c -o pageReplacementSim.o -I.

pageReplacementSimCommon.o: pageReplacementSimCommon.c \
	pageReplacementSimCommon.h
	$(CC) $(CFLAGS) -c pageReplacementSimCommon.c -o \
		pageReplacementSimCommon.o -I.

clock.o: clock.c clock.h pageReplacementSimCommon.h
	$(CC) $(CFLAGS) -c clock.c -o clock.o -I.

secondChance.o: secondChance.c secondChance.h pageReplacementSimCommon.h
	$(CC) $(CFLAGS) -c secondChance.c -o secondChance.o -I.

list_adders.o: list_adders.c list.h
	$(CC) $(CFLAGS) -c list_adders.c -o list_adders.o -I.

list_movers.o: list_movers.c list.h
	$(CC) $(CFLAGS) -c list_movers.c -o list_movers.o -I.

list_removers.o: list_removers.c list.h
	$(CC) $(CFLAGS) -c list_removers.c -o list_removers.o -I.

clean:
	$(CLEAN_CMD)

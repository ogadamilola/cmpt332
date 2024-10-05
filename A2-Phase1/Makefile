# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90
LIB = liblist.a
UBCPTHREADS = /student/cmpt332/pthreads

# Executables

# Build the list library
$(LIB): list_adders.o list_movers.o list_removers.o
	ar rcs $(LIB) list_adders.o list_movers.o list_removers.o

list_adders.o: list_adders.c list.h
	$(CC) $(CFLAGS) -c list_adders.c -I. -o list_adders.o

list_movers.o: list_movers.c list.h
	$(CC) $(CFLAGS) -c list_movers.c -I. -o list_movers.o

list_removers.o: list_removers.c list.h
	$(CC) $(CFLAGS) -c list_removers.c -I. -o list_removers.o


#### Placeholders ####
# Part A1-3 (maybe 4 eventually)
partA1.o: partA1.c square.h
	$(CC) $(CFLAGS) -c partA1.c -I. -o partA1.o

partA2.o: partA2.c square.h
	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -c partA2.c -I. -o partA2.o

# Clean
clean:
	rm -f *.o *.a $(EXE) partA1.exe partA2 partA3


# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90
EXE = mytestlist
LIB = liblist.a
UBCPTHREADS = /student/cmpt332/pthreads

ifeq ($(OS),Windows_NT)
all: partA1
else
all: $(EXE) partA2 partA3 #partA2_old
endif

# Executables
partA1: partA1.o square.o
	$(CC) $(CFLAGS) -o partA1 partA1.o square.o
partA2: partA2.o square.o
	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -L$(UBCPTHREADS)/lib/Linuxx86_64 -o \
	       	partA2 partA2.o square.o -lpthreads
#partA2_old: partA2_old.o square.o
#	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -L$(UBCPTHREADS)/lib/Linuxx86_64 -o \
	       	partA2_old partA2_old.o square.o -lpthreads
partA3: partA3.o square.o
	$(CC) $(CFLAGS) -o partA3 partA3.o square.o -lpthread

# Compile the mytestlist program
$(EXE): mytestlist.o $(LIB)
	$(CC) $(CFLAGS) -o $(EXE) mytestlist.o -L. -llist


# Compile mytestlist.o
mytestlist.o: mytestlist.c list.h
	$(CC) $(CFLAGS) -c mytestlist.c -I. -o mytestlist.o


# Build the list library
$(LIB): list_adders.o list_movers.o list_removers.o
	ar rcs $(LIB) list_adders.o list_movers.o list_removers.o

list_adders.o: list_adders.c list.h
	$(CC) $(CFLAGS) -c list_adders.c -I. -o list_adders.o

list_movers.o: list_movers.c list.h
	$(CC) $(CFLAGS) -c list_movers.c -I. -o list_movers.o

list_removers.o: list_removers.c list.h
	$(CC) $(CFLAGS) -c list_removers.c -I. -o list_removers.o


# Part A1-3 (maybe 4 eventually)
partA1.o: partA1.c square.h
	$(CC) $(CFLAGS) -c partA1.c -I. -o partA1.o

partA2.o: partA2.c square.h
	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -c partA2.c -I. -o partA2.o

#partA2_old.o: partA2_old.c square.h
#	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -c partA2_old.c -I. -o partA2_old.o


partA3.o: partA3.c square.h
	$(CC) $(CFLAGS) -c partA3.c -I. -o partA3.o

square.o: square.c square.h
	$(CC) $(CFLAGS) -c square.c -I. -o square.o

# Clean
clean:
ifeq ($(OS),Windows_NT)
	del /Q *.o *.a partA1.exe mytestlist.exe 
else
	rm -f *.o *.a $(EXE) partA1.exe partA2 partA3 #partA2_old
endif


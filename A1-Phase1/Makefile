# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90
EXE = mytestlist
LIB = liblist.a

# Compile all programs
all: $(EXE)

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

list_movers.o: list-movers.c list.h
	$(CC) $(CFLAGS) -c list_movers.c -I. -o list_movers.o

list_removers.o: list-removers.c list.h
	$(CC) $(CFLAGS) -c list_removers.c -I. -o list_removers.o

# Clean
clean:
ifeq ($(OS),Windows_NT)
	del /Q *.o *.a partA1.exe mytestlist.exe
else
	rm -f *.o *.a $(EXE)
endif


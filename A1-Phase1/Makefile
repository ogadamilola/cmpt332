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

# Build the static list library
$(LIB): list-adders.o list-movers.o list-removers.o
	ar rcs $(LIB) list-adders.o list-movers.o list-removers.o

# Compile each list function into object files
list-adders.o: list-adders.c list.h
	$(CC) $(CFLAGS) -c list-adders.c -I. -o list-adders.o

list-movers.o: list-movers.c list.h
	$(CC) $(CFLAGS) -c list-movers.c -I. -o list-movers.o

list-removers.o: list-removers.c list.h
	$(CC) $(CFLAGS) -c list-removers.c -I. -o list-removers.o

# Clean up all object files and executables
clean:
ifeq ($(OS),Windows_NT)
	del /Q *.o *.a partA1.exe mytestlist.exe
else
	rm -f *.o *.a $(EXE)
endif


# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90
EXE = mytestlist


ifeq ($(OS),Windows_NT)
EXE += partA1
else
endif

all: $(EXE)

partA1: partA1.o square.o
	$(CC) -o partA1 partA1.o square.o

partA1.o: partA1.c square.h
	$(CC) -c partA1.c -o partA1.o -I.

square.o: square.c square.h
	$(CC) -c square.c -o square.o -I.








clean:
ifeq ($(OS),Windows_NT)
        del /Q *.o *.a partA1.exe mytestlist.exe
else
        rm -f *.o *.a $(EXE)
endif

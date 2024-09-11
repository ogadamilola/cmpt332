#Zach Sousa
#ZSS473
#11302839

CC = gcc
CFLAGS = -g
LFLAGS = -I -L
CPPFLAGS = -std=gnu90 -Wall -pedantic
OBJ = sample-linux.c linux-lib.c
PTHREAD = /student/cmpt332/pThreads

makeLinux: $(OBJ)
	$(CC) -o $@ $^ $(CFLAGS)

linux-lib.a: linux-lib.o
	ar -rv linux-lib.a linux-lib.o



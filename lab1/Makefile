#Zach Sousa
#ZSS473
#11302839

.PHONY: clean all

# Compiler and flags
CC = gcc
CFLAGS = -g
CPPFLAGS = -std=gnu90 -Wall -pedantic
PTHREAD = /student/cmpt332/pthreads
BUILDDIR = build
CROSS_COMPILE = arm-linux-gnueabihf-
PPC_COMPILE = powerpc-linux-gnu-

.PHONY: all
all: sample-linux sample-linux-arm sample-linux-ppc


sample-linux: sample-linux.o linux-lib.o liblinux-lib.a
	$(CC) $(CFLAGS) $(CPPFLAGS) -o sample-linux \
		sample-linux.o linux-lib.o \
		-lpthreads -L$(PTHREAD)/lib/Linuxx86_64 -llinux-lib -L. -z noexecstack

sample-linux.o: sample-linux.c lab1.h
	$(CC) $(CFLAGS) $(CPPFLAGS) -o sample-linux.o sample-linux.c -c -I. -I$(PTHREAD)

linux-lib.o: linux-lib.c lab1.h
	$(CC) $(CFLAGS) $(CPPFLAGS) -o linux-lib.o linux-lib.c -c -I. -I$(PTHREAD)

liblinux-lib.a: linux-lib.o
	ar rcs liblinux-lib.a linux-lib.o



sample-linux-arm:  sample-raspi.o raspi-lib.o libraspi-lib.a
	$(CROSS_COMPILE)$(CC) $(CFLAGS) $(CPPFLAGS) -o sample-linux-arm \
	       	sample-raspi.o raspi-lib.o \
		-lpthreads -L$(PTHREAD)/lib/Linuxarmv7l -lraspi-lib -L. -z noexecstack

sample-raspi.o: sample-linux.c lab1.h
	$(CROSS_COMPILE)$(CC) $(CFLAGS) $(CPPFLAGS) -o sample-raspi.o sample-linux.c -c -I. -I$(PTHREAD)

raspi-lib.o: linux-lib.c lab1.h
	$(CROSS_COMPILE)$(CC) $(CFLAGS) $(CPPFLAGS) -o raspi-lib.o linux-lib.c -c -I. -I$(PTHREAD)

libraspi-lib.a: raspi-lib.o
	ar rcs libraspi-lib.a raspi-lib.o



sample-linux-ppc:  sample-ppc.o ppc-lib.o libppc-lib.a
	$(PPC_COMPILE)$(CC) $(CFLAGS) $(CPPFLAGS) -o sample-linux-ppc \
	       	sample-ppc.o ppc-lib.o \
		-lpthreads -L$(PTHREAD)/lib/Linuxppc -lppc-lib -L. -z noexecstack

sample-ppc.o: sample-linux.c lab1.h
	$(PPC_COMPILE)$(CC) $(CFLAGS) $(CPPFLAGS) -o sample-ppc.o sample-linux.c -c -I. -I$(PTHREAD)

ppc-lib.o: linux-lib.c lab1.h
	$(PPC_COMPILE)$(CC) $(CFLAGS) $(CPPFLAGS) -o ppc-lib.o linux-lib.c -c -I. -I$(PTHREAD)

libppc-lib.a: ppc-lib.o
	ar rcs libppc-lib.a ppc-lib.o



# Clean
clean:
	rm -rf sample-linux sample-linux.o linux-lib.o liblinux-lib.a \
	       	sample-linux-arm sample-raspi.o raspi-lib.o libraspi-lib.a \
		sample-linux-ppc sample-ppc.o ppc-lib.o libppc-lib.a





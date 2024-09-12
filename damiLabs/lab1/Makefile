# Dami Adetula Ola746 11279065 CMPT 332 Lab 1

.PHONY: clean
CC = gcc
CFLAGS = -g
UNAME = uname -sm
CPPFLAGS = -std=gnu90 -Wall -pedantic
CROSS_COMPILE =arm-linux-gnueabihf-
CROSS_COMPILE_PPC=powerpc-linux-gnu-
LIBDIR = /student/cmpt332/pthreads/lib/
EXES = sample-linux sample-x86_64 sample-arm sample-ppc

all: $(EXES)

# sample-linux

sample-linux: liblinux-lib.a sample-linux.o
	$(CC) $(CFLAGS) $(CPPFLAGS) -o sample-linux sample-linux.o \
		-L$(LIBDIR)/Linuxx86_64 -L. -llinux-lib -lpthreads -z \
		noexecstack

linux-lib.o: linux-lib.c lab1.h
	$(CC) $(CFLAGS) $(CPPFLAGS) -c linux-lib.c -I. \
	       	-I/student/cmpt332/pthreads -o linux-lib.o                                                                                                           
sample-linux.o: sample-linux.c lab1.h
	$(CC) $(CFLAGS) $(CPPFLAGS) -c sample-linux.c -I. \
		-I/student/cmpt332/pthreads -o sample-linux.o

liblinux-lib.a: linux-lib.o
	ar -r -c -s liblinux-lib.a linux-lib.o

# Addtional architecture targets
sample-x86_64: liblinux-lib.a sample-linux.o
	$(CC) $(CFLAGS) $(CPPFLAGS) -o sample-x86_64 sample-linux.o \
		-L$(LIBDIR)/Linuxx86_64 -L. -lpthreads -llinux-lib \
	       	-z noexecstack                                                     
sample-arm: libraspi-lib.a sample-raspi.o
	$(CROSS_COMPILE) $(CC) $(CFLAGS) $(CPPFLAGS) -o sample-arm \
	       	sample-raspi.o -L$(LIBDIR)/Linuxarmv7l -L. -lpthreads \
	       	-lraspi-lib -z noexecstack                                                                                                                     
sample-ppc: libppc-lib.a sample-ppc.o
	$(CROSS_COMPILE_PPC) $(CC) $(CFLAGS) $(CPPFLAGS) -o sample-ppc \
	       	sample-ppc.o -L$(LIBDIR)/Linuxppc -L. -lpthreads -lppc-lib \
	       	-z noexecstack


# Raspi

sample-raspi.o: sample-linux.c lab1.h
	$(CROSS_COMPILE) $(CC) $(CFLAGS) $(CPPFLAGS) -o sample-raspi.o -c \
		sample-linux.c -I. -I/student/cmpt332/pthreads

raspi-lib.o: linux-lib.c lab1.h
	$(CROSS_COMPILE) $(CC) $(CFLAGS) $(CPPFLAGS) -o raspi-lib.o -c \
		linux-lib.c -I. -I/student/cmpt332/pthreads

libraspi-lib.a: raspi-lib.o sample-raspi.o
	ar -r -c -s libraspi-lib.a raspi-lib.o


# PPC

sample-ppc.o: linux-lib.c lab1.h
	$(CROSS_COMPILE_PPC)$(CC) $(CFLAGS) $(CPPFLAGS) -o sample-ppc.o -c \
		sample-linux.c -I. -I/student/cmpt332/pthreads

ppc-lib.o: linux-lib.c lab1.h
	$(CROSS_COMPILE_PPC)$(CC) $(CFLAGS) $(CPPFLAGS) -o ppc-lib.o -c \
		linux-lib.c -I. -I/student/cmpt332/pthreads

libppc-lib.a: ppc-lib.o sample-ppc.o
	ar -r -c -s libppc-lib.a ppc-lib.o


clean:
	rm -r *.o *.a $(EXES)

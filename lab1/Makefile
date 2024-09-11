# Dami Adetula Ola746 11279065 CMPT 332

.PHONY: clean
CC = gcc-10
CFLAGS =-g
CPPFLAGS = -std=gnu90 -Wall -pedantic
LIBDIR = /student/cmpt332/pthreads/lib
EXECS = sample-linux

all: $(EXECS)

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


# Raspi


# PPC


clean:
	rm -r *.o *.a $(EXECS)

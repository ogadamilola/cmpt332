# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
UBCPTHREADS = /student/cmpt332/pthreads
CPPFLAGS = -I. -I/student/cmpt332/rtt/include -I/usr/include/tirpc
LLFLAGS = -L. -L$(UBCPTHREADS)/lib/Linuxx86_64/ -lpthreads -lRttUtils \
 -llist
CFLAGS = -g -std=gnu90 -Wall -Wextra -pedantic $(CPPFLAGS)


# Executables
all: liblist.a libMonitor.a reader-writer

# Build the list library
liblist.a: list_adders.o list_movers.o list_removers.o
	ar $(CFLAGS) rcs liblist.a list_adders.o list_movers.o list_removers.o

libMonitor.a: monitor.o
	ar $(CFLAGS) rcs libMonitor.a monitor.o

reader-writer: reader-writer.o reader-writer-monitor.o monitor.o list.h
	gcc $(CFLAGS) reader-writer.o reader-writer-monitor.o monitor.o -o \
 reader_writer $(LLFLAGS)

reader-writer.o: reader-writer.c monitor.h list.h
	gcc $(CFLAGS) -c reader-writer.c

reader-writer-monitor.o: reader-writer-monitor.c monitor.h list.h
	gcc $(CFLAGS) -c reader-writer-monitor.c

monitor.o: monitor.c monitor.h list.h
	gcc $(CFLAGS) -c monitor.c

clean:
	rm -f liblist.a libMonitor.a reader-writer reader-writer.o \
 reader-writer-monitor.o monitor.o



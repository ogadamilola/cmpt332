# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
<<<<<<< A2-Phase1/Makefile
UBCPTHREADS = /student/cmpt332/pthreads
CPPFLAGS = -I. -I$(UBCPTHREADS)
LLFLAGS = -L. -L$(UBCPTHREADS) -L$(UBCPTHREADS)/lib/Linuxx86_64/ -lpthreads \
-lstandards -los
CFLAGS = -std=gnu90 -Wall -Wextra -pedantic $(CPPFLAGS)
RTTHREADS = /student/cmpt332/rtt
TIRPC = /usr/include/tirpc

all: liblist.a libMonitor.a reader-writer

liblist.a: list_adders.o list_movers.o list_removers.o
	ar rcs liblist.a list_adders.o list_movers.o list_removers.o

libMonitor.a: monitor.o
	ar rcs libMonitor.a monitor.o

reader-writer: reader-writer.o reader-writer-monitor.o monitor.o list.h
	gcc $(CFLAGS) reader-writer.o reader-writer-monitor.o monitor.o -o \
 reader_writer $(LLFLAGS)

reader-writer.o: reader-writer.c monitor.h list.h reader-writer-monitor.h
	gcc $(CFLAGS) -c reader-writer.c

reader-writer-monitor.o: reader-writer-monitor.c monitor.h list.h
	gcc $(CFLAGS) -c reader-writer-monitor.c

monitor.o: monitor.c monitor.h list.h
	gcc $(CFLAGS) -c monitor.c

s-chat: s-chat.o
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-L$(RTTHREADS)/lib/Linuxx86_64 -ltirpc -o s-chat s-chat.o -lRtt	
s-chat.o: s-chat.c
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-c s-chat.c -I. -o s-chat.o

clean:
	rm -f *.o *.a s-chat
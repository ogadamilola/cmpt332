# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
UBCPTHREADS = /student/cmpt332/pthreads
CPPFLAGS = -I. -I$(UBCPTHREADS)
LLFLAGS = -L. -L$(UBCPTHREADS) -L$(UBCPTHREADS)/lib/Linuxx86_64/ -lpthreads \
	  -lstandards -los
CFLAGS = -std=gnu90 -Wall -Wextra -pedantic $(CPPFLAGS)
RTTHREADS = /student/cmpt332/rtt
TIRPC = /usr/include/tirpc

all: liblist.a libMonitor.a readers_writers

liblist.a: list_adders.o list_movers.o list_removers.o
	ar rcs liblist.a list_adders.o list_movers.o list_removers.o

libMonitor.a: monitor.o
	ar rcs libMonitor.a monitor.o

readers_writers: readers_writers.o reader_writer_monitor.o monitor.o list.h
	$(CC) $(CFLAGS) readers_writers.o reader_writer_monitor.o monitor.o -o \
 readers_writers $(LLFLAGS)

readers_writers.o: readers_writers.c monitor.h list.h reader_writer_monitor.h
	$(CC) $(CFLAGS) -c readers_writers.c

reader_writer_monitor.o: reader_write_monitor.c monitor.h list.h
	$(CC) $(CFLAGS) -c reader_writer_monitor.c

monitor.o: monitor.c monitor.h list.h
	$(CC) $(CFLAGS) -c monitor.c

s-chat: s-chat.o
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-L$(RTTHREADS)/lib/Linuxx86_64 -ltirpc -o s-chat s-chat.o -lRtt	
s-chat.o: s-chat.c
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-c s-chat.c -I. -o s-chat.o

clean:
	rm -f *.o *.a s-chat

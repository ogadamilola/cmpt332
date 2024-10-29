# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
UBCPTHREADS = /student/cmpt332/pthreads
CPPFLAGS = -I. -I$(UBCPTHREADS)
LLFLAGS = -L. -L$(UBCPTHREADS) -L$(UBCPTHREADS)/lib/Linuxx86_64/ -lpthreads
CFLAGS = -std=gnu90 -Wall -Wextra -pedantic $(CPPFLAGS)
RTTHREADS = /student/cmpt332/rtt
TIRPC = /usr/include/tirpc

all: reader_writer_test liblist.a libMonitor.a dining_philosopher_test

liblist.a: list_adders.o list_movers.o list_removers.o
	ar rcs liblist.a list_adders.o list_movers.o list_removers.o

libMonitor.a: Monitor.o
	ar rcs libMonitor.a Monitor.o

reader_writer_test: reader_writer.o reader_writer_monitor.o liblist.a \
	libMonitor.a
	gcc $(CFLAGS) reader_writer.o reader_writer_monitor.o -o \
 	reader_writer_test $(LLFLAGS) -lMonitor -llist

reader_writer.o: reader_writer.c Monitor.h list.h reader_writer_monitor.h
	$(CC) $(CFLAGS) -c reader_writer.c -o reader_writer.o

reader_writer_monitor.o: reader_writer_monitor.c Monitor.h list.h
	$(CC) $(CFLAGS)  -c reader_writer_monitor.c -o reader_writer_monitor.o

dining_philosopher_test: dining_philosopher.o dining_philosopher_monitor.o liblist.a libMonitor.a
	gcc $(CFLAGS) dining_philosopher.o dining_philosopher_monitor.o -o \
 	dining_philosopher_test $(LLFLAGS) -lMonitor -llist

dining_philosopher.o: dining_philosopher.c Monitor.h list.h dining_philosopher_monitor.h
	$(CC) $(CFLAGS) -c dining_philosopher.c -o dining_philosopher.o

dining_philosopher_monitor.o: dining_philosopher_monitor.c Monitor.h list.h
	$(CC) $(CFLAGS)  -c dining_philosopher_monitor.c -o dining_philosopher_monitor.o

Monitor.o: Monitor.c Monitor.h list.h
	$(CC) $(CFLAGS) -c Monitor.c -o Monitor.o

list_adders.o: list_adders.c list.h
	$(CC) $(CFLAGS) -c list_adders.c -I. -o list_adders.o

list_movers.o: list_movers.c list.h
	$(CC) $(CFLAGS) -c list_movers.c -I. -o list_movers.o

list_removers.o: list_removers.c list.h
	$(CC) $(CFLAGS) -c list_removers.c -I. -o list_removers.o

s-chat: s-chat.o
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-L$(RTTHREADS)/lib/Linuxx86_64 -ltirpc -o s-chat s-chat.o -lRtt
s-chat.o: s-chat.c
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-c s-chat.c -I. -o s-chat.o

clean:
	rm -f *.o *.a s-chat readers_writers reader_writer_test

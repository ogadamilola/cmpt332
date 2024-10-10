# Dami Adetula ola746 11279065

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90
LIB = liblist.a
RTTHREADS = /student/cmpt332/rtt
TIRPC = /usr/include/tirpc

reader-writer: reader-writer.o reader-writer-monitor.o liblist.a libMonitor.a
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
		-L$(RTTHREADS)/lib/Linuxx86_64 -ltirpc -o s-chat s-chat.o \
	       	-lRtt -lmonitor -llist
libMonitor.a: monitor.o
	ar rcs libmonitor.a monitor.o

reader-writer-monitor.o: reader-writer-monitor.c monitor.h list.h
	$(CC) $(CFLAGS) -c reader-writer-monitor.c -o reader-writer-monitor.o

reader-writer.o: reader-writer.c list.h
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-c reader-writer.c -I. -o reader-writer.o

monitor.o: monitor.c monitor.h list.h
	$(CC) $(CFLAGS) I$(RTTHREADS)/include -I$(TIRPC) \
		-c monitor.c -o monitor.o
# Clean
clean:
	rm -f *.o reader-writer


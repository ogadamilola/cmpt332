# Dami Adetula ola746 11279065

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90
LIB = liblist.a
RTTHREADS = /student/cmpt332/rtt
TIRPC = /usr/include/tirpc

s-chat: s-chat.o
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-L$(RTTHREADS)/lib/Linuxx86_64 -ltirpc -o s-chat s-chat.o -lRtt	
reader-writer.o: reader-writer.c list.h
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-c reader-writer.c -I. -o reader-writer.o
# Clean
clean:
	rm -f *.o reader-writer


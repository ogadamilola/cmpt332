# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90
#LIB = liblist.a
RTTHREADS = /student/cmpt332/rtt
TIRPC = /usr/include/tirpc

# Executables

# Build the list library
# $(LIB): list_adders.o list_movers.o list_removers.o
#	ar rcs $(LIB) list_adders.o list_movers.o list_removers.o

# list_adders.o: list_adders.c list.h
#	$(CC) $(CFLAGS) -c list_adders.c -I. -o list_adders.o

# list_movers.o: list_movers.c list.h
#	$(CC) $(CFLAGS) -c list_movers.c -I. -o list_movers.o

# list_removers.o: list_removers.c list.h
#	$(CC) $(CFLAGS) -c list_removers.c -I. -o list_removers.o


s-chat: s-chat.o
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-L$(RTTHREADS)/lib/Linuxx86_64 -ltirpc -o s-chat s-chat.o -lRtt	
s-chat.o: s-chat.c
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-c s-chat.c -I. -o s-chat.o

# Clean
clean:
	rm -f *.o *.a s-chat

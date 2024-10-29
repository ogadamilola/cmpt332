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

ARCH := $(shell uname -m | tr -d '\n')

ifeq ($(ARCH), x86_64)
    LIBDIR = $(RTTHREADS)/lib/Linuxx86_64/
    ARCH_FLAGS = -L$(LIBDIR) -lRtt -lRttUtils -ltirpc -llist
    BUILD_READER_WRITER = yes
else ifeq ($(ARCH), ppc)
    LIBDIR = $(RTTHREADS)/lib/Linuxppc/
    ARCH_FLAGS = -L$(LIBDIR) -lRtt -lRttUtils -ltirpc -llist
    BUILD_READER_WRITER = no
else ifeq ($(ARCH), armv7l)
    LIBDIR = $(RTTHREADS)/lib/Linuxarmv7l/
    ARCH_FLAGS = -L$(LIBDIR) -lRtt -lRttUtils -ltirpc -llist
    BUILD_READER_WRITER = no
else
    $(error Unsupported architecture: $(ARCH))
endif

ifeq ($(BUILD_READER_WRITER), yes)
all: reader_writer_test liblist.a libMonitor.a s-chat dining_philosopher_test
else
all: liblist.a s-chat
endif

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

s-chat: s-chat.o liblist.a
	$(CC) $(CFLAGS) -o s-chat s-chat.o $(ARCH_FLAGS) -L.
s-chat.o: s-chat.c
	$(CC) $(CFLAGS) -I$(RTTHREADS)/include -I$(TIRPC) \
	       	-c s-chat.c -o s-chat.o
clean:
	rm -f *.o *.a s-chat readers_writers reader_writer_test dining_philosopher_test

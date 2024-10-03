# Dami Adetula ola746 11279065

.PHONY: clean

CC = gcc
CFLAGS = -g -pthread -std=gnu90 -Wall -Wextra -pedantic
UBCPTHREADS = /student/cmpt332/pthreads

barbershop: Lab3.synchproblem.o Lab3.testsynchproblem.o
	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -L$(UBCPTHREADS)/lib/Linuxx86_64 -o \
	       	barbershop Lab3.synchproblem.o Lab3.testsynchproblem.o -lpthreads

Lab3.synchproblem.o: Lab3.synchproblem.c barbershop.h
	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -c Lab3.synchproblem.c \
	       -I. -o Lab3.synchproblem.o 

Lab3.testsynchproblem.o: Lab3.testsynchproblem.c barbershop.h
	$(CC) $(CFLAGS) -I$(UBCPTHREADS) -c Lab3.testsynchproblem.c -I. \
		-o Lab3.testsynchproblem.o
clean:
	rm -f *.o barbershop


# Dami Adetula ola746 11279065

.PHONY: clean

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90

sim: sim.o
	$(CC) $(CFLAGS) -o sim sim.o -lm

sim.o: sim.c
	$(CC) $(CFLAGS) -c sim.c -I. -o sim.o
# Clean
clean:
	rm -f *.o sim


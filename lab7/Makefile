# Zach Sousa
# Zss473
# 11302839

CC = gcc
CFLAGS = -g
CPPFLAGS = -c -std=gnu90 -Wall -Wextra -pedantic -g
LFLAGS = -lm

pagerep-sim: pagerep-sim.o
	$(CC) $(CFLAGS) pagerep-sim.o -o pagerep-sim $(LFLAGS)

pagerep-sim.o: pagerep-sim.c
	$(CC) $(CPPFLAGS) pagerep-sim.c -o pagerep-sim.o

clean:
	rm -f *.o pagerep-sim
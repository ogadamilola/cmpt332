# Zach Sousa
# Zss473
# 11302839

# Keven Kelly
# Klk808
# 11243173

CC = gcc
CFLAGS = -g
CPPFLAGS = -c -std=gnu90 -Wall -Wextra -pedantic -g
LFLAGS = -lm

sim: sim.o
	$(CC) $(CFLAGS) sim.o -o sim $(LFLAGS)

sim.o: sim.c
	$(CC) $(CPPFLAGS) sim.c -o sim.o

clean:
	rm -f *.o sim

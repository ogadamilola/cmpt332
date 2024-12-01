# Zach Sousa
# Zss473
# 11302839

CC = gcc
CPPFLAGS = -std=gnu90 -Wall -Wextra -pedantic -g

obj-m += pipe-driver.o

all:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) modules
	make driver-PC

driver-PC: driver-PC.c
	$(CC) $(CPPFLAGS) -o driver-PC driver-PC.c

clean:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) clean
	rm -f driver-PC

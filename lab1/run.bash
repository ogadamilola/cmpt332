#!/bin/bash
#Zach Sousa
#ZSS473
#11302839

OS=$(uname -s -m)

if [ $# -ne 1 ]; then
	echo Wrong num of arguments
	exit 1
fi

if [ "$OS" = "Linux x86_64" ] 
then
	./sample-linux $1
elif [ "$OS" = "Linux armv7l" ] 
then
	./sample-linux-arm $1
elif [ "$OS" = "Linux ppc" ] 
then
	./sample-linux-ppc $1
else
	echo No Bin Available
fi


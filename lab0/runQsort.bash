#!/bin/bash
#Zach Sousa
#ZSS473
#11302839

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 sortType inputFileName"
    exit 1
fi

sortType=$1
inputFileName=$2

./myQsort "$sortType" < "$inputFileName"


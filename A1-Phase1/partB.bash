#!/bin/bash

# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

if [ "$#" -ne 2 ]; then
        echo "Error: wrong number of arguments."
        exit 1
fi

version="$1"
inputFile="$2"

while read -r threads deadline size; do
    if ! [[ "$threads" =~ ^[0-9]+$ ]] || ! [[ "$deadline" =~ ^[0-9]+$ ]] || ! [[ "$size" =~ ^[0-9]+$ ]]; then
            echo "Error: input must be integers"
            exit 1
    fi

    if [ "$version" == "partA1" ]; then
            if [[ "$(uname -s)" == "CYGWIN"* || "$(uname -s)" == "MINGW"* ]]; then
            ./partA1 "$threads" "$deadline" "$size"
        else
            echo "partA1 is only for Windows."
            echo "You are on $(uname -s)"
        fi
    elif [ "$version" == "partA2" ]; then
        ./partA2 "$threads" "$deadline" "$size"
    elif [ "$version" == "partA3" ]; then
        ./partA3 "$threads" "$deadline" "$size"
    elif [ "$version" == "partA4" ]; then
        ./partA4 "$threads" "$deadline" "$size"
    else
        echo "Not a program"
    fi

done < "$inputFile"

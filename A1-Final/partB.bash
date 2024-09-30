#!/bin/bash

# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839


OS=`uname`
PROG="part$1"
INT='^[1-9][0-9]*$'

checkArgs() {
    if ! [[ $# == 3 && $1 =~ $INT && $2 =~ $INT && $3 =~ $INT ]]; then
        echo "Invalid arguments. Please provide 3 positive integers."
        return 1
    elif [ $1 -gt $MAX_THREADS ] || [ $2 -gt $MAX_DEADLINE ] || \ 
	 [ $3 -gt $MAX_SIZE ]; then
        echo "Error: Arguments exceed allowed upper bounds."
        return 1
    else
        return 0
    fi
}

main() {
    while read -p "THREADS DEADLINE SIZE > " num_threads deadline size; do
        # Call checkArgs to validate input
        checkArgs $num_threads $deadline $size
        if [ $? -eq 0 ]; then
            # Placeholder for program execution
            ./$PROG $num_threads $deadline $size
        fi
    done
}

invalidInput() {
    echo "Error: invalid input. Exiting."
    exit 1
}

if [ $# -eq 1 ]; then
    # Check if the OS matches what part the user is trying to run
    if [[ $OS =~ MINGW* && $1 == "partA1" ]]; then
        main
    elif [[ $OS =~ "Linux" ]] && [[ $1 =~ partA[2-4] ]]; then
        main
    else
        invalidInput
    fi
else
    invalidInput
fi

exit 0

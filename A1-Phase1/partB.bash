#!/bin/bash

# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839


OS = `uname`
PROG = part$1
INT='^[1-9][0-9]*$'

checkArgs() {
    if ! [[ $# == 3 && $1 =~ $INT && $2 =~ $INT && $3 =~ $INT ]]; then
        echo "Invalid arguments. Please provide 3 positive integers."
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
            echo "Got to procedure $PROG with THREADS=$num_threads, \
		    DEADLINE=$deadline, SIZE=$size"
        fi
    done
}

invalidInput() {
    echo "Error: invalid input. Exiting."
    exit 1
}

if [ $# -eq 1 ]; then
    # Check if the OS matches what part the user is trying to run
    if [[ $OS =~ MINGW* && $1 == "A1" ]]; then
        main
    elif ! [[ $OS =~ MINGW* ]] && [[ $1 =~ A[2-4] ]]; then
        main
    else
        invalidInput
    fi
else
    invalidInput
fi

exit 0

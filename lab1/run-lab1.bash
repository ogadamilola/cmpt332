#! /bin/bash

# Dami Adetula Ola746 11279065 CMPT 332 Lab 1


# Check if at least one argument is provided
if [ "$#" -lt 1 ]; then
    echo "No arguments provided"
    exit 1
fi

# Determine executable to run based on the first argument
case $1 in
    linux)
        EXE="./sample-linux"
        ;;
    x86_64)
        EXE="./sample-x86_64"
        ;;
    arm)
        EXE="./sample-arm"
        ;;
    ppc)
        EXE="./sample-ppc"
        ;;
    *)
        echo "Error: Invalid architecture specified"
        exit 1
        ;;
esac

# Run the correct executable and pass all remaining arguments
$EXE "${@:2}"


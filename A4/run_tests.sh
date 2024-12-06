#!/bin/bash

# Dami Adetula ola746 11279065
# Zach Sousa zss473 11302839

# Ensure the script stops on errors
set -e

# Function to run a single test
run_test() {
    local wordSize=$1
    local numThreads=$2
    local pageSize=$3
    local memorySize=$4
    local totalPages=$5
    local numOperations=$6
    local maxMemoryFrames=$7
    local skew=$8

    echo "Running test with parameters:" >> PartA.results.txt
    echo "WORD_SIZE=$wordSize, NUM_THREADS=$numThreads" >> PartA.results.txt
    echo "PAGE_SIZE=$pageSize, MEMORY_SIZE=$memorySize" >> PartA.results.txt
    echo "TOTAL_PAGES=$totalPages" >> PartA.results.txt
    echo "NUM_OPERATIONS=$numOperations" >> PartA.results.txt
    echo "MAX_MEMORY_FRAMES=$maxMemoryFrames, Skew=$skew" >> PartA.results.txt



    # Set environment variables for the program
    export WORD_SIZE=$wordSize
    export NUM_THREADS=$numThreads
    export PAGE_SIZE=$pageSize
    export MEMORY_SIZE=$memorySize
    export TOTAL_PAGES=$totalPages
    export NUM_OPERATIONS=$numOperations
    export MAX_MEMORY_FRAMES=$maxMemoryFrames
    export SKEW=$skew

    # Run the program
    ./pageReplacementSim

}

# Test cases
run_test 4 1 32 128 10 5 8 1.0
run_test 4 2 64 256 15 10 16 1.5
run_test 4 4 128 512 20 20 32 2.0
run_test 4 3 64 256 10 15 8 0.8
run_test 4 5 128 512 30 25 16 1.2
run_test 8 2 256 1024 40 50 64 2.5
run_test 8 6 512 2048 50 100 128 3.0
run_test 4 8 64 128 10 10 4 0.5

echo "All tests completed. Check PartA.results.txt for output."


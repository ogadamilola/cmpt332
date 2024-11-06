#!/bin/bash

# Dami Adetula ola746 11279065 Lab 7

OUTPUT="output.txt"

> "$OUTPUT_FILE"

declare -a test_cases=(
    "./sim 3 2 10"      # Small Input Test with Frequent Accesses
    "./sim 5 3 20"      # Random Access Pattern
    "./sim 4 2 15"      # High Frequency of Writes
    "./sim 10 3 50"     # All Pages Frequently Accessed
)

# Run
for test_case in "${test_cases[@]}"
do
    echo "Running: $test_case" | tee -a "$OUTPUT"
    $test_case >> "$OUTPUT" 2>&1
    echo -e "\n---\n" >> "$OUTPUT"
done

echo "All test cases executed."


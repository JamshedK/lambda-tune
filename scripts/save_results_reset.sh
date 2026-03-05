#!/bin/bash

# Script to save results and reset working directories
# Usage: ./save_results_reset.sh <run_number>

run_number=$1

if [ -z "$run_number" ]; then
    echo "Error: run_number not provided"
    echo "Usage: ./save_results_reset.sh <run_number>"
    exit 1
fi

# Create destination directory for this test run
dest_dir="final_data/tpch/increase_queries/440_queries_1gb/test_${run_number}"
mkdir -p ${dest_dir}

echo "Saving results for run ${run_number}..."

# Move configs from new_config to final_data
if [ -d "new_config" ] && [ "$(ls -A new_config)" ]; then
    cp -r new_config/* ${dest_dir}/
    echo "Moved configs to ${dest_dir}/"
    rm -rf new_config/*
    echo "Cleared new_config directory"
fi

# Move and rename reports.json
if [ -f "test/reports.json" ]; then
    cp test/reports.json ${dest_dir}/reports_${run_number}.json
    echo "Moved reports.json to ${dest_dir}/reports_${run_number}.json"
fi

# Clear test folder
if [ -d "test" ]; then
    rm -rf test/*
    echo "Cleared test directory"
fi

echo "Results saved and directories reset for run ${run_number}"

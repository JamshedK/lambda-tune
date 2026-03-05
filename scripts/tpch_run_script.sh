#!/bin/bash

# Create necessary directories
mkdir -p logs
mkdir -p final_data/tpch/increase_queries/440_queries_1gb

# Function to run lambda-tune with timing - SYNCHRONOUS (wait for completion)
run_lambdatune() {
    local run_number=$1
    local logfile="logs/lambdatune_run${run_number}.log"
    
    echo "Current directory: $(pwd)"
    echo "Log file path: $logfile"
    
    echo "Starting Lambda-Tune run ${run_number} at $(date)" > $logfile
    echo "Start time: $(date '+%Y-%m-%d %H:%M:%S')" >> $logfile
    echo "Start time (Unix): $(date +%s)" >> $logfile
    
    # Set PYTHONPATH
    export PYTHONPATH=$PWD

    # Run PostgreSQL recovery script to reset state
    echo "Running PostgreSQL recovery script..." | tee -a $logfile
    scripts/recover_postgres.sh >> $logfile 2>&1
    
    # Run lambda-tune synchronously (no nohup, no &) - wait for completion
    python lambdatune/run_lambdatune.py \
        --configs new_config \
        --memory 32 \
        --cores 4 \
        --out ./test \
        --system POSTGRES \
        --benchmark tpch \
        --config_gen true >> $logfile 2>&1
    
    local exit_code=$?
    echo "End time: $(date '+%Y-%m-%d %H:%M:%S')" >> $logfile
    echo "End time (Unix): $(date +%s)" >> $logfile
    echo "Finished Lambda-Tune run ${run_number} at $(date). Exit code: $exit_code" >> $logfile
    
    # Call save_results_reset.sh script
    scripts/save_results_reset.sh ${run_number} | tee -a $logfile
    echo "Completed Lambda-Tune run ${run_number}" | tee -a $logfile
}

# Kill any existing lambda-tune processes
pkill -f "run_lambdatune.py" 2>/dev/null

echo "Starting sequential Lambda-Tune optimization runs..."

# Run each optimization sequentially - one completes before the next starts
run_lambdatune 1
run_lambdatune 2
run_lambdatune 3
# run_lambdatune 4
# run_lambdatune 5

echo "All Lambda-Tune runs completed! Check logs in logs/"

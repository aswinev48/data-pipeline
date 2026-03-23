#!/bin/bash

LOG_FILE="../logs/pipeline.log"
DATA_URL="https://people.sc.fsu.edu/~jburkardt/data/csv/airtravel.csv"
RAW_FILE="../data/raw.csv"

echo "===== Pipeline started at $(date) =====" >> $LOG_FILE

# Step 1: Check dependencies
command -v curl >/dev/null 2>&1 || { echo "curl not installed" >> $LOG_FILE; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "python3 not installed" >> $LOG_FILE; exit 1; }

# Step 2: Setup virtual environment
if [ ! -d "../venv" ]; then
    echo "Creating virtual environment..." >> $LOG_FILE
    python3 -m venv ../venv
fi

source ../venv/bin/activate

# Step 3: Install requirements
pip install -r ../requirements.txt >> $LOG_FILE 2>&1

# Step 4: Download CSV
echo "Downloading data..." >> $LOG_FILE
curl -o $RAW_FILE $DATA_URL

if [ $? -ne 0 ]; then
    echo "Download failed!" >> $LOG_FILE
    exit 1
fi

# Step 5: Run Python processing
echo "Processing data..." >> $LOG_FILE
python process.py >> $LOG_FILE 2>&1

if [ $? -ne 0 ]; then
    echo "Python processing failed!" >> $LOG_FILE
    exit 1
fi

echo "===== Pipeline completed at $(date) =====" >> $LOG_FILE

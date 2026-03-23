#!/bin/bash

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG_FILE="$BASE_DIR/logs/pipeline.log"
DATA_DIR="$BASE_DIR/data"
RAW_FILE="$DATA_DIR/raw.csv"

DATA_URL="https://people.sc.fsu.edu/~jburkardt/data/csv/airtravel.csv"

echo "===== Pipeline started at $(date) =====" >> $LOG_FILE

# Check dependencies
command -v curl >/dev/null || { echo "curl not installed" >> $LOG_FILE; exit 1; }
command -v python3 >/dev/null || { echo "python3 not installed" >> $LOG_FILE; exit 1; }

# Create venv if not exists
if [ ! -d "$BASE_DIR/venv" ]; then
    echo "Creating virtual environment..." >> $LOG_FILE
    python3 -m venv "$BASE_DIR/venv"
fi

# Activate venv
source "$BASE_DIR/venv/bin/activate"

# Install dependencies
pip install -r "$BASE_DIR/requirements.txt" >> $LOG_FILE 2>&1

# Download CSV
echo "Downloading data..." >> $LOG_FILE
mkdir -p "$DATA_DIR"
curl -o "$RAW_FILE" "$DATA_URL"

if [ $? -ne 0 ]; then
    echo "Download failed!" >> $LOG_FILE
    exit 1
fi

# Run Python script
echo "Processing data..." >> $LOG_FILE
python "$BASE_DIR/scripts/process.py" >> $LOG_FILE 2>&1

if [ $? -ne 0 ]; then
    echo "Processing failed!" >> $LOG_FILE
    exit 1
fi

echo "===== Pipeline completed at $(date) =====" >> $LOG_FILE

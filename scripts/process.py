import pandas as pd
import json
import logging
import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_DIR = os.path.join(BASE_DIR, "data")
LOG_FILE = os.path.join(BASE_DIR, "logs", "pipeline.log")

logging.basicConfig(
    filename=LOG_FILE,
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)

try:
    raw_file = os.path.join(DATA_DIR, "raw.csv")
    cleaned_file = os.path.join(DATA_DIR, "cleaned.csv")
    summary_file = os.path.join(DATA_DIR, "summary.json")

    df = pd.read_csv(raw_file)

    # Clean column names
    df.columns = df.columns.str.strip().str.lower()

    # Convert numeric columns
    for col in df.columns[1:]:
        df[col] = pd.to_numeric(df[col], errors='coerce')

    # Drop missing values
    df = df.dropna()

    # Save cleaned CSV
    df.to_csv(cleaned_file, index=False)

    # Create summary
    summary = {
        "total_rows": len(df),
        "columns": list(df.columns),
        "mean_values": df.mean(numeric_only=True).to_dict()
    }

    with open(summary_file, "w") as f:
        json.dump(summary, f, indent=4)

    logging.info("Processing completed successfully")

except Exception as e:
    logging.error(f"Error: {e}")
    exit(1)

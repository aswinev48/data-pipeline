import pandas as pd
import json
import logging

logging.basicConfig(
    filename="../logs/pipeline.log",
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)

try:
    df = pd.read_csv("../data/raw.csv")

    # Clean column names
    df.columns = df.columns.str.strip().str.lower()

    # Example transformation:
    # Convert month column to lowercase
    df['month'] = df['month'].str.lower()

    # Convert numeric columns
    for col in df.columns[1:]:
        df[col] = pd.to_numeric(df[col], errors='coerce')

    # Drop rows with missing values
    df = df.dropna()

    # Save cleaned CSV
    df.to_csv("../data/cleaned.csv", index=False)

    # Generate summary
    summary = {
        "total_rows": len(df),
        "columns": list(df.columns),
        "mean_values": df.mean(numeric_only=True).to_dict()
    }

    with open("../data/summary.json", "w") as f:
        json.dump(summary, f, indent=4)

    logging.info("Processing completed successfully")

except Exception as e:
    logging.error(f"Error processing data: {e}")
    exit(1)

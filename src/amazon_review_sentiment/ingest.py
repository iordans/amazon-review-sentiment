import argparse
from pathlib import Path
import amazon_review_sentiment.connect as conn

try:
    Path("data/samples/test").mkdir(
        parents=True, exist_ok=True  # False
    )
except FileExistsError as e:
    # Runs if the directory already exists AND exist_ok=False (stores error details in 'e')
    print(f"Folder already exists: {e}")
    

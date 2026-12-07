#!/usr/bin/env bash

set -euo pipefail

echo "Step 1: Ingest data"

uv run python \
    -m amazon_review_sentiment.ingest

echo "Step 2: Exploratory data analysis"

uv run python \
    -m amazon_review_sentiment.eda

echo "Step 3: Generate sample"
uv run python \
    -m amazon_review_sentiment.sample

echo "Step 4: Train classical models"
uv run python -m amazon_review_sentiment.train

echo "Step 5: Evaluate models"
uv run python -m amazon_review_sentiment.evaluate --model logistic_regression
uv run python -m amazon_review_sentiment.evaluate --model lightgbm

echo "Step 6: Run tests"
uv run pytest -v

echo "***** Pipeline completed *****"


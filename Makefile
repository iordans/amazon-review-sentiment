.PHONY: setup download ingest eda sample train online \
        transformer evaluate test lint format mlflow

setup:
	uv sync --locked

.download:
	bash scripts/download_data.sh

ingest:
	uv run python -m amazon_review_sentiment.ingest

eda:
	uv run python -m amazon_review_sentiment.eda

sample:
	uv run python -m amazon_review_sentiment.sample

train:
	uv run python -m amazon_review_sentiment.train

.online:
	uv run python -m amazon_review_sentiment.train_online

.transformer:
	uv sync --extra deep-learning
	uv run python -m amazon_review_sentiment.train_transformer

MODEL ?= logistic_regression

evaluate:
	uv run python -m amazon_review_sentiment.evaluate --model $(MODEL)

test:
	uv run pytest -v --cov=amazon_review_sentiment

lint:
	uv run ruff check .

format:
	uv run ruff format .

mlflow:
	uv run mlflow ui --backend-store-uri sqlite:///mlflow.db

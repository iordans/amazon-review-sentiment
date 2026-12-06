# Reference only: run selected blocks individually, NOT this entire file.

# Block 001 | 4. Install the necessary system software
# Assuming Homebrew is installed:
brew install uv git gh awscli

# Block 002 | 4. Install the necessary system software
# On Apple Silicon, verify that native ARM versions are being used:
arch
brew --prefix
which uv
file "$(which uv)"

# Block 004 | 4. Install the necessary system software
# Ubuntu Linux or AWS EC2
sudo apt update
sudo apt install -y git curl unzip gh

curl -LsSf https://astral.sh/uv/install.sh | sh

source "$HOME/.local/bin/env"

# Block 005 | 4. Install the necessary system software
# Verify installations
uv --version
git --version
aws --version
gh --version

# Block 006 | 5. Create a Python project using uv
# 5. Create a Python project using uv
mkdir amazon-review-sentiment
cd amazon-review-sentiment

uv init --package --python 3.12

uv python install 3.12
uv python pin 3.12

uv venv --python 3.12

source .venv/bin/activate

# Block 007 | 5. Create a Python project using uv
# Verify the environment:
uv run python -c "
import sys
import platform

print(sys.executable)
print(sys.version)
print(platform.machine())
"

# Block 008 | 5. Create a Python project using uv
# Install project dependencies
uv add \
    numpy \
    pandas \
    polars \
    pyarrow \
    duckdb \
    boto3 \
    scikit-learn \
    scipy \
    matplotlib \
    seaborn \
    lightgbm \
    joblib \
    mlflow \
    pyyaml

# Block 009 | 5. Create a Python project using uv
# Add deep learning as an optional dependency group:
uv add --optional deep-learning \
    torch \
    transformers \
    datasets \
    accelerate

# Block 010 | 5. Create a Python project using uv
# Install development and testing packages:
uv add --dev \
    pytest \
    pytest-cov \
    ruff \
    moto \
    jupyterlab \
    ipykernel

# Block 011 | 5. Create a Python project using uv
# Synchronize the environment:
uv sync

# Block 012 | 5. Create a Python project using uv
# To include the deep learning dependencies:
uv sync --extra deep-learning

# Block 014 | 6. Project directory structure
# Create the directories:
mkdir -p \
    .github/workflows \
    configs \
    data/{raw,processed,samples} \
    notebooks \
    tests/{unit,integration,fixtures} \
    scripts \
    reports/figures \
    models

# Block 017 | 8. Configure AWS access
# For local development:
aws configure sso
aws sso login --profile reviews-dev

export AWS_PROFILE=reviews-dev
export AWS_REGION=us-east-1

# Block 018 | 8. Configure AWS access
# Verify authentication:
aws sts get-caller-identity

# Block 019 | 8. Configure AWS access
# Set the data location:
export REVIEWS_S3_URI="s3://YOUR-BUCKET/amazon-reviews/tsv/"

# Block 020 | 8. Configure AWS access
# Inspect the dataset:
aws s3 ls "$REVIEWS_S3_URI" \
    --recursive \
    --human-readable \
    --summarize

# Block 021 | 8. Configure AWS access
# Download one product category for initial development:
aws s3 cp \
    "${REVIEWS_S3_URI}amazon_reviews_us_Electronics_v1_00.tsv.gz" \
    data/raw/

# Block 022 | 8. Configure AWS access
# Inspect the first five lines without decompressing the entire file to disk:
gzip -dc data/raw/amazon_reviews_us_Electronics_v1_00.tsv.gz \
    | head -n 5

# Block 024 | 8. Configure AWS access
# Make it executable:
chmod +x scripts/download_data.sh

# Block 025 | 8. Configure AWS access
# Run it only if sufficient local disk space is available:
./scripts/download_data.sh

# Block 027 | 10. Convert raw data into Parquet
# Execute locally:
uv run python -m amazon_review_sentiment.ingest

# Block 028 | 10. Convert raw data into Parquet
# Alternatively, read directly from S3:
uv run python -m amazon_review_sentiment.ingest \
    --source "${REVIEWS_S3_URI}*.tsv.gz" \
    --output data/processed/reviews

# Block 040 | 12. Create the EDA module
# Run the EDA:
uv run python -m amazon_review_sentiment.eda

# Block 048 | 21. Classical model training script
# Run:
uv run python -m amazon_review_sentiment.train

# Block 049 | 21. Classical model training script
# Launch MLflow:
uv run mlflow ui \
    --backend-store-uri sqlite:///mlflow.db \
    --host 127.0.0.1 \
    --port 5000

# Block 051 | 22. Feature hashing and online learning for massive datasets
# Run:
uv run python -m amazon_review_sentiment.train_online

# Block 053 | 23. Fine-tuning DistilBERT
# Run:
uv sync --extra deep-learning

uv run python \
    -m amazon_review_sentiment.train_transformer

# Block 054 | 23. Fine-tuning DistilBERT
# Check GPU availability
uv run python -c "
import torch

print('CUDA:', torch.cuda.is_available())
print('MPS:', torch.backends.mps.is_available())
"

# Block 056 | 25. Final test-set evaluation
# Example:
uv run python -m amazon_review_sentiment.evaluate \
    --model logistic_regression

# Block 062 | 34. Run tests and code quality checks
# Run all tests:
uv run pytest -v

# Block 063 | 34. Run tests and code quality checks
# Run only unit tests:
uv run pytest tests/unit -v

# Block 064 | 34. Run tests and code quality checks
# Run only integration tests:
uv run pytest tests/integration -v

# Block 065 | 34. Run tests and code quality checks
# Generate a coverage report:
uv run pytest \
    --cov=amazon_review_sentiment \
    --cov-report=term-missing \
    --cov-report=html

# Block 066 | 34. Run tests and code quality checks
# Check formatting and linting:
uv run ruff check .
uv run ruff format --check .

# Block 067 | 34. Run tests and code quality checks
# Automatically fix supported linting issues and format the code:
uv run ruff check --fix .
uv run ruff format .

# Block 071 | 36. Pipeline execution script
# Execute:
chmod +x scripts/run_pipeline.sh

./scripts/run_pipeline.sh

# Block 073 | 37. Create a Makefile
# Now the entire project can be operated using commands such as:
make setup
make download
make ingest
make eda
make sample
make train
make test
make evaluate MODEL=logistic_regression

# Block 075 | 40. Initialize Git
# 40. Initialize Git
git init -b main

# Block 076 | 40. Initialize Git
# Configure Git if necessary:
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"

# Block 077 | 40. Initialize Git
# Inspect files:
git status

# Block 078 | 40. Initialize Git
# Create the first commit:
git add .

git commit -m "Initialize Amazon Reviews sentiment project"

# Block 079 | 41. Create the GitHub repository
# Authenticate using GitHub CLI:
gh auth login

# Block 080 | 41. Create the GitHub repository
# Create a private GitHub repository and push the local project:
gh repo create amazon-review-sentiment \
    --private \
    --source=. \
    --remote=origin \
    --push

# Block 081 | 41. Create the GitHub repository
# Verify the remote:
git remote -v

# Block 082 | 41. Create the GitHub repository
# Open the repository:
gh repo view --web

# Block 083 | 42. Feature branch development workflow
# For example, to add the transformer model:
git switch -c feature/distilbert

# Block 084 | 42. Feature branch development workflow
# After implementing the model:
git add src/ tests/ pyproject.toml uv.lock

git commit -m "Add DistilBERT sentiment classifier"

git push -u origin feature/distilbert

# Block 085 | 42. Feature branch development workflow
# Create a pull request:
gh pr create \
    --title "Add DistilBERT classifier" \
    --body "Adds transformer training and evaluation."

# Block 086 | 42. Feature branch development workflow
# After review and successful CI checks:
gh pr merge --squash --delete-branch

git switch main

git pull origin main

# Block 087 | 42. Feature branch development workflow
# Create a versioned release:
git tag -a v1.0.0 \
    -m "First sentiment classification release"

git push origin v1.0.0

# Block 089 | 43. Automated testing workflow
# Before pushing:
uv run ruff check --fix .
uv run ruff format .
uv run pytest -v

git add .

git commit -m "Add automated CI testing"

git push

# Block 090 | 43. Automated testing workflow
# Check GitHub Actions execution:
gh run list

gh run watch

# Block 092 | 44. Create a command-line prediction application
# Run:
uv run python -m amazon_review_sentiment.predict \
    --headline "Excellent product" \
    --body "Very good quality and fast delivery."

# Block 094 | 45. Optional FastAPI deployment
# Install the additional dependencies:
uv add fastapi uvicorn

# Block 096 | 45. Optional FastAPI deployment
# Launch the application:
uv run uvicorn \
    amazon_review_sentiment.api:app \
    --host 127.0.0.1 \
    --port 8000

# Block 097 | 45. Optional FastAPI deployment
# Test the API:
curl -X POST \
    http://127.0.0.1:8000/predict \
    -H "Content-Type: application/json" \
    -d '{
        "headline": "Disappointing",
        "body": "Stopped working after two days."
    }'


# Block 098 | 47. Run the project on EC2
# Connect to the instance:
ssh -i your-key.pem ubuntu@YOUR-EC2-HOST

# Block 099 | 47. Run the project on EC2
# Clone the repository after configuring GitHub authentication:
git clone \
    git@github.com:YOUR-USERNAME/amazon-review-sentiment.git

cd amazon-review-sentiment

# Block 100 | 47. Run the project on EC2
# Create the environment:
uv python install 3.12

uv sync --locked

# Block 101 | 47. Run the project on EC2
# Run the pipeline:
export REVIEWS_S3_URI="s3://YOUR-BUCKET/amazon-reviews/tsv/"

make download
make ingest
make eda
make sample
make train

# Block 102 | 47. Run the project on EC2
# For long-running processes, use tmux:
sudo apt install tmux

tmux new -s training

# Block 103 | 47. Run the project on EC2
# Then:
make train 2>&1 | tee training.log

# Block 104 | 47. Run the project on EC2
# Reconnect later:
tmux attach -t training

# Block 105 | 47. Run the project on EC2
# Upload model artifacts to S3:
aws s3 sync models/ \
    s3://YOUR-BUCKET/models/v1/

aws s3 sync reports/ \
    s3://YOUR-BUCKET/reports/v1/

# Block 106 | 48. Monitoring computational resources
# Linux
free -h

df -h

du -sh data/*

top

nvidia-smi

# Block 107 | 48. Monitoring computational resources
# Measure peak memory and execution time:
/usr/bin/time -v \
    uv run python \
    -m amazon_review_sentiment.train

# Block 108 | 48. Monitoring computational resources
# macOS
vm_stat

df -h

du -sh data/*

top -l 1

# Block 109 | 48. Monitoring computational resources
# Measure execution time and resource usage:
/usr/bin/time -l \
    uv run python \
    -m amazon_review_sentiment.train

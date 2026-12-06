#!/usr/bin/env bash

set -euo pipefail

: "${REVIEWS_S3_URI:?Set REVIEWS_S3_URI first}"

mkdir -p data/raw

aws s3 sync "$REVIEWS_S3_URI" data/raw/ \
    --exclude "*" \
    --include "*.tsv.gz" \
    --only-show-errors

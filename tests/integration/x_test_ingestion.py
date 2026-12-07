import duckdb
import pandas as pd

from amazon_review_sentiment.ingest import ingest


def test_tsv_to_parquet(tmp_path):

    source = tmp_path / "reviews.tsv.gz"
    destination = tmp_path / "processed"

    df = pd.DataFrame({
        "marketplace": ["US", "US"],
        "customer_id": ["C1", "C2"],
        "review_id": ["R1", "R2"],
        "product_id": ["P1", "P2"],
        "product_parent": ["PP1", "PP2"],
        "product_title": ["Phone", "Laptop"],
        "product_category": [
            "Electronics",
            "Electronics"
        ],
        "star_rating": [1, 5],
        "helpful_votes": [1, 2],
        "total_votes": [2, 3],
        "vine": ["N", "N"],
        "verified_purchase": ["Y", "Y"],
        "review_headline": ["Bad", "Great"],
        "review_body": [
            "Terrible product",
            "Excellent product"
        ],
        "review_date": [
            "2014-01-01",
            "2014-01-02"
        ],
    })

    df.to_csv(
        source,
        sep="\t",
        index=False,
        compression="gzip"
    )

    ingest(
        str(source),
        str(destination)
    )

    con = duckdb.connect()

    result = con.read_parquet(
        str(destination / "**/*.parquet"),
        hive_partitioning=True
    ).df()

    assert len(result) == 2

    assert set(result["star_rating"]) == {1, 5}

    assert result["review_id"].is_unique

    assert set(result["product_category"]) == {
        "Electronics"
    }

    con.close()

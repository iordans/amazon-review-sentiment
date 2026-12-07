import argparse
from pathlib import Path

import duckdb


def ingest(source: str, output: str) -> None:

    Path(output).parent.mkdir(
        parents=True, exist_ok=True
    )

    con = duckdb.connect()

    con.execute("SET memory_limit = '4GB'")
    con.execute("SET threads = 4")
    con.execute("SET temp_directory = 'data/tmp'")

    if source.startswith("s3://"):
        con.execute("INSTALL httpfs")
        con.execute("LOAD httpfs")

        con.execute("INSTALL aws")
        con.execute("LOAD aws")

        con.execute("""
            CREATE SECRET aws_credentials (
                TYPE s3,
                PROVIDER credential_chain
            )
        """)

    con.read_csv(
        source,
        delimiter="\t",
        header=True,
        all_varchar=True,
        union_by_name=True,
        quote="",
    ).create_view("raw_reviews")

    con.execute("""
        CREATE VIEW cleaned_reviews AS
        SELECT
            marketplace,
            customer_id,
            review_id,
            product_id,
            product_parent,
            product_title,
            product_category,
            TRY_CAST(star_rating AS INTEGER)
                AS star_rating,
            TRY_CAST(helpful_votes AS BIGINT)
                AS helpful_votes,
            TRY_CAST(total_votes AS BIGINT)
                AS total_votes,
            vine,
            verified_purchase,
            review_headline,
            review_body,
            TRY_CAST(review_date AS DATE)
                AS review_date
        FROM raw_reviews
    """)

    con.table("cleaned_reviews").write_parquet(
        output,
        compression="zstd",
        partition_by=["product_category"],
    )

    con.close()


if __name__ == "__main__":

    parser = argparse.ArgumentParser()

    parser.add_argument(
        "--source",
        default="data/raw/*.tsv.gz",
    )

    parser.add_argument(
        "--output",
        default="data/processed/reviews",
    )

    args = parser.parse_args()

    ingest(args.source, args.output)

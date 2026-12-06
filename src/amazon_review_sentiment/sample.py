from pathlib import Path

import duckdb


Path("data/samples").mkdir(
    parents=True, exist_ok=True
)

con = duckdb.connect()

con.execute("SET memory_limit = '4GB'")

con.execute("""
    CREATE VIEW reviews AS
    SELECT *
    FROM read_parquet(
        'data/processed/reviews/**/*.parquet',
        hive_partitioning=true
    )
""")

con.execute("""
    COPY (
        WITH sampled AS (
            SELECT
                review_id,
                customer_id,
                product_id,
                product_category,
                review_date,
                COALESCE(review_headline, '')
                    AS review_headline,
                COALESCE(review_body, '')
                    AS review_body,
                CASE
                    WHEN star_rating <= 2 THEN 0
                    WHEN star_rating = 3 THEN 1
                    ELSE 2
                END AS label
            FROM reviews
            WHERE star_rating BETWEEN 1 AND 5
              AND review_id IS NOT NULL
              AND review_date IS NOT NULL
              AND LENGTH(TRIM(
                  COALESCE(review_body, '')
              )) > 0
              AND MD5_NUMBER_LOWER(review_id)
                  % 10000 < 100
        ),
        deduplicated AS (
            SELECT *
            FROM sampled
            QUALIFY ROW_NUMBER() OVER (
                PARTITION BY review_id
                ORDER BY review_date DESC,
                         review_body,
                         review_headline,
                         customer_id,
                         product_id,
                         product_category,
                         label
            ) = 1
        )
        SELECT *,
            CASE
                WHEN review_date < DATE '2014-01-01'
                    THEN 'train'
                WHEN review_date < DATE '2015-01-01'
                    THEN 'validation'
                ELSE 'test'
            END AS split
        FROM deduplicated
    )
    TO 'data/samples/reviews.parquet'
    (FORMAT PARQUET, COMPRESSION ZSTD)
""")

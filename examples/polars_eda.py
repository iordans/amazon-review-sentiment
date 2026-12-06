import polars as pl

reviews = pl.scan_parquet(
    "data/processed/reviews/**/*.parquet",
    hive_partitioning=True
)

result = (
    reviews
    .filter(
        pl.col("star_rating").is_between(1, 5)
    )
    .group_by("product_category")
    .agg(
        pl.len().alias("n_reviews"),
        pl.col("star_rating")
          .mean()
          .alias("mean_rating"),
        pl.col("customer_id")
          .approx_n_unique()
          .alias("n_customers"),
    )
    .sort("n_reviews", descending=True)
    .collect(engine="streaming")
)

print(result)

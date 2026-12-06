from pathlib import Path

import duckdb
import matplotlib.pyplot as plt


REPORT_DIR = Path("reports")
FIGURE_DIR = REPORT_DIR / "figures"

FIGURE_DIR.mkdir(parents=True, exist_ok=True)

con = duckdb.connect()

con.execute("SET memory_limit = '4GB'")
con.execute("SET threads = 4")

con.execute("""
    CREATE VIEW reviews AS
    SELECT *
    FROM read_parquet(
        'data/processed/reviews/**/*.parquet',
        hive_partitioning=true
    )
""")


def query(sql):
    return con.execute(sql).df()


def save_table(name, sql):

    df = query(sql)

    df.to_csv(
        REPORT_DIR / f"{name}.csv",
        index=False
    )

    print(f"\n{name}\n", df.head(20))

    return df

summary = save_table(
    "dataset_summary",
    """
    SELECT
        COUNT(*) AS n_reviews,
        APPROX_COUNT_DISTINCT(review_id)
            AS n_unique_reviews,
        APPROX_COUNT_DISTINCT(customer_id)
            AS n_customers,
        APPROX_COUNT_DISTINCT(product_id)
            AS n_products,
        APPROX_COUNT_DISTINCT(product_parent)
            AS n_product_families,
        COUNT(DISTINCT product_category)
            AS n_categories,
        MIN(review_date) AS first_date,
        MAX(review_date) AS last_date
    FROM reviews
    """
)

cardinality = save_table(
    "cardinality_comparison",
    """
    SELECT
        product_category,
        COUNT(DISTINCT customer_id) AS exact_count,
        APPROX_COUNT_DISTINCT(customer_id)
            AS approximate_count
    FROM reviews
    GROUP BY product_category
    """
)

cardinality["relative_error"] = (
    cardinality["approximate_count"]
    - cardinality["exact_count"]
) / cardinality["exact_count"]

quality = save_table(
    "data_quality",
    """
    SELECT
        COUNT(*) AS n,
        COUNT(*) FILTER (
            WHERE review_id IS NULL
        ) AS missing_id,
        COUNT(*) FILTER (
            WHERE review_body IS NULL
               OR TRIM(review_body) = ''
        ) AS missing_body,
        COUNT(*) FILTER (
            WHERE star_rating IS NULL
               OR star_rating NOT BETWEEN 1 AND 5
        ) AS invalid_rating,
        COUNT(*) FILTER (
            WHERE helpful_votes > total_votes
               OR helpful_votes < 0
               OR total_votes < 0
        ) AS invalid_votes,
        COUNT(*) FILTER (
            WHERE review_date IS NULL
        ) AS missing_date
    FROM reviews
    """
)

ratings = save_table(
    "rating_distribution",
    """
    SELECT
        star_rating,
        COUNT(*) AS n
    FROM reviews
    WHERE star_rating BETWEEN 1 AND 5
    GROUP BY star_rating
    ORDER BY star_rating
    """
)

ratings["proportion"] = (
    ratings["n"] / ratings["n"].sum()
)

plt.bar(
    ratings["star_rating"],
    ratings["proportion"]
)

plt.xlabel("Star rating")
plt.ylabel("Proportion")
plt.title("Distribution of Amazon review ratings")
plt.xticks(range(1, 6))
plt.tight_layout()

plt.savefig(
    FIGURE_DIR / "rating_distribution.png",
    dpi=150
)

plt.close()

category_ratings = save_table(
    "category_ratings",
    """
    SELECT
        product_category,
        COUNT(*) AS n_reviews,
        AVG(star_rating) AS mean_rating,
        STDDEV(star_rating) AS sd_rating,
        AVG(
            CASE WHEN star_rating <= 2
            THEN 1.0 ELSE 0.0 END
        ) AS negative_rate,
        AVG(
            CASE WHEN star_rating = 3
            THEN 1.0 ELSE 0.0 END
        ) AS neutral_rate
    FROM reviews
    WHERE star_rating BETWEEN 1 AND 5
    GROUP BY product_category
    ORDER BY n_reviews DESC
    """
)

lengths = save_table(
    "review_lengths",
    """
    SELECT
        star_rating,
        AVG(LENGTH(review_body)) AS mean_length,
        APPROX_QUANTILE(
            LENGTH(review_body), 0.25
        ) AS q25,
        APPROX_QUANTILE(
            LENGTH(review_body), 0.50
        ) AS median_length,
        APPROX_QUANTILE(
            LENGTH(review_body), 0.75
        ) AS q75,
        APPROX_QUANTILE(
            LENGTH(review_body), 0.95
        ) AS q95
    FROM reviews
    WHERE review_body IS NOT NULL
    GROUP BY star_rating
    ORDER BY star_rating
    """
)

monthly = save_table(
    "monthly_trends",
    """
    SELECT
        DATE_TRUNC('month', review_date) AS month,
        COUNT(*) AS n_reviews,
        AVG(star_rating) AS mean_rating,
        AVG(
            CASE WHEN star_rating <= 2
            THEN 1.0 ELSE 0.0 END
        ) AS negative_rate
    FROM reviews
    WHERE review_date IS NOT NULL
      AND star_rating BETWEEN 1 AND 5
    GROUP BY month
    ORDER BY month
    """
)

plt.plot(
    monthly["month"],
    monthly["mean_rating"]
)

plt.xlabel("Month")
plt.ylabel("Average rating")
plt.title("Temporal changes in average rating")
plt.tight_layout()

plt.savefig(
    FIGURE_DIR / "monthly_ratings.png",
    dpi=150
)

plt.close()

save_table(
    "purchase_vine_analysis",
    """
    SELECT
        verified_purchase,
        vine,
        COUNT(*) AS n_reviews,
        AVG(star_rating) AS mean_rating,
        AVG(
            CASE WHEN star_rating <= 2
            THEN 1.0 ELSE 0.0 END
        ) AS negative_rate
    FROM reviews
    WHERE star_rating BETWEEN 1 AND 5
    GROUP BY verified_purchase, vine
    ORDER BY n_reviews DESC
    """
)

save_table(
    "review_helpfulness",
    """
    SELECT
        star_rating,
        COUNT(*) AS n_reviews,
        AVG(
            helpful_votes::DOUBLE / total_votes
        ) AS mean_helpful_ratio,
        SUM(helpful_votes)::DOUBLE /
            SUM(total_votes) AS pooled_ratio
    FROM reviews
    WHERE total_votes > 0
      AND helpful_votes BETWEEN 0 AND total_votes
    GROUP BY star_rating
    ORDER BY star_rating
    """
)

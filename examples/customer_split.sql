CASE
    WHEN MD5_NUMBER_LOWER(customer_id) % 100 < 80
        THEN 'train'
    WHEN MD5_NUMBER_LOWER(customer_id) % 100 < 90
        THEN 'validation'
    ELSE 'test'
END

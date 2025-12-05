

-- SQL TEST SOLUTIONS
-- Candidate: Aditya Anand <your name here>



------------------------------------------------------------
-- Q1: Purchases per month (non-refunded)
------------------------------------------------------------
SELECT 
    TO_CHAR(purchase_time, 'YYYY-MM') AS purchase_month,
    COUNT(*) AS total_purchases
FROM transactions
WHERE refund_item IS NULL
GROUP BY TO_CHAR(purchase_time, 'YYYY-MM')
ORDER BY purchase_month;


------------------------------------------------------------
-- Q2: Stores with >=5 non-refunded orders in October 2020
------------------------------------------------------------
WITH october_orders AS (
    SELECT store_id
    FROM transactions
    WHERE refund_item IS NULL
      AND purchase_time >= TIMESTAMP '2020-10-01 00:00:00'
      AND purchase_time <  TIMESTAMP '2020-11-01 00:00:00'
),
store_order_counts AS (
    SELECT store_id, COUNT(*) AS order_count
    FROM october_orders
    GROUP BY store_id
    HAVING COUNT(*) >= 5
)
SELECT COUNT(*) AS stores_with_5_or_more_orders
FROM store_order_counts;


------------------------------------------------------------
-- Q3: Shortest refund interval per store (minutes)
------------------------------------------------------------
SELECT 
    store_id,
    MIN(EXTRACT(EPOCH FROM (refund_time - purchase_time)) / 60.0)
      AS min_minutes_to_refund
FROM transactions
WHERE refund_item IS NOT NULL
GROUP BY store_id
ORDER BY store_id;


------------------------------------------------------------
-- Q4: GTV of each store's first order
------------------------------------------------------------
WITH store_orders AS (
    SELECT 
        store_id,
        purchase_time,
        gross_transaction_value,
        ROW_NUMBER() OVER (
            PARTITION BY store_id 
            ORDER BY purchase_time
        ) AS order_rank
    FROM transactions
)
SELECT 
    store_id,
    gross_transaction_value AS first_order_gross_value
FROM store_orders
WHERE order_rank = 1
ORDER BY store_id;


------------------------------------------------------------
-- Q5: Most popular item name among first purchases
------------------------------------------------------------
WITH first_purchase_per_buyer AS (
    SELECT 
        buyer_id,
        item_id,
        ROW_NUMBER() OVER (
            PARTITION BY buyer_id 
            ORDER BY purchase_time
        ) AS purchase_rank
    FROM transactions
    WHERE refund_item IS NULL
),
first_only AS (
    SELECT 
        buyer_id,
        item_id
    FROM first_purchase_per_buyer
    WHERE purchase_rank = 1
)
SELECT 
    i.item_name
FROM first_only fp
JOIN items i ON i.item_id = fp.item_id
GROUP BY i.item_name
ORDER BY COUNT(*) DESC
LIMIT 1;


------------------------------------------------------------
-- Q6: Refund processability flag (<= 72 hours)
------------------------------------------------------------
SELECT 
    t.*,
    CASE
        WHEN t.refund_item IS NOT NULL
         AND EXTRACT(EPOCH FROM (t.refund_time - t.purchase_time)) / 3600.0 <= 72
        THEN 1 
        ELSE 0
    END AS refund_processable
FROM transactions t;


------------------------------------------------------------
-- Q7: Second purchase per buyer (non-refunded)
------------------------------------------------------------
WITH ranked_purchases AS (
    SELECT 
        t.*,
        ROW_NUMBER() OVER (
            PARTITION BY buyer_id 
            ORDER BY purchase_time
        ) AS purchase_rank
    FROM transactions t
    WHERE refund_item IS NULL
)
SELECT *
FROM ranked_purchases
WHERE purchase_rank = 2;


------------------------------------------------------------
-- Q8: Second transaction time per buyer
------------------------------------------------------------
WITH ordered_tx AS (
    SELECT 
        buyer_id,
        purchase_time,
        ROW_NUMBER() OVER (
            PARTITION BY buyer_id 
            ORDER BY purchase_time
        ) AS purchase_rank
    FROM transactions
)
SELECT 
    buyer_id,
    purchase_time AS second_transaction_time
FROM ordered_tx
WHERE purchase_rank = 2
ORDER BY buyer_id;

-- END OF FILE

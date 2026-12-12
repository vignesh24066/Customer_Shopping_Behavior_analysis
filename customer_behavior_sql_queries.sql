SELECT * from customer limit 20

1.Total revenue by male vs. female customers
select gender, SUM(purchase_amount) as revenue
from customer
group by gender

2.Customers who used a discount but spent above the average purchase amount.
SELECT customer id, purchase_amount
FROM customer
WHERE "discount applied" = 'Yes'
  AND purchase_amount >= (
      SELECT AVG(purchase_amount)
      FROM customer
  );

3.Top 5 products with the highest average review rating.
SELECT "item purchased", ROUND(AVG("review rating"::numeric), 2) AS average_product_rating
FROM customer
GROUP BY "item purchased"
ORDER BY AVG("review rating") DESC
LIMIT 5;

4.Compare average purchase amounts between Standard and Express shipping.
SELECT "shipping type", ROUND(AVG(purchase_amount), 2) AS avg_purchase_amount
FROM customer
WHERE "shipping type" IN ('Standard', 'Express')
GROUP BY "shipping type";

5.Revenue and average spend comparison between subscribers and non-subscribers.
SELECT "subscription status", 
       COUNT("customer id") AS total_customer,
       ROUND(AVG(purchase_amount), 2) AS avg_spend,
       ROUND(SUM(purchase_amount), 2) AS total_revenue
FROM customer
GROUP BY "subscription status"
ORDER BY total_revenue DESC, avg_spend DESC;

6.Products with the highest percentage of purchases using discounts.
SELECT 
    "item purchased", 
    ROUND(100.0 * SUM(CASE WHEN "discount applied" = 'yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS discount_rate
FROM customer
GROUP BY "item purchased"
ORDER BY discount_rate DESC
LIMIT 5;

7.Create customer segments (New, Returning, Loyal) based on previous purchases.
WITH customer_type AS (
    SELECT 
        "customer id", 
        "previous purchases", -- Adjusted for space naming convention
        CASE 
            WHEN "previous purchases" = 1 THEN 'New'
            WHEN "previous purchases" BETWEEN 2 AND 10 THEN 'Returning'
            ELSE 'Loyal'
        END AS customer_segment
    FROM customer
)
SELECT 
    customer_segment, 
    COUNT(*) AS "Number of Customers"
FROM customer_type
GROUP BY customer_segment
ORDER BY "Number of Customers" DESC;

8.Top 3 most purchased products within each category.
WITH item_counts AS (
    SELECT 
        category,
        "item purchased",
        COUNT("customer id") AS total_orders,
        ROW_NUMBER() OVER (PARTITION BY category ORDER BY COUNT("customer id") DESC) AS item_rank
    FROM customer
    GROUP BY category, "item purchased"
)
SELECT 
    item_rank, 
    category, 
    "item purchased", 
    total_orders
FROM item_counts
WHERE item_rank <= 3
ORDER BY category, item_rank;

9.Whether repeat buyers (>5 previous purchases) are more likely to subscribe.
SELECT 
    CASE 
        WHEN "previous purchases" > 5 THEN 'Repeat Buyer (>5)'
        ELSE 'Occasional Buyer (≤5)'
    END AS buyer_type,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN "subscription status" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS subscription_rate_pct
FROM customer
GROUP BY buyer_type
ORDER BY subscription_rate_pct DESC;

10.Revenue contribution by each age group.
SELECT 
    age_group,
    COUNT("customer id") AS total_customers,
    ROUND(SUM(purchase_amount), 2) AS total_revenue,
    ROUND(AVG(purchase_amount), 2) AS avg_spend_per_customer,
    ROUND(100.0 * SUM(purchase_amount) / (SELECT SUM(purchase_amount) FROM customer), 2) AS revenue_contribution_pct
FROM customer
GROUP BY age_group
ORDER BY total_revenue DESC;
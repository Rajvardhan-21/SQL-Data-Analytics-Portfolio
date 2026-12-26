-- BUSINESS CASE STUDY 2: CUSTOMER SEGMENTATION (RFM)
-- Reference snapshot date: 2026-01-01 (one day after dataset window end 2025-12-31)

WITH rfm_base AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.segment,
        CAST(julianday('2026-01-01') - julianday(MAX(o.order_date)) AS INTEGER) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status IN ('Completed', 'Shipped')
    GROUP BY c.customer_id, c.customer_name, c.segment
),
rfm_scores AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY recency_days ASC) AS r_score,
        NTILE(4) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(4) OVER (ORDER BY monetary ASC) AS m_score
    FROM rfm_base
),
labeled AS (
    SELECT
        *,
        CASE
            WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Champions'
            WHEN f_score >= 3 AND m_score >= 2 THEN 'Loyal Customers'
            WHEN r_score <= 2 AND f_score >= 2 THEN 'At Risk'
            WHEN r_score = 4 AND f_score = 1 THEN 'Recent One-Time'
            ELSE 'Needs Attention'
        END AS rfm_segment
    FROM rfm_scores
)
SELECT
    rfm_segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(recency_days), 1) AS avg_recency_days,
    ROUND(AVG(frequency), 2) AS avg_orders,
    ROUND(AVG(monetary), 2) AS avg_monetary_value,
    ROUND(SUM(monetary), 2) AS total_segment_revenue
FROM labeled
GROUP BY rfm_segment
ORDER BY total_segment_revenue DESC;

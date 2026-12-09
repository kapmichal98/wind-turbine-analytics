-- Production efficiency analysis

-- Q1: Which work centers overrun their planned assembly hours the most?

SELECT
	po.work_center_id,
	w.wc_name,
	SUM(po.planned_hours) AS total_planned_hours,
	SUM(po.actual_hours) AS total_actual_hours,
	ROUND((SUM(po.actual_hours) - SUM(po.planned_hours)) * 100.0 /
		SUM(po.planned_hours), 1) AS overrun_pct
FROM production_orders po
JOIN work_centers w  ON po.work_center_id = w.work_center_id
WHERE po.status = 'Completed'
GROUP BY po.work_center_id, w.wc_name
ORDER BY overrun_pct DESC;

-- Insight: overruns sit at a uniform ~10% across every work center, so the gap
-- is systematic, not local — the planning estimates are consistently optimistic.
-- The fix belongs in estimation, not in chasing individual work centers.


-- Q2: How are per-order overruns distributed -- does the ~10% average hold at the
-- order level, or does it hide a wide spread?

WITH order_analysis AS (
	SELECT
		CASE
   			WHEN actual_hours < planned_hours THEN 'Under plan'
    		WHEN actual_hours < planned_hours * 1.10 THEN '0-10% over'
   			WHEN actual_hours < planned_hours * 1.25 THEN '10-25% over'
    		ELSE '25%+ over'
		END AS overrun_bucket
	FROM production_orders 
	WHERE status = 'Completed'
)
SELECT
	overrun_bucket,
	COUNT(*) AS order_count,
	ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage_share
FROM order_analysis
GROUP BY overrun_bucket
ORDER BY CASE overrun_bucket
    WHEN 'Under plan'   THEN 1
    WHEN '0-10% over'   THEN 2
    WHEN '10-25% over'  THEN 3
    ELSE 4
END;

-- Insight: the ~10% average is misleading at the order level. 30% of orders finish
-- under plan, while 20% overrun by more than 25% and only ~20% land within 0-10%.
-- So estimation is inconsistent, not a uniform 10% bias -- a flat +10% buffer would
-- not fix it; the estimates themselves need to be more consistent.

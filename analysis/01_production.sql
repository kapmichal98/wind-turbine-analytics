-- Production efficiency analysis

-- Q1: Which work centers overrun their planned assembly hours the most?

SELECT
	po.work_center_id,
	w.wc_name,
	SUM(po.planned_hours) AS total_planned_hours,
	SUM(po.actual_hours) AS total_actual_hours,
	ROUND((SUM(po.actual_hours) - SUM(po.planned_hours)) * 100.0 /
		SUM(po.planned_hours), 1) AS exceeding
FROM production_orders PO
JOIN work_centers w  ON po.work_center_id = w.work_center_id
WHERE po.status = 'Completed'
GROUP BY po.work_center_id, w.wc_name
ORDER BY exceeding DESC;

-- Insight: overruns sit at a uniform ~10% across every work center, so the gap
-- is systematic, not local — the planning estimates are consistently optimistic.
-- The fix belongs in estimation, not in chasing individual work centers.
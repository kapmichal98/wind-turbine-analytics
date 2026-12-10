-- Maintenance & reliability analysis

-- Q1: How do cost and downtime scale with severity and does event type matter?

SELECT
	event_type,
	severity,
	COUNT(*) AS event_count,
	ROUND(AVG(cost), 2) AS avg_event_cost,
	ROUND(AVG(downtime_hours), 2) AS avg_downtime_hours
FROM service_events
GROUP BY event_type, severity
ORDER BY 
	event_type,
	CASE
	 	WHEN severity = 'Critical' THEN 1
		WHEN severity = 'High' THEN 2
		WHEN severity = 'Medium' THEN 3
		WHEN severity = 'Low' THEN 4
	END;

-- Insight: cost and downtime are driven almost entirely by severity, not event type.
-- A Critical event costs ~60k and causes ~195h of downtime whether it is a Fault,
-- Inspection, Scheduled Maintenance or Upgrade. The figures barely move across types,
-- so event type is almost irrelevant. Critical events are the rarest but by far the
-- most expensive and disruptive.
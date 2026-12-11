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


-- Q2: Does maintenance burden differ by turbine model (do larger turbines cost more)?

SELECT
    t.model,
    COUNT(DISTINCT t.turbine_id) AS turbines,
    COUNT(se.event_id) AS total_events,
    ROUND(COUNT(se.event_id) * 1.0 / COUNT(DISTINCT t.turbine_id), 2) AS avg_events_per_turbine,
    ROUND(AVG(se.cost), 2) AS avg_cost_per_event
FROM turbines t
JOIN service_events se ON se.turbine_id = t.turbine_id
GROUP BY t.model
ORDER BY avg_cost_per_event DESC;

-- Insight: no. All four models are nearly identical: ~36 service events per turbine
-- and ~22.4k average cost per event, regardless of rated power (3 MW to 8 MW).
-- Maintenance burden depends on neither the asset size nor the event type (Q1),
-- which points to severity as the real cost driver.


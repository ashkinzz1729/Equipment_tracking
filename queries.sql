-- ============================================================
-- PROJECT 4: Equipment and Machinery Tracking
-- Queries File — 10 Business Questions
-- Tool: PostgreSQL 14+
-- ============================================================


-- Q1: Equipment utilisation rate per machine
--     Utilisation = Working Hours / (Working + Idle + Breakdown Hours)
SELECT
    e.equip_code,
    et.type_name,
    et.category,
    p.project_name,
    e.ownership,
    SUM(d.working_hours)                    AS total_working_hrs,
    SUM(d.idle_hours)                       AS total_idle_hrs,
    SUM(d.breakdown_hours)                  AS total_breakdown_hrs,
    SUM(d.working_hours + d.idle_hours + d.breakdown_hours) AS total_deployed_hrs,
    ROUND(
        100.0 * SUM(d.working_hours)
        / NULLIF(SUM(d.working_hours + d.idle_hours + d.breakdown_hours), 0)
    , 2)                                    AS utilisation_pct,
    RANK() OVER (ORDER BY
        SUM(d.working_hours) /
        NULLIF(SUM(d.working_hours + d.idle_hours + d.breakdown_hours), 0) DESC
    )                                       AS utilisation_rank
FROM equipment_deployment d
JOIN equipment e        ON d.equip_id   = e.equip_id
JOIN equipment_types et ON e.type_id    = et.type_id
JOIN projects p         ON d.project_id = p.project_id
GROUP BY e.equip_code, et.type_name, et.category, p.project_name, e.ownership
ORDER BY utilisation_pct DESC;


-- Q2: Hired equipment cost analysis — hire charges vs working days
SELECT
    e.equip_code,
    et.type_name,
    e.make_model,
    e.hire_rate_day,
    COUNT(d.deploy_id)                      AS deployed_days,
    SUM(d.working_hours)                    AS total_working_hrs,
    COUNT(d.deploy_id) * e.hire_rate_day    AS total_hire_cost,
    ROUND(
        COUNT(d.deploy_id) * e.hire_rate_day
        / NULLIF(SUM(d.working_hours), 0)
    , 2)                                    AS cost_per_working_hr
FROM equipment e
JOIN equipment_types et     ON e.type_id  = et.type_id
JOIN equipment_deployment d ON e.equip_id = d.equip_id
WHERE e.ownership = 'Hired'
GROUP BY e.equip_code, et.type_name, e.make_model, e.hire_rate_day
ORDER BY total_hire_cost DESC;


-- Q3: Monthly fuel consumption and cost trend per equipment using LAG
WITH monthly_fuel AS (
    SELECT
        e.equip_code,
        et.type_name,
        TO_CHAR(fl.log_date, 'YYYY-MM')     AS fuel_month,
        SUM(fl.quantity_ltrs)               AS total_litres,
        SUM(fl.total_cost)                  AS total_fuel_cost
    FROM fuel_logs fl
    JOIN equipment e        ON fl.equip_id = e.equip_id
    JOIN equipment_types et ON e.type_id   = et.type_id
    GROUP BY e.equip_code, et.type_name, TO_CHAR(fl.log_date, 'YYYY-MM')
)
SELECT
    equip_code,
    type_name,
    fuel_month,
    total_litres,
    total_fuel_cost,
    LAG(total_fuel_cost) OVER (
        PARTITION BY equip_code ORDER BY fuel_month
    )                                       AS prev_month_cost,
    ROUND(
        total_fuel_cost - LAG(total_fuel_cost) OVER (
            PARTITION BY equip_code ORDER BY fuel_month
        ), 2
    )                                       AS cost_change
FROM monthly_fuel
ORDER BY equip_code, fuel_month;


-- Q4: Breakdown frequency and total downtime per machine
SELECT
    e.equip_code,
    et.type_name,
    e.ownership,
    COUNT(CASE WHEN ml.maint_type = 'Breakdown' THEN 1 END) AS breakdown_count,
    COUNT(CASE WHEN ml.maint_type = 'Preventive' THEN 1 END) AS preventive_count,
    SUM(CASE WHEN ml.maint_type = 'Breakdown' THEN ml.downtime_hrs ELSE 0 END) AS breakdown_hrs,
    SUM(ml.parts_cost + ml.labour_cost)    AS total_maint_cost,
    ROUND(AVG(ml.total_cost), 2)           AS avg_maint_cost_per_job
FROM equipment e
JOIN equipment_types et     ON e.type_id   = et.type_id
JOIN maintenance_logs ml    ON e.equip_id  = ml.equip_id
GROUP BY e.equip_code, et.type_name, e.ownership
ORDER BY breakdown_hrs DESC;


-- Q5: Category-wise fleet utilisation summary using PARTITION BY
SELECT
    et.category,
    et.type_name,
    COUNT(DISTINCT e.equip_id)              AS fleet_count,
    ROUND(AVG(
        d.working_hours /
        NULLIF(d.working_hours + d.idle_hours + d.breakdown_hours, 0) * 100
    ), 2)                                   AS avg_utilisation_pct,
    SUM(d.working_hours)                    AS total_working_hrs,
    ROUND(
        100.0 * SUM(d.working_hours)
        / SUM(SUM(d.working_hours)) OVER ()
    , 2)                                    AS category_working_share_pct
FROM equipment_deployment d
JOIN equipment e        ON d.equip_id  = e.equip_id
JOIN equipment_types et ON e.type_id   = et.type_id
GROUP BY et.category, et.type_name
ORDER BY avg_utilisation_pct DESC;


-- Q6: Project-wise total fuel cost and consumption
SELECT
    p.project_name,
    COUNT(DISTINCT fl.equip_id)             AS equipment_count,
    SUM(fl.quantity_ltrs)                   AS total_fuel_ltrs,
    SUM(fl.total_cost)                      AS total_fuel_cost,
    ROUND(AVG(fl.rate_per_ltr), 2)          AS avg_fuel_rate,
    ROUND(
        SUM(fl.total_cost) /
        NULLIF(COUNT(DISTINCT d.deploy_id), 0)
    , 2)                                    AS fuel_cost_per_machine_day
FROM fuel_logs fl
JOIN equipment e        ON fl.equip_id   = e.equip_id
JOIN projects p         ON e.current_project = p.project_id
JOIN equipment_deployment d ON e.equip_id = d.equip_id
GROUP BY p.project_name
ORDER BY total_fuel_cost DESC;


-- Q7: Equipment age analysis — own fleet maintenance cost vs age
SELECT
    e.equip_code,
    et.type_name,
    e.year_of_mfg,
    EXTRACT(YEAR FROM CURRENT_DATE) - e.year_of_mfg AS age_years,
    COUNT(ml.maint_id)                      AS maint_events,
    SUM(ml.total_cost)                      AS total_maint_cost,
    CASE
        WHEN EXTRACT(YEAR FROM CURRENT_DATE) - e.year_of_mfg <= 3 THEN 'New (0-3 yrs)'
        WHEN EXTRACT(YEAR FROM CURRENT_DATE) - e.year_of_mfg <= 6 THEN 'Mid-age (4-6 yrs)'
        ELSE 'Old (7+ yrs)'
    END                                     AS age_category
FROM equipment e
JOIN equipment_types et  ON e.type_id  = et.type_id
LEFT JOIN maintenance_logs ml ON e.equip_id = ml.equip_id
WHERE e.ownership = 'Own'
GROUP BY e.equip_code, et.type_name, e.year_of_mfg
ORDER BY total_maint_cost DESC NULLS LAST;


-- Q8: CTE — machines with high breakdown ratio (breakdown hrs > 20% of total hrs)
WITH util_summary AS (
    SELECT
        equip_id,
        SUM(working_hours)      AS working_hrs,
        SUM(idle_hours)         AS idle_hrs,
        SUM(breakdown_hours)    AS breakdown_hrs,
        SUM(working_hours + idle_hours + breakdown_hours) AS total_hrs
    FROM equipment_deployment
    GROUP BY equip_id
)
SELECT
    e.equip_code,
    et.type_name,
    e.ownership,
    us.breakdown_hrs,
    us.total_hrs,
    ROUND(100.0 * us.breakdown_hrs / NULLIF(us.total_hrs, 0), 2) AS breakdown_pct,
    CASE
        WHEN 100.0 * us.breakdown_hrs / NULLIF(us.total_hrs, 0) > 20 THEN 'High Risk'
        WHEN 100.0 * us.breakdown_hrs / NULLIF(us.total_hrs, 0) > 10 THEN 'Monitor'
        ELSE 'Normal'
    END                                     AS risk_flag
FROM util_summary us
JOIN equipment e        ON us.equip_id = e.equip_id
JOIN equipment_types et ON e.type_id   = et.type_id
ORDER BY breakdown_pct DESC;


-- Q9: Operator-wise machine utilisation
SELECT
    d.operator_name,
    e.equip_code,
    et.type_name,
    COUNT(d.deploy_id)                      AS days_operated,
    SUM(d.working_hours)                    AS total_working_hrs,
    ROUND(AVG(d.working_hours), 2)          AS avg_daily_hrs,
    SUM(d.breakdown_hours)                  AS breakdown_hrs_on_shift
FROM equipment_deployment d
JOIN equipment e        ON d.equip_id = e.equip_id
JOIN equipment_types et ON e.type_id  = et.type_id
GROUP BY d.operator_name, e.equip_code, et.type_name
ORDER BY avg_daily_hrs DESC;


-- Q10: Running cumulative fuel cost per project over time
SELECT
    p.project_name,
    TO_CHAR(fl.log_date, 'YYYY-MM')         AS fuel_month,
    SUM(fl.total_cost)                      AS monthly_fuel_cost,
    SUM(SUM(fl.total_cost)) OVER (
        PARTITION BY p.project_id
        ORDER BY TO_CHAR(fl.log_date, 'YYYY-MM')
    )                                       AS cumulative_fuel_cost
FROM fuel_logs fl
JOIN equipment e    ON fl.equip_id          = e.equip_id
JOIN projects p     ON e.current_project    = p.project_id
GROUP BY p.project_id, p.project_name, TO_CHAR(fl.log_date, 'YYYY-MM')
ORDER BY p.project_name, fuel_month;

# Project 4: Equipment and Machinery Tracking

## Business Problem
An EPC contractor operating a large fleet of owned and hired equipment needs to
track utilisation rates, fuel consumption, breakdown frequency, maintenance costs,
and operator performance across multiple construction sites.

## Dataset Overview

| Table | Description | Rows |
|-------|-------------|------|
| `equipment_types` | Machine categories (Earthmoving, Concrete, Lifting, etc.) | 12 |
| `projects` | Active construction projects | 4 |
| `equipment` | Fleet register with ownership and hire rate | 15 |
| `equipment_deployment` | Daily deployment with working, idle, breakdown hours | 24 |
| `fuel_logs` | Fuel issue records with quantity and cost | 15 |
| `maintenance_logs` | Preventive and breakdown maintenance records | 12 |

## SQL Concepts Used
- `RANK() OVER (ORDER BY ...)` — utilisation ranking across fleet
- `LAG()` — month-over-month fuel cost trend per machine
- `SUM() OVER (PARTITION BY ORDER BY)` — cumulative fuel cost
- `SUM() OVER ()` — category working hour share %
- `CTE` — machines with high breakdown ratio flagging
- `CASE WHEN` — age category, risk flag, breakdown classification
- `EXTRACT(YEAR FROM ...)` — equipment age calculation
- `NULLIF` — safe division for utilisation and CPI
- Multi-table JOINs across 4 tables

## Key Business Questions Answered
1. Equipment utilisation rate per machine (working hrs / total hrs)
2. Hired equipment cost analysis — hire charges vs working hours
3. Monthly fuel cost trend using LAG per machine
4. Breakdown frequency and total downtime per machine
5. Category-wise fleet utilisation with working hour share %
6. Project-wise total fuel cost and consumption
7. Equipment age analysis — own fleet maintenance cost vs age
8. CTE — high breakdown risk machines (breakdown > 20% of hours)
9. Operator-wise machine utilisation and average daily hours
10. Running cumulative fuel cost per project over time

## Sample Query and Output

**Q1 — Equipment utilisation rate:**
```sql
SELECT equip_code, type_name,
    SUM(working_hours) AS working_hrs,
    ROUND(100.0 * SUM(working_hours) /
        NULLIF(SUM(working_hours + idle_hours + breakdown_hours), 0), 2) AS utilisation_pct,
    RANK() OVER (ORDER BY SUM(working_hours)/
        NULLIF(SUM(working_hours + idle_hours + breakdown_hours),0) DESC) AS rank
FROM equipment_deployment d
JOIN equipment e ON d.equip_id = e.equip_id ...
```

**Output:**
| equip_code | type_name | working_hrs | utilisation_pct | rank |
|---|---|---|---|---|
| EQ-005 | Batching Plant | 31.5 | 93.33 | 1 |
| EQ-004 | Bulldozer D6 | 17.5 | 89.74 | 2 |
| EQ-001 | Excavator 20T | 32.5 | 86.67 | 3 |
| EQ-003 | Excavator 35T | 14.5 | 67.44 | 4 |

## How to Run
1. Create database: `CREATE DATABASE equipment_db;`
2. Run `schema.sql` — creates all tables and inserts data
3. Run `queries.sql` — executes all 10 analysis queries

## Tools
- PostgreSQL 14+
- pgAdmin 4 / DBeaver

## Author
Giridhar Namballa | Civil Engineer (9+ yrs EPC) → Data Analyst
[LinkedIn](https://linkedin.com/in/giridharnamballa-a9333a7a) | [GitHub](https://github.com/ashkinzz1729)

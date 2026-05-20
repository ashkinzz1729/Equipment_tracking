-- ============================================================
-- PROJECT 4: Equipment and Machinery Tracking
-- Schema + Sample Data
-- Tool: PostgreSQL 14+
-- Domain: EPC Construction — Plant & Machinery
-- ============================================================

DROP TABLE IF EXISTS fuel_logs CASCADE;
DROP TABLE IF EXISTS maintenance_logs CASCADE;
DROP TABLE IF EXISTS equipment_deployment CASCADE;
DROP TABLE IF EXISTS equipment CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS equipment_types CASCADE;

-- ------------------------------------------------------------
-- TABLE 1: equipment_types
-- ------------------------------------------------------------
CREATE TABLE equipment_types (
    type_id         SERIAL PRIMARY KEY,
    type_name       VARCHAR(100),
    category        VARCHAR(50)     -- Earthmoving, Concrete, Lifting, Transport, Piling
);

INSERT INTO equipment_types (type_name, category) VALUES
('Excavator 20T',           'Earthmoving'),
('Excavator 35T',           'Earthmoving'),
('Bulldozer D6',            'Earthmoving'),
('Motor Grader',            'Earthmoving'),
('Batching Plant 30m3/hr',  'Concrete'),
('Transit Mixer 6m3',       'Concrete'),
('Tower Crane 10T',         'Lifting'),
('Mobile Crane 50T',        'Lifting'),
('Piling Rig BG28',         'Piling'),
('Vibratory Roller 12T',    'Earthmoving'),
('Tipper Truck 12T',        'Transport'),
('Concrete Pump 50m',       'Concrete');

-- ------------------------------------------------------------
-- TABLE 2: projects
-- ------------------------------------------------------------
CREATE TABLE projects (
    project_id      SERIAL PRIMARY KEY,
    project_name    VARCHAR(200),
    location        VARCHAR(100)
);

INSERT INTO projects (project_name, location) VALUES
('AIIMS Guwahati — Main Block',     'Guwahati, Assam'),
('NH-44 Four Laning Pkg 3',         'Nagpur–Gondia, MH'),
('AIIMS Bibinagar — OPD Block',     'Bibinagar, Telangana'),
('Adani Warehouse Complex',          'Mundra, Gujarat');

-- ------------------------------------------------------------
-- TABLE 3: equipment
-- ------------------------------------------------------------
CREATE TABLE equipment (
    equip_id        SERIAL PRIMARY KEY,
    equip_code      VARCHAR(20)     UNIQUE,
    type_id         INT             REFERENCES equipment_types(type_id),
    make_model      VARCHAR(100),
    year_of_mfg     INT,
    ownership       VARCHAR(20),    -- Own, Hired
    hire_rate_day   NUMERIC(10,2),  -- daily hire rate in INR (if hired)
    current_project INT             REFERENCES projects(project_id)
);

INSERT INTO equipment (equip_code, type_id, make_model, year_of_mfg, ownership, hire_rate_day, current_project) VALUES
('EQ-001', 1,  'Komatsu PC200',        2019, 'Own',   NULL,   1),
('EQ-002', 1,  'JCB JS200',            2020, 'Hired', 18000,  2),
('EQ-003', 2,  'Volvo EC350',          2018, 'Own',   NULL,   2),
('EQ-004', 3,  'CAT D6T',              2017, 'Hired', 22000,  2),
('EQ-005', 5,  'Schwing Stetter 30',   2021, 'Own',   NULL,   1),
('EQ-006', 6,  'Ajax Fiori TM6',       2020, 'Hired', 4500,   1),
('EQ-007', 6,  'Ajax Fiori TM6',       2021, 'Hired', 4500,   3),
('EQ-008', 7,  'Liebherr 280 EC-H',    2020, 'Own',   NULL,   1),
('EQ-009', 8,  'Tadano GR-500',        2019, 'Hired', 35000,  2),
('EQ-010', 9,  'Bauer BG28',           2022, 'Hired', 85000,  3),
('EQ-011', 10, 'Dynapac CA1500',       2019, 'Own',   NULL,   2),
('EQ-012', 11, 'Tata Prima 12T',       2020, 'Hired', 5500,   2),
('EQ-013', 11, 'Tata Prima 12T',       2021, 'Hired', 5500,   2),
('EQ-014', 12, 'Putzmeister BSF50',    2020, 'Own',   NULL,   1),
('EQ-015', 4,  'CASE 845B Grader',     2018, 'Hired', 24000,  2);

-- ------------------------------------------------------------
-- TABLE 4: equipment_deployment
-- ------------------------------------------------------------
CREATE TABLE equipment_deployment (
    deploy_id       SERIAL PRIMARY KEY,
    equip_id        INT             REFERENCES equipment(equip_id),
    project_id      INT             REFERENCES projects(project_id),
    deploy_date     DATE,
    return_date     DATE,
    working_hours   NUMERIC(6,2),   -- actual working hours that day
    idle_hours      NUMERIC(6,2),   -- idle but on site
    breakdown_hours NUMERIC(6,2),   -- under breakdown / repair
    operator_name   VARCHAR(100)
);

INSERT INTO equipment_deployment (equip_id, project_id, deploy_date, return_date, working_hours, idle_hours, breakdown_hours, operator_name) VALUES
(1,  1, '2023-01-02', NULL, 8.5, 1.0, 0.5, 'Ramesh K'),
(1,  1, '2023-01-03', NULL, 7.0, 2.0, 1.0, 'Ramesh K'),
(1,  1, '2023-01-04', NULL, 9.0, 0.5, 0.5, 'Ramesh K'),
(2,  2, '2023-01-02', NULL, 7.5, 1.5, 1.0, 'Suresh P'),
(2,  2, '2023-01-03', NULL, 8.0, 2.0, 0.0, 'Suresh P'),
(3,  2, '2023-01-02', NULL, 6.0, 1.0, 3.0, 'Arjun M'),
(3,  2, '2023-01-03', NULL, 8.5, 1.5, 0.0, 'Arjun M'),
(4,  2, '2023-01-02', NULL, 9.0, 0.5, 0.5, 'Kiran V'),
(4,  2, '2023-01-03', NULL, 8.5, 1.0, 0.5, 'Kiran V'),
(5,  1, '2023-01-02', NULL, 10.0,1.0, 1.0, 'Mohan R'),
(5,  1, '2023-01-03', NULL, 11.0,0.5, 0.5, 'Mohan R'),
(6,  1, '2023-01-02', NULL, 9.5, 0.5, 0.0, 'Venkat S'),
(6,  1, '2023-01-03', NULL, 8.0, 1.0, 1.0, 'Venkat S'),
(8,  1, '2023-01-02', NULL, 7.0, 2.0, 1.0, 'Anil T'),
(8,  1, '2023-01-03', NULL, 8.5, 1.0, 0.5, 'Anil T'),
(9,  2, '2023-01-02', NULL, 6.5, 1.5, 2.0, 'Dinesh N'),
(10, 3, '2023-01-02', NULL, 8.0, 1.0, 1.0, 'Pradeep L'),
(10, 3, '2023-01-03', NULL, 9.0, 0.5, 0.5, 'Pradeep L'),
(11, 2, '2023-01-02', NULL, 8.5, 1.0, 0.5, 'Raj K'),
(14, 1, '2023-01-02', NULL, 9.0, 0.5, 0.5, 'Siva M'),
(1,  1, '2023-02-01', NULL, 8.0, 1.5, 0.5, 'Ramesh K'),
(5,  1, '2023-02-01', NULL,10.5, 1.0, 0.5, 'Mohan R'),
(2,  2, '2023-02-01', NULL, 7.0, 2.0, 1.0, 'Suresh P'),
(10, 3, '2023-02-01', NULL, 8.5, 1.0, 0.5, 'Pradeep L');

-- ------------------------------------------------------------
-- TABLE 5: fuel_logs
-- ------------------------------------------------------------
CREATE TABLE fuel_logs (
    fuel_id         SERIAL PRIMARY KEY,
    equip_id        INT             REFERENCES equipment(equip_id),
    log_date        DATE,
    fuel_type       VARCHAR(20),    -- Diesel, Petrol
    quantity_ltrs   NUMERIC(8,2),
    rate_per_ltr    NUMERIC(6,2),
    total_cost      NUMERIC(10,2),
    odometer_km     NUMERIC(10,2)
);

INSERT INTO fuel_logs (equip_id, log_date, fuel_type, quantity_ltrs, rate_per_ltr, total_cost, odometer_km) VALUES
(1,  '2023-01-02', 'Diesel', 85,  92.50, 7862.50,  12500),
(1,  '2023-01-04', 'Diesel', 70,  92.50, 6475.00,  12680),
(2,  '2023-01-02', 'Diesel', 90,  92.50, 8325.00,   8200),
(3,  '2023-01-02', 'Diesel',120,  92.50,11100.00,  15300),
(4,  '2023-01-02', 'Diesel',110,  92.50,10175.00,  22100),
(5,  '2023-01-02', 'Diesel',180,  92.50,16650.00,   4500),
(6,  '2023-01-02', 'Diesel', 45,  92.50, 4162.50,   9800),
(8,  '2023-01-02', 'Diesel', 35,  92.50, 3237.50,  11200),
(9,  '2023-01-02', 'Diesel',140,  92.50,12950.00,  18600),
(10, '2023-01-02', 'Diesel',160,  92.50,14800.00,   2100),
(11, '2023-01-02', 'Diesel', 95,  92.50, 8787.50,  16500),
(1,  '2023-02-01', 'Diesel', 80,  94.00, 7520.00,  12820),
(2,  '2023-02-01', 'Diesel', 85,  94.00, 7990.00,   8560),
(5,  '2023-02-01', 'Diesel',190,  94.00,17860.00,   4950),
(10, '2023-02-01', 'Diesel',155,  94.00,14570.00,   2580);

-- ------------------------------------------------------------
-- TABLE 6: maintenance_logs
-- ------------------------------------------------------------
CREATE TABLE maintenance_logs (
    maint_id        SERIAL PRIMARY KEY,
    equip_id        INT             REFERENCES equipment(equip_id),
    maint_date      DATE,
    maint_type      VARCHAR(30),    -- Preventive, Breakdown, Scheduled
    description     VARCHAR(200),
    downtime_hrs    NUMERIC(6,2),
    parts_cost      NUMERIC(10,2),
    labour_cost     NUMERIC(10,2),
    total_cost      NUMERIC(10,2)
);

INSERT INTO maintenance_logs (equip_id, maint_date, maint_type, description, downtime_hrs, parts_cost, labour_cost, total_cost) VALUES
(1,  '2023-01-15', 'Preventive', '250hr service — oil, filters, grease',      4.0,  8500,  3500,  12000),
(2,  '2023-01-20', 'Breakdown',  'Hydraulic pump failure — replacement',      16.0, 45000, 12000, 57000),
(3,  '2023-01-10', 'Breakdown',  'Track shoe broken — replaced 3 shoes',       8.0, 22000,  8000, 30000),
(5,  '2023-01-25', 'Preventive', '500hr service — complete overhaul',         12.0, 18000,  8000, 26000),
(8,  '2023-01-18', 'Scheduled',  'Wire rope inspection and lubrication',       2.0,  1200,  2500,  3700),
(9,  '2023-01-08', 'Breakdown',  'Slewing ring bearing failure',              24.0, 85000, 18000,103000),
(10, '2023-01-12', 'Preventive', '250hr service — kelly bar greasing',         6.0, 12000,  4500, 16500),
(4,  '2023-01-22', 'Breakdown',  'Final drive oil seal leakage — repaired',    5.0,  6500,  4000, 10500),
(1,  '2023-02-20', 'Preventive', '500hr service — major service',              8.0, 15000,  5500, 20500),
(6,  '2023-02-15', 'Breakdown',  'Drum bearing failure — replaced',           10.0, 18000,  6000, 24000),
(11, '2023-01-30', 'Preventive', 'Vibration drum check and oil change',        3.0,  4500,  2500,  7000),
(2,  '2023-02-25', 'Preventive', '250hr service',                              4.0,  8500,  3500, 12000);

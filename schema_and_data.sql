-- ============================================================
-- Pharma Commercial Analytics — Schema & Sample Data
-- Written for PostgreSQL. For MySQL: replace SERIAL with
-- INT AUTO_INCREMENT and DATE stays the same.
-- ============================================================

DROP TABLE IF EXISTS Prescriptions;
DROP TABLE IF EXISTS Sales;
DROP TABLE IF EXISTS HCPs;
DROP TABLE IF EXISTS Sales_Reps;
DROP TABLE IF EXISTS Territories;
DROP TABLE IF EXISTS Products;

-- ---------------------------------------------
CREATE TABLE Territories (
    territory_id   SERIAL PRIMARY KEY,
    territory_name VARCHAR(50) NOT NULL,
    region         VARCHAR(50) NOT NULL
);

CREATE TABLE Products (
    product_id   SERIAL PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL,
    therapy_area VARCHAR(50) NOT NULL,
    launch_date  DATE NOT NULL
);

CREATE TABLE Sales_Reps (
    rep_id        SERIAL PRIMARY KEY,
    rep_name      VARCHAR(50) NOT NULL,
    territory_id  INT REFERENCES Territories(territory_id),
    hire_date     DATE NOT NULL
);

CREATE TABLE HCPs (
    hcp_id        SERIAL PRIMARY KEY,
    hcp_name      VARCHAR(50) NOT NULL,
    specialty     VARCHAR(50) NOT NULL,
    territory_id  INT REFERENCES Territories(territory_id)
);

CREATE TABLE Prescriptions (
    rx_id       SERIAL PRIMARY KEY,
    hcp_id      INT REFERENCES HCPs(hcp_id),
    product_id  INT REFERENCES Products(product_id),
    rx_date     DATE NOT NULL,
    quantity    INT NOT NULL
);

CREATE TABLE Sales (
    sale_id      SERIAL PRIMARY KEY,
    rep_id       INT REFERENCES Sales_Reps(rep_id),
    product_id   INT REFERENCES Products(product_id),
    territory_id INT REFERENCES Territories(territory_id),
    sale_date    DATE NOT NULL,
    units_sold   INT NOT NULL,
    revenue      NUMERIC(10,2) NOT NULL
);

-- ---------------------------------------------
-- Sample data
-- ---------------------------------------------

INSERT INTO Territories (territory_name, region) VALUES
('Northeast-1', 'Northeast'),
('Northeast-2', 'Northeast'),
('Midwest-1',   'Midwest'),
('South-1',     'South'),
('West-1',      'West');

INSERT INTO Products (product_name, therapy_area, launch_date) VALUES
('Cardiozan',   'Cardiology',  '2022-03-01'),
('Neurolex',    'Neurology',   '2021-07-15'),
('Oncovera',    'Oncology',    '2023-01-10'),
('Diabetrix',   'Endocrinology','2020-11-05'),
('Immunova',    'Immunology',  '2023-06-20');

INSERT INTO Sales_Reps (rep_name, territory_id, hire_date) VALUES
('Asha Mehta',    1, '2021-02-01'),
('Ravi Kapoor',   1, '2022-05-15'),
('Lena Fischer',  2, '2020-09-01'),
('Marcus Boyd',   3, '2019-11-20'),
('Priya Nair',    4, '2023-01-05'),
('Tom Alvarez',   5, '2021-06-10');

INSERT INTO HCPs (hcp_name, specialty, territory_id) VALUES
('Dr. Adams',    'Cardiology',   1),
('Dr. Baxter',   'Neurology',    1),
('Dr. Chen',     'Oncology',     2),
('Dr. Diaz',     'Endocrinology',3),
('Dr. Evans',    'Immunology',   4),
('Dr. Farrow',   'Cardiology',   5),
('Dr. Gupta',    'Oncology',     2),
('Dr. Hill',     'Endocrinology',4);

INSERT INTO Prescriptions (hcp_id, product_id, rx_date, quantity) VALUES
(1, 1, '2024-01-10', 30),
(1, 1, '2024-02-14', 45),
(2, 2, '2024-01-20', 20),
(3, 3, '2024-01-15', 10),
(3, 3, '2024-03-02', 15),
(4, 4, '2024-02-05', 60),
(5, 5, '2024-01-25', 25),
(6, 1, '2024-02-18', 35),
(7, 3, '2024-03-10', 12),
(8, 4, '2024-03-15', 50),
(1, 1, '2024-03-20', 40),
(2, 2, '2024-03-22', 22);

INSERT INTO Sales (rep_id, product_id, territory_id, sale_date, units_sold, revenue) VALUES
(1, 1, 1, '2024-01-31', 100, 15000.00),
(1, 1, 1, '2024-02-29', 120, 18000.00),
(2, 2, 1, '2024-01-31', 80,  12000.00),
(2, 2, 1, '2024-02-29', 90,  13500.00),
(3, 3, 2, '2024-01-31', 40,  20000.00),
(3, 3, 2, '2024-02-29', 55,  27500.00),
(4, 4, 3, '2024-01-31', 150, 22500.00),
(4, 4, 3, '2024-02-29', 130, 19500.00),
(5, 5, 4, '2024-01-31', 60,  18000.00),
(5, 5, 4, '2024-02-29', 70,  21000.00),
(6, 1, 5, '2024-01-31', 90,  13500.00),
(6, 1, 5, '2024-02-29', 100, 15000.00),
(1, 1, 1, '2024-03-31', 140, 21000.00),
(3, 3, 2, '2024-03-31', 60,  30000.00),
(4, 4, 3, '2024-03-31', 145, 21750.00);

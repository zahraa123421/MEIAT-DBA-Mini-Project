-- Creation of database tables

CONNECT meiat_training

CREATE TABLE departments (
    department_id NUMBER PRIMARY KEY,
    department_name VARCHAR2(50)
);

DESC departments;

CREATE TABLE employees (
    employee_id NUMBER PRIMARY KEY,
    employee_name VARCHAR2(50),
    department_id NUMBER REFERENCES departments(department_id),
    position VARCHAR2(30),
    phone VARCHAR2(15),
    email VARCHAR2(30)
);

DESC employees;


-- Verification of imported records

SELECT * FROM departments;

SET LINESIZE 180
SET PAGESIZE 50
COLUMN employee_name FORMAT A20
COLUMN position FORMAT A25
COLUMN phone FORMAT A12
COLUMN email FORMAT A25

SELECT * FROM employees;


-- Creation of complex database view

CREATE VIEW employee_department_view AS
SELECT e.employee_name,
       e.position,
       d.department_name,
       COUNT(e.employee_id) OVER (PARTITION BY d.department_name) AS total_employees
FROM employees e
JOIN departments d
ON e.department_id = d.department_id;


-- Verification of complex view

COLUMN department_name FORMAT A20

SELECT * FROM employee_department_view;

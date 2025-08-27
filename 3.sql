/*Lesson 9
Idexes
2024-12-15*/

SHOW INDEXES FROM employees.employees;

SELECT emp.emp_no, 
		emp.last_Name 
FROM employees.employees emp
WHERE emp.last_Name like 'Ranta';

EXPLAIN SELECT emp.emp_no, 
		emp.last_Name 
FROM employees.employees emp
WHERE emp.last_Name like 'Ranta';

CREATE INDEX idx_last_Name ON employees.employees(last_Name);

SELECT * FROM employees;
SELECT emp.emp_no, 
		emp.last_Name 
FROM employees.employees emp
WHERE emp.last_Name like 'Facello';

-- 1st variant
DROP INDEX idx_last_name ON employees.employees;

-- 2nd variant
CREATE INDEX idx_last_Name ON employees.employees(last_Name);

DROP INDEX idx_last_name ON employees.employees 
ALGORITHM = INPLACE
LOCK = DEFAULT;

-- drop PK
CREATE TABLE t(
	pk INT PRIMARY KEY, 
    c VARCHAR(10)
);
DESCRIBE t;
DROP INDEX `PRIMARY` ON t;

SHOW INDEXES FROM employees.employees
WHERE Non_unique = 1;

CREATE TABLE IF NOT EXISTS contacts (
	id INT AUTO_INCREMENT PRIMARY KEY,
	first_name VARCHAR(50) NOT NULL,
	last_name VARCHAR(50) NOT NULL,
	phone VARCHAR(15)NOT NULL,
	email VARCHAR(100) NOT NULL,
	UNIQUE KEY unique_email (email)
);
DESCRIBE contacts;
SHOW INDEXES FROM contacts;

INSERT INTO contacts(first_name,last_name,phone,email)
VALUES('John','Doe','(408)-999-9765','john.doe@mysqltutorial.org');
SELECT * FROM contacts;

DELETE FROM contacts
WHERE id = 3;

CREATE UNIQUE INDEX idx_name_phone
ON contacts(first_name,last_name,phone);
DESCRIBE contacts;
SHOW INDEXES FROM contacts;

INSERT INTO contacts(first_name,last_name,phone,email)
VALUES('john','doe','(408)-999-9785','john1.d@mysqltutorial.org');
SELECT * FROM contacts;
-- Composite idx
CREATE TABLE t2(
	c1 INT AUTO_INCREMENT PRIMARY KEY,
	c2 INT,
	c3 INT,
	c4 INT,
	INDEX idx_t2 (c2,c3,c4)
);
SHOW INDEXES FROM t2;

CREATE TABLE t3(
	c1 INT AUTO_INCREMENT PRIMARY KEY,
	c2 INT,
	c3 INT,
	c4 INT
);
SHOW INDEXES FROM t3;
CREATE INDEX idx_t3 ON t3(c2,c3,c4);
SHOW INDEXES FROM t3;


/*2. Вивести імена менеджерів та назви відділів, якими вони керують.
Таблиці: employees, dept_manager, departments.*/

SELECT emp.emp_no,
		emp.first_name,
        emp.last_name,
        dmng.dept_no,
        dep.dept_name,
        "Active" AS emp_status
FROM employees.dept_manager dmng
INNER JOIN employees.employees emp ON dmng.emp_no = emp.emp_no
INNER JOIN employees.departments dep ON dmng.dept_no = dep.dept_no
WHERE dmng.to_date > CURDATE()
UNION
SELECT emp.emp_no,
		emp.first_name,
        emp.last_name,
        dmng.dept_no,
        dep.dept_name,
        "Non-active" AS emp_status
FROM employees.dept_manager dmng
INNER JOIN employees.employees emp ON dmng.emp_no = emp.emp_no
INNER JOIN employees.departments dep ON dmng.dept_no = dep.dept_no
WHERE dmng.to_date < CURDATE()
ORDER BY emp_status,
		dept_no;
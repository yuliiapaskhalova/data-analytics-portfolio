/*Lesson 10
Export, import
2024-12-17
by VB*/

SELECT *
FROM employees.import_leson_v3;

ALTER TABLE employees.import_leson_v3
CHANGE
birth_date
birth_date DATE;

ALTER TABLE employees.import_leson_v3
CHANGE
hire_date
hire_date DATE;

SELECT *
FROM employees.import_leson_v3 emp_imp
INNER JOIN employees.dept_emp demp ON emp_imp.emp_no = demp.emp_no AND demp.to_date > CURDATE();

SELECT *
FROM employees.import_leson_v3 emp_imp
UNION ALL
SELECT *
FROM employees.`import_leson - sheet1`;

-- Export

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
        
SELECT * FROM employees.salariesbyempnyear_v3;

CREATE DATABASE ImportedData;

-- на основі імпортованого файлу вивести поточну зарплату менеджера
SELECT mnginf.emp_no,
		mnginf.first_name,
        mnginf.last_name,
        mnginf.dept_no,
        mnginf.dept_name,
        sal.salary
FROM importeddata.manager_info mnginf
INNER JOIN employees.salaries sal ON mnginf.emp_no = sal.emp_no AND sal.to_date > CURDATE()
WHERE mnginf.emp_status = "Active";

SELECT *
FROM employees.dept_manager;

-- explore our data
SELECT *
FROM employees.dept_manager dmng
INNER JOIN employees.employees emp ON dmng.emp_no = emp.emp_no
INNER JOIN employees.salaries sal ON emp.emp_no = sal.emp_no
INNER JOIN employees.titles ttl ON emp.emp_no = ttl.emp_no
WHERE emp.emp_no = 110022;

/*3. Знайти всіх працівників, які працювали в одному відділі з датами, що перетинаються.      дата    відділ     працівники
Таблиці: dept_emp. */

CREATE OR REPLACE VIEW employees.v_emp_by_years
AS
SELECT YEAR(sal.from_date) AS YearsReported,
		demp.dept_no,
        emp.emp_no,
        emp.first_name,
        emp.last_name
FROM employees.employees emp
INNER JOIN employees.dept_emp demp ON emp.emp_no = demp.emp_no
INNER JOIN employees.salaries sal ON emp.emp_no = sal.emp_no
WHERE sal.from_date BETWEEN demp.from_date AND demp.to_date
ORDER BY YearsReported,
		demp.dept_no;
        
-- pivot info
SELECT vemp.YearsReported,
		vemp.dept_no,
        COUNT(vemp.emp_no) AS emp_count
FROM employees.v_emp_by_years vemp
GROUP BY vemp.YearsReported,
		vemp.dept_no
ORDER BY vemp.YearsReported,
		vemp.dept_no;
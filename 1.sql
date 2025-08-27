/*Lesson 11
Variables, IF, CASE
2024-12-19
by VB*/

SET @variable1:=100;
SELECT @variable1;

SET @variable2:="Text";
SELECT @variable2;

SET @variable2:=200;
SELECT @variable2;

SET @start_date:='1999-01-01';
SET @end_date:='2000-12-31';

SELECT *
FROM employees.employees emp
WHERE emp.hire_date BETWEEN @start_date AND @end_date;

SET @start_date:=DATE_ADD(CURDATE(), INTERVAL -7 DAY) ;
SET @end_date:=CURDATE();

SELECT @start_date,
		@end_date;

SELECT @max_sal:=MAX(sal.salary) AS MaxSal
FROM employees.salaries sal;

SELECT *
FROM employees.salaries sal
WHERE sal.salary = @max_sal;

/*Виконайте наступні кроки:
1.Створіть змінну яка отримає дату коли було найнято першого співробітника в 2000
році
2.Використовуючи змінну з пункту 1 покажіть співробітників найнятих в день коли
найняли першого співробітника в 2000 році
3.Змініть значення змінної на максимальну дату коли було найнято співробітника в
2000 році
4.Змініть запит з другого пункту так щоб він показав співробітників найнятих в
максимальну дату коли було прийнято співробітника в 200році.*/

SELECT @minhiredate:=MIN(emp.hire_date)
FROM employees.employees emp
WHERE emp.hire_date BETWEEN '2000-01-01' AND '2000-12-31';

SET @first_hire_date_2000:= 
(SELECT
MIN(emp.hire_date)
FROM 
employees.employees emp
WHERE 
YEAR(hire_date) = 2000
);

SELECT *
FROM employees.employees emp
WHERE emp.hire_date = @minhiredate;

SELECT @maxhiredate:=MAX(emp.hire_date)
FROM employees.employees emp
WHERE emp.hire_date BETWEEN '2000-01-01' AND '2000-12-31';

SET @maxhiredate =
(
SELECT MAX(emp.hire_date)
FROM employees.employees emp
WHERE emp.hire_date BETWEEN '2000-01-01' AND '2000-12-31'
);

SELECT *
FROM employees.employees emp
WHERE emp.hire_date = @maxhiredate;

-- IF example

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


SELECT emp.emp_no,
		emp.first_name,
        emp.last_name,
        dmng.dept_no,
        dep.dept_name,
        IF(dmng.to_date > CURDATE(), "Active", "Non-active")  AS MngStatus
FROM employees.dept_manager dmng
INNER JOIN employees.employees emp ON dmng.emp_no = emp.emp_no
INNER JOIN employees.departments dep ON dmng.dept_no = dep.dept_no
ORDER BY MngStatus,
		dmng.dept_no;
 
-- 1st SUM + IF 
SELECT SUM(IF(title ='Staff', 1,0)) AS Staff,
		SUM(IF(title ='Senior Staff', 1,0)) AS 'Senior Staff'
FROM titles;

-- 2nd
SELECT ttl.title,
		COUNT(ttl.emp_no) AS CountOfemp
FROM employees.titles ttl
WHERE ttl.title = "Staff" OR ttl.title="Senior Staff"
GROUP BY ttl.title;
-- -----------------------------------------------------------------
-- 1st
SELECT
	COUNT(IF(title ='Assistant Engineer',1,NULL)) 'Assistant Engineer',
	COUNT(IF(title ='Senior Staff',1,NULL)) 'Senior Staff',
	COUNT(IF(title ='Engineer', 1,NULL)) 'Engineer',
	COUNT(IF(title ='Staff', 1,NULL)) 'Staff',
	COUNT(IF(title ='Technique Leader', 1,NULL)) 'Technique Leader',
	COUNT(IF(title ='Senior Engineer',1,NULL)) 'Senior Engineer',
	COUNT(IF(title ='Manager',1,NULL)) 'Manager'
FROM
titles;
-- 2nd
SELECT ttl.title,
		COUNT(ttl.emp_no) AS CountOfemp
FROM employees.titles ttl
GROUP BY ttl.title;

/*Для співробітників найнятих у 1999 році виведіть два поля, перше кількість
прийнятих жінок, кількість прийнятих чоловіків.  */
-- 1st IF + COUNT/SUM
SET @start_date = '1999-01-01';
SET @end_date = '1999-12-31';

SELECT SUM(IF(emp.gender = "M",1,0)) AS Male,
		SUM(IF(emp.gender = "F",1,0)) AS Female
FROM employees.employees emp
WHERE emp.hire_date BETWEEN @start_date AND @end_date;

-- 2nd
SELECT emp.gender,
		COUNT(emp.emp_no) AS CountOfEmp
FROM employees.employees emp
WHERE emp.hire_date BETWEEN @start_date AND @end_date
GROUP BY emp.gender;

-- категоризувати співробітників за віком на момент прийому на роботу
CREATE OR REPLACE VIEW v_AgeGroup
AS
SELECT emp.emp_no,
		emp.first_name,
        emp.last_name,
        emp.birth_date,
        emp.hire_date,
        TIMESTAMPDIFF(YEAR, emp.birth_date,  emp.hire_date) AS Age,
        CASE
			WHEN TIMESTAMPDIFF(YEAR, emp.birth_date,  emp.hire_date) BETWEEN 18 AND 20 THEN "18-20"
            WHEN TIMESTAMPDIFF(YEAR, emp.birth_date,  emp.hire_date) BETWEEN 21 AND 30 THEN "21-30"
			WHEN TIMESTAMPDIFF(YEAR, emp.birth_date,  emp.hire_date) BETWEEN 31 AND 40 THEN "31-40"
            WHEN TIMESTAMPDIFF(YEAR, emp.birth_date,  emp.hire_date) BETWEEN 41 AND 50 THEN "41-50"
            ELSE "50+"
        END AS AgeGroup
FROM employees.employees emp;
-- pivot data
SELECT vage.AgeGroup,
		COUNT(vage.emp_no) AS CountOfEmp
FROM employees.v_agegroup vage
GROUP BY vage.AgeGroup
ORDER BY CountOfEmp DESC;

SELECT SUM(case when title ='Staff' then 1 else 0 end) as Staff,
		SUM(case when title ='Senior Staff' then 1 else 0 end) as 'Senior Staff'
FROM titles;

/*Зробіть сегментацію бази співробітників.
Сегмент A – Всі співробітники прийняті на роботу до 1990 року
Сегмент В – Співробітники прийняті на роботу після 1990 року і працюють в
відділі Finance
Сегмент С – Співробітники прийняті на роботу після 1990 року і працюють в
відділі Marketing або Production
Сегмент D – Всі інші хто не потрапив до вище зазначених сегментів.
Необхідно вивести два поля номер співробітника та його сегмент. */

CREATE VIEW v_EmpSegments
AS
SELECT emp.emp_no,
		CASE
			WHEN emp.hire_date < '1990-01-01' THEN "A"
            WHEN emp.hire_date >= '1990-01-01' AND dep.dept_name = "Finance" THEN "B"
            WHEN emp.hire_date >= '1990-01-01' AND (dep.dept_name = "Marketing" OR dep.dept_name = "Production") THEN "C"
            ELSE "D"
        END AS Segment
FROM employees.employees emp
INNER JOIN employees.dept_emp demp ON emp.emp_no = demp.emp_no AND demp.to_date > CURDATE()
INNER JOIN employees.departments dep ON demp.dept_no = dep.dept_no
ORDER BY emp.emp_no;

SELECT v_seg.Segment,
		COUNT(v_seg.emp_no) AS CountOfEmp
FROM employees.v_empsegments v_seg
GROUP BY v_seg.Segment
ORDER BY v_seg.Segment;
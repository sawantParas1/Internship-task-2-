
SELECT first_name, last_name, length
FROM participant
JOIN jump ON participant.id = jump.participant_id
WHERE length > (SELECT AVG(length) FROM jump);

SELECT employee_number, name
FROM employees emp
WHERE salary > (
  SELECT AVG(salary)
  FROM employees
  WHERE department = emp.department
);

WITH avg_students AS (
  SELECT district_id, AVG(students) AS average_students
  FROM schools
  GROUP BY district_id
)
SELECT s.school_name, s.district_id, avg.average_students
FROM schools s
JOIN avg_students avg ON s.district_id = avg.district_id;


WITH cte_category_counts AS (
  SELECT c.category_id, c.category_name, COUNT(p.product_id) AS product_count
  FROM production.products p
  JOIN production.categories c ON c.category_id = p.category_id
  GROUP BY c.category_id, c.category_name
),
cte_category_sales AS (
  SELECT p.category_id, SUM(i.quantity * i.list_price * (1 - i.discount)) AS sales
  FROM sales.order_items i
  JOIN production.products p ON p.product_id = i.product_id
  JOIN sales.orders o ON o.order_id = i.order_id
  WHERE order_status = 4
  GROUP BY p.category_id
)
SELECT c.category_id, c.category_name, c.product_count, s.sales
FROM cte_category_counts c
JOIN cte_category_sales s ON s.category_id = c.category_id
ORDER BY c.category_name;

WITH RECURSIVE RecursiveCTE AS (
  SELECT EmployeeID, FirstName, LastName, ManagerID, 1 AS Level
  FROM Employees
  WHERE ManagerID IS NULL

  UNION ALL

  SELECT e.EmployeeID, e.FirstName, e.LastName, e.ManagerID, rc.Level + 1
  FROM Employees e
  JOIN RecursiveCTE rc ON e.ManagerID = rc.EmployeeID
)
SELECT EmployeeID, FirstName, LastName, ManagerID, Level
FROM RecursiveCTE;

SELECT depname, empno, salary,
  AVG(salary) OVER (PARTITION BY depname) AS avg_salary
FROM empsalary;

WITH DeptStats AS (
  SELECT
    DepartmentID,
    AVG(Salary) AS AvgSalary
  FROM Employees
  GROUP BY DepartmentID
),
RankedEmps AS (
  SELECT
    e.EmployeeID,
    e.Name,
    e.DepartmentID,
    e.Salary,
    RANK() OVER (PARTITION BY e.DepartmentID ORDER BY e.Salary DESC) AS SalaryRank,
    AVG(e.Salary) OVER (PARTITION BY e.DepartmentID) AS DeptAvg
  FROM Employees e
)
SELECT
  re.EmployeeID,
  re.Name,
  re.DepartmentID,
  re.Salary,
  re.DeptAvg,
  re.Salary - re.DeptAvg AS AboveAverage,
  re.SalaryRank
FROM RankedEmps re
WHERE re.SalaryRank <= 3;


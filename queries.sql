-- 1. Which tickets are still open, oldest first?
SELECT id, category, priority, opened_at
FROM tickets
WHERE status = 'Open'
ORDER BY opened_at;

-- 2. How many tickets are open vs closed?
SELECT status, COUNT(*) AS total
FROM tickets
GROUP BY status;

-- 3. Which OPEN tickets are older than 3 days?
SELECT *
FROM tickets
WHERE status = 'Open' AND opened_at < NOW() - INTERVAL '3 days';

-- 4. How many tickets does each customer have?
SELECT c.name, COUNT(*) AS tickets
FROM tickets t
JOIN customers c ON c.id = t.customer_id
GROUP BY c.name;

-- 5. Which customer has the most Critical or Highest tickets?
SELECT c.name, COUNT (*) AS Total
FROM tickets t
JOIN customers c ON t.customer_id =c.id
WHERE t.priority= 'Critical' OR t.priority= 'High'
GROUP BY c.name
ORDER BY Total DESC
LIMIT 1;

 --6. Which category gets the most tickets?
Select category, count(*) AS Total
FROM tickets
GROUP BY tickets.category
ORDER BY Total DESC
LIMIT 1
;

--7. What's the average resolution time per category?

SELECT category, AVG(closed_at - opened_at) AS Average_Time
FROM tickets t
WHERE closed_at IS NOT NULL
GROUP BY t.category;

--8. How many tickets were open each month?
SELECT DATE_TRUNC('month',opened_at) AS Month, COUNT(*) AS total
FROM tickets
GROUP BY month
ORDER BY month;

--9. Which company has the most tickets?
SELECT company, Count(*) AS Total
FROM tickets t
JOIN customers c
	ON t.customer_id=c.id
GROUP BY company
ORDER BY Total DESC
Limit 1
;

--10. How many Jira issues are in each status
SELECT status, Count(*) AS Total
FROM jira_issues
GROUP BY status;


-- Bonus: Which Jira issues are still To Do, oldest first?
SELECT *
FROM jira_issues
WHERE status = 'To Do'
ORDER BY created;

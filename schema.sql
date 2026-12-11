/*
  schema.sql: creates the tables for support-ticket-api.
  Run this once in a new, empty "helpdesk" database (pgAdmin > helpdesk > Query Tool > F5).
*/

-- Customers who open tickets
CREATE TABLE customers (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  company TEXT
);

-- Support tickets (each one belongs to a customer)
CREATE TABLE tickets (
  id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(id),
  category TEXT,
  priority TEXT,
  status TEXT,
  opened_at TIMESTAMP,
  closed_at TIMESTAMP
);

-- Issues copied from Jira by jira_sync.py
CREATE TABLE jira_issues (
  key TEXT PRIMARY KEY,
  summary TEXT,
  status TEXT,
  created TIMESTAMP
);

-- Sample data so the API has tickets to return
INSERT INTO customers (name, company) VALUES
 ('Maria Lopez','First Coast CU'), ('John Smith','Garden State CU'),
 ('Aisha Khan','Hudson Bank'),     ('Leo Park','First Coast CU');

INSERT INTO tickets (customer_id, category, priority, status, opened_at, closed_at) VALUES
 (1,'Login','High','Closed','2026-11-01 09:00','2026-11-01 10:30'),
 (1,'Printing','Low','Closed','2026-11-02 11:00','2026-11-04 15:00'),
 (2,'Remote Access','High','Open','2026-11-03 08:15',NULL),
 (3,'Login','Medium','Closed','2026-11-03 13:00','2026-11-03 13:45'),
 (4,'Database','Critical','Closed','2026-11-05 02:00','2026-11-05 06:00'),
 (2,'Login','Low','Open','2026-11-06 10:00',NULL),
 (3,'Remote Access','High','Closed','2026-11-07 09:30','2026-11-08 09:30');

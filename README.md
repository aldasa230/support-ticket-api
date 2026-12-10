# support-ticket-api

A support ticket API built with Python and FastAPI that lets you create, close and search for support tickets stored in PostgreSQL. A Python script pulls issues from Jira into PostgreSQL, and the API is covered by 22 automated Postman tests that check status codes, response times, and the full create, find and close flow.

## Tech used

- **Python + FastAPI**: the language and framework the Support Ticket API is built with
- **Uvicorn**: runs the API server
- **PostgreSQL**: holds the ticket database
- **psycopg2**: lets Python talk to PostgreSQL
- **python-dotenv**: reads secrets (database password, Jira token) from the .env file
- **Jira Cloud REST API**: source of the issues synced into PostgreSQL
- **Postman**: tests the API endpoints with 22 automated tests

## How to run it

1. **Create the database.** In pgAdmin, create a database called `helpdesk`, open its Query Tool, and run `schema.sql`. It creates the `customers`, `tickets` and `jira_issues` tables.

2. **Get the code.**
   ```
   git clone https://github.com/aldasa230/support-ticket-api.git
   cd support-ticket-api
   ```

3. **Set up a virtual environment and install the libraries.**
   ```
   python -m venv .venv
   .venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```
   On a Mac or in Git Bash, activate with `source .venv/bin/activate` (Mac) or `source .venv/Scripts/activate` (Git Bash).

4. **Create a `.env` file** in the project folder with your own values. It's listed in `.gitignore`, so it's never pushed.
   ```
   DATABASE_URL=postgresql://postgres:YOUR_PASSWORD@localhost:5432/helpdesk
   JIRA_SITE=https://YOUR-SITE.atlassian.net
   JIRA_EMAIL=your-atlassian-login@example.com
   JIRA_TOKEN=your-jira-api-token
   ```
   If your password contains special characters, URL-encode them (for example, `@` becomes `%40`).

5. **Start the API.**
   ```
   uvicorn main:app --reload
   ```

6. **Try it out.** Open http://127.0.0.1:8000/docs in your browser to see and test every endpoint.

7. **Optional: sync Jira issues** into the `jira_issues` table.
   ```
   python jira_sync.py
   ```

## Endpoints

| Method | Path | What it does | Success code |
| --- | --- | --- | --- |
| GET | `/health` | Checks the API is running | 200 |
| GET | `/tickets` | Lists all tickets; filter with `?status=Open` | 200 |
| GET | `/tickets/{ticket_id}` | Returns one ticket, or 404 if it doesn't exist | 200 |
| POST | `/tickets` | Creates a new ticket with status Open | 201 |
| PATCH | `/tickets/{ticket_id}/close` | Closes a ticket and records `closed_at` | 200 |
| GET | `/reports/resolution-time` | Average hours to close a ticket, by category | 200 |

Every database query uses parameterized `%s` placeholders to prevent SQL injection.

## Testing

The `postman/` folder holds a Postman collection with **22 automated tests**. One run of the collection:

- Checks every endpoint returns the expected status code in under 500 ms.
- Creates a ticket, saves its id to an environment variable, looks it up, then closes it (chained requests).
- Confirms a missing ticket returns 404, and that the resolution report has no negative times.

![Postman collection run: 22 of 22 tests passing](screenshots/postman-results.png)

## SQL queries

`queries.sql` holds 10 support-style queries against the data, including:

- Open tickets older than 3 days
- The customer and the company with the most tickets
- Average resolution time per category
- Tickets opened per month
- Jira issues by status

## What I learned / what broke

- **A 500 from my own API.** The browser only said "Internal Server Error," so I checked the server logs. The `@` in my database password broke the connection URL, which I fixed by URL-encoding it as `%40`. The `.env` file also had unsaved changes while an old server process was still running. Lesson: a 500 means look at the server side, and config changes only apply after a restart.
- **The Jira sync returned 200 but zero issues.** First, a 404 pointed to a wrong site name in `.env`. Then the call succeeded but returned nothing. I tested authentication with Jira's `/myself` endpoint and found the email in my config was wrong, so Jira treated the script as anonymous. Lesson: a 200 doesn't mean you got the right data.
- **A test that passed for the wrong reason.** My close-ticket request had a hard-coded id, so it kept closing an old ticket instead of the one the run had just created. I spotted it by comparing the ids in the run results and switched to a `{{newTicketId}}` variable.

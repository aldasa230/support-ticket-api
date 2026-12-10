import os, requests
import psycopg2
from dotenv import load_dotenv
load_dotenv()

site = os.environ["JIRA_SITE"]
auth = (os.environ["JIRA_EMAIL"], os.environ["JIRA_TOKEN"])

resp = requests.get(f"{site}/rest/api/3/search/jql",
                    params={"jql": "project = JR ORDER BY created DESC",
                            "fields": "summary,status,priority,created",
                            "maxResults": 50},
                    auth=auth, timeout=15)
resp.raise_for_status()

with psycopg2.connect(os.environ["DATABASE_URL"]) as conn, conn.cursor() as cur:

    for issue in resp.json()["issues"]:
        f = issue["fields"]
        cur.execute("""
            INSERT INTO jira_issues (key, summary, status, created)
            VALUES (%s, %s, %s, %s)
            ON CONFLICT (key) DO UPDATE
            SET summary = EXCLUDED.summary, status = EXCLUDED.status
        """, (issue["key"], f["summary"], f["status"]["name"], f["created"]))


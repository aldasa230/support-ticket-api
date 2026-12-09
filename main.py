import os
import psycopg2
import psycopg2.extras
from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

load_dotenv()
app = FastAPI(title="Support Ticket API")

def db():
    return psycopg2.connect(os.environ["DATABASE_URL"],
                            cursor_factory=psycopg2.extras.RealDictCursor)

class TicketIn(BaseModel):
    customer_id: int
    category: str
    priority: str = "Medium"

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/tickets")
def list_tickets(status: str | None = None):
    with db() as conn, conn.cursor() as cur:
        if status:
            cur.execute("SELECT * FROM tickets WHERE status = %s ORDER BY id", (status,))
        else:
            cur.execute("SELECT * FROM tickets ORDER BY id")
        return cur.fetchall()

@app.get("/tickets/{ticket_id}")
def get_ticket(ticket_id: int):
    with db() as conn, conn.cursor() as cur:
        cur.execute("SELECT * FROM tickets WHERE id = %s", (ticket_id,))
        row = cur.fetchone()
    if not row:
        raise HTTPException(status_code=404, detail="Ticket not found")
    return row

@app.post("/tickets", status_code=201)
def create_ticket(t: TicketIn):
    with db() as conn, conn.cursor() as cur:
        cur.execute("""INSERT INTO tickets (customer_id, category, priority, status, opened_at)
                       VALUES (%s, %s, %s, 'Open', NOW()) RETURNING *""",
                    (t.customer_id, t.category, t.priority))
        return cur.fetchone()

@app.get("/reports/resolution-time")
def resolution_report():
    with db() as conn, conn.cursor() as cur:
        cur.execute("""SELECT category,
                              ROUND(AVG(EXTRACT(EPOCH FROM closed_at - opened_at))/3600, 1)
                              AS avg_hours, COUNT(*) AS closed
                       FROM tickets WHERE closed_at IS NOT NULL
                       GROUP BY category ORDER BY avg_hours DESC""")
        return cur.fetchall()

@app.patch("/tickets/{ticket_id}/close", status_code=200)
def close_ticket(ticket_id: int):
    with db() as conn, conn.cursor() as cur:
        cur.execute("UPDATE tickets SET status = 'Closed', closed_at = NOW() WHERE id = %s RETURNING *", (ticket_id,))
        row = cur.fetchone()
    if not row:
        raise HTTPException(status_code=404, detail="Ticket not found")
    return row
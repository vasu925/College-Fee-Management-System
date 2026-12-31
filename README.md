# College Fee Management System

A Flask + PostgreSQL college fee administration application with separate administrator, teacher and student access. The production database is Supabase PostgreSQL; Flask accesses it server-side using SQLAlchemy and psycopg.

## Included
- Administrator, teacher and student login with role checks
- Admin-managed student and teacher accounts
- Fee assignment by student and academic year
- Payment recording with balance validation
- Unique receipt numbers and downloadable PDF receipts
- Student fee summary and payment history
- Administrative reports
- CSRF protection, password hashing and secure session cookies
- Privacy Policy and Terms and Conditions pages

## Supabase setup
The Supabase project is **college-fee-management** in **ap-south-1**.

1. In Supabase, open Project Settings > Database > Connection string.
2. Choose the **Session pooler** connection string for the Flask server and copy its password securely.
3. In Vercel Project Settings > Environment Variables, set:
   - `DATABASE_URL`: `postgresql+psycopg://...` using the Session pooler host/port and the URL-encoded database password.
   - `SECRET_KEY`: a long, random secret that remains stable across deployments.
   - `COOKIE_SECURE`: `true`
   - `FLASK_DEBUG`: `false`
4. Never use a Supabase service-role key in browser code. This app uses server-side PostgreSQL access; its database URL must remain server-only.
5. Redeploy the Vercel project after setting variables.

The schema is tracked in `supabase/migrations/20261231000000_initial_college_fee_schema.sql` and `schema.sql`. The migration has been applied to the new Supabase project. It creates `user`, `fee` and `payment`, enables RLS and denies browser roles direct table/sequence access. Flask's server-side database connection handles application queries.

## Local setup
Python 3.10+ is required.

Windows PowerShell:
```powershell
py -m venv .venv
.venv\\Scripts\\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

macOS/Linux:
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
```

Set the Supabase `DATABASE_URL` and a stable `SECRET_KEY` in `.env`, then run:
```bash
flask --app app init-db
flask --app app create-admin
flask --app app run
```

Open http://127.0.0.1:5000. The first login page is `/login`. Create student accounts from Admin > Students.

## Database migration and existing data
The new Supabase database is currently initialized with the application schema and contains no imported legacy rows. Existing Aiven data has not been deleted or overwritten. Before switching production traffic, export the old PostgreSQL data and import it into Supabase using a controlled backup/restore process, preserving IDs and relationships. Do not assume the schema migration copies existing records.

## Payment recording
This application records payments the college has actually received through an offline or external payment process. It does not collect card/UPI credentials or claim to process online payments. Staff record the method and optional transaction reference; the system generates a receipt.

## Health check
After the Vercel environment variable is configured and the deployment is live, open `/health/db`. A successful connection returns:
```json
{"status":"ok","database":"connected"}
```
A 503 means the server-side database connection still needs attention. The endpoint never returns credentials.

## Security and launch notes
- Keep `DATABASE_URL` server-only. Do not prefix it with `NEXT_PUBLIC_` or expose it in templates/JavaScript.
- Use a strong, stable `SECRET_KEY`; changing it invalidates existing sessions.
- Keep `COOKIE_SECURE=true` on HTTPS deployments.
- Only authorized college personnel should create accounts and record payments.
- Configure Supabase backups and test restore/reconciliation before relying on this system as the college's sole financial ledger.
- Replace legal-page placeholders with institution-approved details.

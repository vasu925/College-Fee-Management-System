-- College Fee Management System: initial Supabase PostgreSQL schema
-- Applied to project zfanohkbqoxgasdktfia. RLS is enabled and browser roles
-- have no table or sequence privileges. Flask connects with a server-only DB URL.

CREATE TABLE IF NOT EXISTS public."user" (
  id SERIAL PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'student',
  student_id VARCHAR(40) UNIQUE,
  department VARCHAR(100),
  academic_year VARCHAR(30),
  created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_user_email ON public."user"(email);
CREATE INDEX IF NOT EXISTS ix_user_student_id ON public."user"(student_id);

CREATE TABLE IF NOT EXISTS public.fee (
  id SERIAL PRIMARY KEY,
  student_id INTEGER NOT NULL REFERENCES public."user"(id) ON DELETE CASCADE,
  fee_name VARCHAR(120) NOT NULL,
  academic_year VARCHAR(30) NOT NULL,
  total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount > 0),
  due_date DATE,
  created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_fee_student_id ON public.fee(student_id);

CREATE TABLE IF NOT EXISTS public.payment (
  id SERIAL PRIMARY KEY,
  receipt_no VARCHAR(32) NOT NULL UNIQUE,
  student_id INTEGER NOT NULL REFERENCES public."user"(id) ON DELETE CASCADE,
  fee_id INTEGER NOT NULL REFERENCES public.fee(id) ON DELETE CASCADE,
  amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
  payment_method VARCHAR(30) NOT NULL,
  reference VARCHAR(100),
  notes VARCHAR(250),
  recorded_by INTEGER NOT NULL REFERENCES public."user"(id),
  paid_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_payment_receipt_no ON public.payment(receipt_no);
CREATE INDEX IF NOT EXISTS ix_payment_student_id ON public.payment(student_id);
CREATE INDEX IF NOT EXISTS ix_payment_fee_id ON public.payment(fee_id);
CREATE INDEX IF NOT EXISTS ix_payment_recorded_by ON public.payment(recorded_by);

ALTER TABLE public."user" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fee ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public."user", public.fee, public.payment FROM anon, authenticated;
REVOKE ALL ON SEQUENCE public."user_id_seq", public.fee_id_seq, public.payment_id_seq FROM anon, authenticated;

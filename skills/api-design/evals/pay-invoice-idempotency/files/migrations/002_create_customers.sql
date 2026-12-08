CREATE TABLE customers (
  id text PRIMARY KEY,
  tenant_id text NOT NULL,
  name text NOT NULL,
  email text NOT NULL,
  default_payment_method_id text,
  created_at timestamptz NOT NULL DEFAULT now()
);

DROP TABLE IF EXISTS report_status_history CASCADE;
DROP TABLE IF EXISTS reports CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
  id            serial PRIMARY KEY,
  name          varchar(120) NOT NULL,
  email         varchar(160) UNIQUE NOT NULL,
  password_hash varchar(120) NOT NULL,
  role          varchar(20)  NOT NULL DEFAULT 'citizen',
  points        integer      NOT NULL DEFAULT 0,
  created_at    timestamptz  NOT NULL DEFAULT now()
);

CREATE TABLE reports (
  id           serial PRIMARY KEY,
  user_id      integer NOT NULL REFERENCES users(id),
  type         varchar(60)  NOT NULL,
  title        varchar(150) NOT NULL,
  description  text NOT NULL,
  photo_url    varchar(255) NOT NULL,
  latitude     double precision NOT NULL,
  longitude    double precision NOT NULL,
  address_ref  varchar(200),
  status       varchar(20)  NOT NULL DEFAULT 'pendiente',
  created_at   timestamptz  NOT NULL DEFAULT now(),
  updated_at   timestamptz  NOT NULL DEFAULT now()
);

CREATE TABLE report_status_history (
  id          serial PRIMARY KEY,
  report_id   integer NOT NULL REFERENCES reports(id) ON DELETE CASCADE,
  old_status  varchar(20) NOT NULL,
  new_status  varchar(20) NOT NULL,
  changed_by  integer REFERENCES users(id),
  changed_at  timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_reports_user   ON reports(user_id);
CREATE INDEX idx_reports_status ON reports(status);
CREATE INDEX idx_reports_type   ON reports(type);

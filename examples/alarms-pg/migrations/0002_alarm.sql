CREATE TYPE alarm_state AS ENUM ('raised', 'acknowledged', 'on_hold', 'resolved');

CREATE TABLE alarm (
  id text PRIMARY KEY,
  device_id text NOT NULL REFERENCES device (id) ON DELETE CASCADE,
  rule text NOT NULL,
  message text NOT NULL,
  state alarm_state NOT NULL DEFAULT 'raised',
  raised_at timestamptz NOT NULL DEFAULT now(),
  acknowledged_at timestamptz,
  acknowledged_by text,
  repeats integer NOT NULL DEFAULT 0,
  downtime_seconds integer,
  labels text[] NOT NULL DEFAULT '{}'
);

-- A device has at most one unresolved alarm per rule. The check uses this to prove `:optional`.
CREATE UNIQUE INDEX alarm_unresolved_idx ON alarm (device_id, rule) WHERE state <> 'resolved';

COMMENT ON COLUMN alarm.id IS '@brand AlarmId';

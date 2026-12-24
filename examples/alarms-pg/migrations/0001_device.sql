CREATE TYPE device_state AS ENUM ('online', 'offline', 'retired');

CREATE TABLE site (
  id text PRIMARY KEY,
  name text NOT NULL,
  time_zone text NOT NULL DEFAULT 'UTC'
);

CREATE TABLE device (
  id text PRIMARY KEY,
  site_id text NOT NULL REFERENCES site (id) ON DELETE CASCADE,
  serial_number text NOT NULL UNIQUE,
  label text NOT NULL,
  state device_state NOT NULL DEFAULT 'offline',
  battery_percent double precision,
  settings jsonb,
  installed_on date
);

CREATE INDEX device_site_idx ON device (site_id);

-- A brand gives a column an id type. Foreign keys pass it on, so device.site_id is a SiteId too.
COMMENT ON COLUMN site.id IS '@brand SiteId';
COMMENT ON COLUMN device.id IS '@brand DeviceId';

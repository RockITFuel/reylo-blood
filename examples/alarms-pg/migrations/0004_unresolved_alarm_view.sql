CREATE VIEW unresolved_alarm AS
  SELECT id, device_id, message FROM alarm WHERE state <> 'resolved';

-- A view keeps no foreign keys, so its columns need a brand of their own.
COMMENT ON COLUMN unresolved_alarm.device_id IS '@brand DeviceId';

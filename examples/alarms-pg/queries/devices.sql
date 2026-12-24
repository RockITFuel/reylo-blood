-- name: FindDevice :optional
-- params: alarms.DeviceParams
-- row: alarms.DeviceRow
SELECT id, site_id, label, state, battery_percent, settings, installed_on
FROM device
WHERE id = $1;

-- Every device of a site, also the ones without an alarm.
-- name: DevicesWithAlarms :many
-- params: alarms.SiteParams
-- row: alarms.DeviceAlarmRow
SELECT d.id, d.label, a.id AS alarm_id, a.state AS alarm_state, coalesce(a.repeats, 0) AS repeats
FROM device d
LEFT JOIN alarm a ON a.device_id = d.id AND a.state <> 'resolved'
WHERE d.site_id = $1
ORDER BY d.label, a.id;

-- name: RaiseAlarm :one
-- params: alarms.RaiseParams
-- row: alarms.RaisedRow
INSERT INTO alarm (id, device_id, rule, message)
VALUES ($1, $2, $3, $4)
RETURNING id, state, raised_at;

-- name: FindAlarm :optional
-- params: alarms.AlarmParams
-- row: alarms.AlarmRow
SELECT id, device_id, message, state, acknowledged_at, acknowledged_by, snoozed_until, labels
FROM alarm
WHERE id = $1;

-- `alarm_unresolved_idx` allows one unresolved alarm per device and rule.
-- name: UnresolvedForRule :optional
-- params: alarms.RuleParams
-- row: alarms.RepeatsRow
SELECT id, repeats
FROM alarm
WHERE device_id = $1 AND rule = $2 AND state <> 'resolved';

-- name: AlarmTotals :one
-- params: alarms.DeviceParams
-- row: alarms.TotalsRow
SELECT count(*) AS alarms, sum(downtime_seconds) AS downtime_seconds, max(raised_at) AS last_raised_at
FROM alarm
WHERE device_id = $1;

-- name: AcknowledgeAlarm :optional
-- params: alarms.AcknowledgeParams
-- row: alarms.AcknowledgedRow
UPDATE alarm SET state = 'acknowledged', acknowledged_at = now(), acknowledged_by = $2
WHERE id = $1 AND state = 'raised'
RETURNING id, state, acknowledged_at;

-- name: ResolveAlarmsOfDevice :exec
-- params: alarms.DeviceParams
UPDATE alarm SET state = 'resolved'
WHERE device_id = $1 AND state <> 'resolved';

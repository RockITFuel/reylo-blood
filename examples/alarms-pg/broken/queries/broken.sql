-- `repeats` is an integer, the struct says str.
-- name: WrongType :many
-- params: alarms_broken.DeviceParams
-- row: alarms_broken.WrongTypeRow
SELECT id, repeats FROM alarm WHERE device_id = $1;

-- `snoozed_until` can be null, the struct has no Option.
-- name: NullableAsRequired :many
-- params: alarms_broken.DeviceParams
-- row: alarms_broken.SnoozeRow
SELECT id, snoozed_until FROM alarm WHERE device_id = $1;

-- Nothing makes device_id unique, so this is no `:one`.
-- name: NotOneRow :one
-- params: alarms_broken.DeviceParams
-- row: alarms_broken.MessageRow
SELECT message FROM alarm WHERE device_id = $1;

-- The struct passes an AlarmId where the column is a DeviceId.
-- name: SwappedId :many
-- params: alarms_broken.SwappedParams
-- row: alarms_broken.MessageRow
SELECT message FROM alarm WHERE device_id = $1;

-- name: RenamedColumn :many
-- params: alarms_broken.DeviceParams
-- row: alarms_broken.MessageRow
SELECT title AS message FROM alarm WHERE device_id = $1;

-- Postgres keeps no NOT NULL for the columns of a view.
-- name: ThroughView :many
-- params: alarms_broken.DeviceParams
-- row: alarms_broken.MessageRow
SELECT message FROM unresolved_alarm WHERE device_id = $1;

-- Each side gives at most one row, the two together can give two.
-- name: UnionOfTwo :optional
-- row: alarms_broken.MessageRow
SELECT message FROM alarm WHERE id = 'a'
UNION
SELECT message FROM alarm WHERE id = 'b';

-- name: Recursive :many
-- row: alarms_broken.MessageRow
WITH RECURSIVE r AS (SELECT 'x' AS message UNION ALL SELECT message || 'x' FROM r WHERE length(message) < 3)
SELECT message FROM r;

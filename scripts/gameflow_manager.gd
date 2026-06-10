extends Node

## Process-lifetime wrapper around the GameFlow SDK (addons/gameflow).
## Autoloaded as GameFlowManager. Inert until start() is called, which only
## happens on dedicated servers — clients and local hosts never touch the SDK.

var gf := GameFlow.new()
var active := false


## Connects to the GameFlow runtime (or local mode off-platform). Call once,
## before hosting.
func start() -> GameFlowResult:
	var res: GameFlowResult = await gf.start()
	if not res.ok:
		push_error("[GameFlow] start failed: %s (%s)" % [res.message, res.code])
		return res
	active = true
	print("[GameFlow] connected | mode=%s region=%s build=%s" % [gf.mode, gf.region, gf.build_id])
	var payload_res: GameFlowResult = await gf.payload()
	if payload_res.ok and payload_res.value != null:
		print("[GameFlow] launch payload: %s" % payload_res.value)
	gf.on_payload_change(
		func(next: Variant) -> void:
			print("[GameFlow] payload changed: %s" % str(next))
	)
	gf.health_degraded.connect(
		func() -> void:
			push_warning("[GameFlow] health pings failing; the server may be marked unhealthy")
	)
	return res


## The port the platform assigned, or `fallback` when running off-platform.
func server_port(fallback: int) -> int:
	if active and gf.ports.default != null:
		return gf.ports.default
	return fallback


## Marks the server ready. Automatic health reporting starts here.
func mark_ready() -> void:
	if not active:
		return
	var res: GameFlowResult = await gf.ready()
	if not res.ok:
		push_error("[GameFlow] ready failed: %s" % res.message)


## Registers a player session. Returns the SDK result so callers can react to
## SERVER_FULL etc. (no-op success when inactive).
func track(session_id: String) -> GameFlowResult:
	if not active:
		return GameFlowResult.success()
	var res: GameFlowResult = await gf.players.track(session_id)
	if res.ok:
		print("[GameFlow] player joined | %d/%d" % [gf.players.count(), gf.players.capacity()])
	return res


func untrack(session_id: String) -> void:
	if not active:
		return
	await gf.players.untrack(session_id)
	print("[GameFlow] player left | %d/%d" % [gf.players.count(), gf.players.capacity()])


## Clean shutdown; the platform terminates the process afterwards.
func shutdown() -> void:
	if not active:
		return
	active = false
	await gf.shutdown()

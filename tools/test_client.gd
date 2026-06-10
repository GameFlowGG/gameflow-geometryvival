extends SceneTree
# Headless smoke-test client: connects an ENet peer to a running dedicated
# server so player tracking can be observed, stays a few seconds, disconnects.
#   godot --headless --path . --script res://tools/test_client.gd

const HOST := "127.0.0.1"
const PORT := 9999


func _initialize() -> void:
	_run()


func _run() -> void:
	# The root window is not available yet during _initialize().
	await process_frame
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(HOST, PORT)
	if err != OK:
		printerr("[test-client] create_client failed: %s" % error_string(err))
		quit(1)
		return
	peer.get_host().compress(ENetConnection.COMPRESS_ZLIB)
	root.multiplayer.multiplayer_peer = peer
	root.multiplayer.connected_to_server.connect(
		func() -> void:
			print("[test-client] connected, peer id %d" % root.multiplayer.get_unique_id())
	)
	root.multiplayer.connection_failed.connect(
		func() -> void:
			printerr("[test-client] connection failed")
			quit(1)
	)
	await create_timer(4.0).timeout
	print("[test-client] disconnecting")
	peer.close()
	await create_timer(1.0).timeout
	quit(0)

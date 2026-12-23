extends Node
class_name OfflineLanQrMultiplayer

const LAN_PORT: int = 7789
var peer := ENetMultiplayerPeer.new()

func host_offline_room(local_ip: String) -> String:
	if peer.create_server(LAN_PORT, 16) == OK:
		multiplayer.multiplayer_peer = peer
	return "omnigame://join?ip=%s&port=%d" % [local_ip, LAN_PORT]

func join_from_qr(ip_address: String) -> Error:
	var err := peer.create_client(ip_address, LAN_PORT)
	if err == OK:
		multiplayer.multiplayer_peer = peer
	return err

extends Node

var steam_id:int
var steam_name:String
var steam_api = null
func _ready() -> void:
	set_process(false)
	#if Engine.has_singleton("Steam"):
		#steam_api = Engine.get_singleton("Steam")
		#initialize_steam()
	#else:
		#set_process(false)
func _process(delta: float) -> void:
	if steam_api != null:
		steam_api.run_callbacks()

func initialize_steam():
	var init_response:Dictionary= steam_api.steamInitEx()
	if init_response['status'] == 0:
		var m_name:String  = steam_api.getPersonaName()
		var m_id:int = steam_api.getSteamID()
		var m_app_id:int = steam_api.getAppID()
		steam_id = m_id
		steam_name = m_name
		SessionData.player_name = steam_name
		print("steam初始化成功 ",m_name," ID: ",m_id," AppID: ",m_app_id)
	else:
		print("steam初始化失败")

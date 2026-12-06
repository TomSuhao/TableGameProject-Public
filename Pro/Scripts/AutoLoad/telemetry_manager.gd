extends Node

signal faction_stats_update

enum RequestType{
	UPLOAD,
	DOWNLOAD,
}
const TITLE_ID: String = BackendConfig.PLAYFAB_TITLE_ID
const API_ENDPOINT: String = BackendConfig.PLAYFAB_API_ENDPOINT

var auth_request:HTTPRequest = HTTPRequest.new()
var event_request:HTTPRequest = HTTPRequest.new()
var stats_request:HTTPRequest = HTTPRequest.new()

var match_data:Dictionary
var session_ticket:String = ""
var request_type:RequestType
var faction_stats:Dictionary
func _ready() -> void:
	add_child(auth_request)
	add_child(event_request)
	add_child(stats_request)
	auth_request.accept_gzip = false
	event_request.accept_gzip = false
	stats_request.accept_gzip = false
	auth_request.request_completed.connect(_on_login_completed)
	event_request.request_completed.connect(_on_event_uploaded)
	stats_request.request_completed.connect(_on_stats_received)
func on_game_end(game:GameState):
	if not multiplayer.is_server():
		return
	match_data = _build_match_summary(game)
	request_type = RequestType.UPLOAD
	var id = OS.get_unique_id().replace("{","").replace("}","").replace("-","")
	var url = API_ENDPOINT + "/Client/LoginWithCustomID"
	var request_body = JSON.stringify({
		"TitleId":TITLE_ID,
		"CustomId":id,
		"CreateAccount":true
	})
	var headers = ["Content-Type: application/json"]
	auth_request.request(url,headers,HTTPClient.METHOD_POST,request_body)
func on_fetch_faction_stats():
	var id = OS.get_unique_id().replace("{","").replace("}","").replace("-","")
	var url = API_ENDPOINT + "/Client/LoginWithCustomID"
	var request_body = JSON.stringify({
		"TitleId":TITLE_ID,
		"CustomId":id,
		"CreateAccount":true
	})
	request_type = RequestType.DOWNLOAD
	var headers = ["Content-Type: application/json"]
	auth_request.request(url,headers,HTTPClient.METHOD_POST,request_body)
func _on_login_completed(result:int,response_code:int,headers:PackedStringArray,body:PackedByteArray):
	if response_code == 200:
		var response = JSON.parse_string(body.get_string_from_utf8())
		session_ticket = response["data"]["SessionTicket"]
		match request_type:
			RequestType.UPLOAD:
				_updload_match_event()
			RequestType.DOWNLOAD:
				_fetch_global_faction_stats()
		print("登录playfab成功")
	else:
		print("playfab 登录失败 ",response_code)
func _updload_match_event():
	var url = API_ENDPOINT + "/Client/WritePlayerEvent"
	var request_body = JSON.stringify({
		"EventName":"match_ended",
		"Body":match_data
	})
	
	var headers = [
		"Content-Type: application/json",
		"X-Authorization: "+session_ticket
	]
	event_request.request(url,headers,HTTPClient.METHOD_POST,request_body)
func _on_event_uploaded(result:int,response_code:int,headers:PackedStringArray,body:PackedByteArray):
	if response_code == 200:
		print("数据上传成功")
	else:
		print("数据上传失败")

func _fetch_global_faction_stats():
	var url = API_ENDPOINT + "/Client/GetTitleData"
	var request_body = JSON.stringify({
		"Keys":["FactionStats"]
	})
	var headers = [
		"Content-Type: application/json",
		"X-Authorization: "+session_ticket
	]
	stats_request.request(url,headers,HTTPClient.METHOD_POST,request_body)
	
func _on_stats_received(result:int,response_code:int,headers:PackedStringArray,body:PackedByteArray):
	if response_code == 200:
		var response = JSON.parse_string(body.get_string_from_utf8())
		var stats_json_string =  response["data"]["Data"]["FactionStats"]
		var faction_stats_dict = JSON.parse_string(stats_json_string)
		print("数据下载成功")
		faction_stats = faction_stats_dict
		faction_stats_update.emit()
		#print(faction_stats)
	else:
		print("数据下载失败")
func _build_match_summary(game:GameState)->Dictionary:
	var faction_score:Dictionary[Enums.FactionType,int]
	for id in game._players:
		var player = game.get_player(id)
		faction_score[player.faction] = player.get_resource_count(Enums.ResourceType.VP)
	return {
		"match_id":game._game_id,
		"faction_score": faction_score
			#{
			#Enums.FactionType.ITARS:182,
			#Enums.FactionType.AMBAS:145,
			#Enums.FactionType.HADSCH_HALLAS:214,
			#Enums.FactionType.GEODENS:220
		#}
	}

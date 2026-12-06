extends Control


@onready var label: Label = $Label
@onready var update_checker: HTTPRequest = $UpdateChecker
@onready var patch_downloader: HTTPRequest = $PatchDownloader
@onready var progress_bar: ProgressBar = $ProgressBar

const  PATCH_SAVE_PATH = "user://latest_patch.pck"
const VERSION_CHECK_URL: String = BackendConfig.VERSION_CHECK_URL
func _ready() -> void:
	if FileAccess.file_exists(PATCH_SAVE_PATH):
		if not ProjectSettings.load_resource_pack(PATCH_SAVE_PATH):
			print("加载更新包失败")
	print("游戏版本号：",SaveManager.load_local_version())
	#check_for_updates()
	label.text = "正在启动游戏"
	start_game()
func _process(delta: float) -> void:
	if patch_downloader.get_http_client_status() == HTTPClient.STATUS_BODY:
		var downloaded = patch_downloader.get_downloaded_bytes()
		var total = patch_downloader.get_body_size()
		
		if total>0:
			progress_bar.value = float(downloaded)/float(total)*100
			label.text = "正在下载更新包："+ str(progress_bar.value)
func check_for_updates():
	label.text = "正在检查更新"
	update_checker.request_completed.connect(_on_version_check_completed)
	update_checker.request(VERSION_CHECK_URL)


func _on_version_check_completed(result:int,response_code:int,headers:PackedStringArray,body:PackedByteArray):
	update_checker.request_completed.disconnect(_on_version_check_completed)
	
	if response_code == 200:
		var json_string = body.get_string_from_utf8()
		var json_data =JSON.parse_string(json_string)
		
		if json_data != null:
			if json_data.version>SaveManager.load_local_version():
				if json_data.version> SaveManager.load_total_version().min_updatable_app_version:
					label.text = "无法更新，请前往资源处重新下载最新版本"
					return
				label.text = "发现新版本，开始下载"
				download_patch(json_data.pck_url)
			else:
				label.text = "当前已经是最新版本"
				start_game()
		else:
			label.text = "版本信息解析失败，正在启动游戏"
			start_game()
	else:
		label.text = "无法连接版本更新服务器，正在启动游戏"
		start_game()
func start_game():
	SceneManager.warmup_resources()
	ConfigLoader.reload_configs()
	await get_tree().create_timer(0.5).timeout 	
	Events.scene_change_request.emit(SceneManager.SceneType.LOBBY)
func download_patch(url:String):
	patch_downloader.download_file = PATCH_SAVE_PATH
	patch_downloader.request_completed.connect(_on_patch_downloaded)
	patch_downloader.request(url)

func _on_patch_downloaded(result:int,response_code:int,headers:PackedStringArray,body:PackedByteArray):
	patch_downloader.request_completed.disconnect(_on_patch_downloaded)
	patch_downloader.download_file = ""
	if response_code == 200:
		label.text = "下载最新版本完成"
		var success = ProjectSettings.load_resource_pack(PATCH_SAVE_PATH)
		if success:
			print("游戏新版本号：",SaveManager.load_local_version())
			start_game()
		else:
			label.text = "数据加载失败"
	else:
		label.text = "下载失败，正在启动游戏"
		start_game()

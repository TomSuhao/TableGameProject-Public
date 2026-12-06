##信号总线
extends Node

#========信号=========
#--------游戏状态改变--------
signal game_state_updated(game,source:String)##game:GameState
#--------保存读取------
signal save_game()
signal load_game(save_name:String)
#-------场景切换---------
signal scene_change_request(type:SceneManager.SceneType)

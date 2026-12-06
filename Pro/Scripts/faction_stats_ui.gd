class_name FactionStatsUI
extends Control

@onready var 超星: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/超星
@onready var 伊塔: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/伊塔
@onready var 人类: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/人类
@onready var 海豚: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/海豚
@onready var 火鸡: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/火鸡
@onready var 蜂人: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/蜂人
@onready var 精矿: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/精矿
@onready var 火人: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/火人
@onready var 格伦: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/格伦
@onready var 异空: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/异空
@onready var 大使: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/大使
@onready var 利爪: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/利爪
@onready var 章鱼: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/章鱼
@onready var 机器: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/机器
@onready var 女王: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/女王
@onready var 智械: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/智械
@onready var 主角: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/主角
@onready var 巨人: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer2/巨人

var faction_dict:Dictionary[Enums.FactionType,HBoxContainer]

func _ready():
	faction_dict[Enums.FactionType.NEVLAS] = 超星
	faction_dict[Enums.FactionType.ITARS] = 伊塔
	faction_dict[Enums.FactionType.TERRANS] = 人类
	faction_dict[Enums.FactionType.LANTIDS] = 海豚
	faction_dict[Enums.FactionType.HADSCH_HALLAS] = 火鸡
	faction_dict[Enums.FactionType.IVITS] = 蜂人
	faction_dict[Enums.FactionType.GEODENS] = 精矿
	faction_dict[Enums.FactionType.BAL_TAKS] = 火人
	faction_dict[Enums.FactionType.XENOS] = 异空
	faction_dict[Enums.FactionType.GLEENS] = 格伦
	faction_dict[Enums.FactionType.AMBAS] = 大使
	faction_dict[Enums.FactionType.TAKLONS] = 利爪
	faction_dict[Enums.FactionType.FIRAKS] = 章鱼
	faction_dict[Enums.FactionType.BESCODS] = 机器
	faction_dict[Enums.FactionType.DARKANIANS] = 女王
	faction_dict[Enums.FactionType.TINKEROIDS] = 智械
	faction_dict[Enums.FactionType.MOWEYDS] = 主角
	faction_dict[Enums.FactionType.SPACE_GIANTS] = 巨人
	
	TelemetryManager.faction_stats_update.connect(display)

func display():
	if TelemetryManager.faction_stats.is_empty():
		TelemetryManager.on_fetch_faction_stats()
	else:
		var faction_stats = TelemetryManager.faction_stats
		for type_name in faction_stats:
			var type = type_name.to_int()
			var faction = faction_stats[type_name]
			faction_dict[type].get_child(1).text = str(int(faction["pick_count"]))
			faction_dict[type].get_child(2).text = str("%.2f" %faction["avg_score"])
			faction_dict[type].get_child(3).text = str("%.2f" %faction["avg_rank"])
			var rate = 100*float(faction.get("first_rank_rate",0))
			faction_dict[type].get_child(4).text = str("%.2f" %faction.get("first_rank_rate",0))
			faction_dict[type].get_child(4).text = str("%.2f" %rate)+" %"
			faction_dict[type].get_child(5).text = str(int(faction["max_score"]))
			
func _on_button_close_button_down() -> void:
	self.hide()

##总结一下能力类型，可以分为4个方向
##1.规则覆盖：直接更改原有规则，原本不行的规则，现在可以了，比如海豚寄生建筑，人类盖亚豆去2区，蜂人宣城，格伦没有绿
##核心判断点：修改了原本的游戏规则
##使用方式：之前行动可以通过的情况不行了，之前不可以的规则以了
##2.规则扩展：增加了系统主动查询的规则数，比如大使换建筑，比如火鸡钱换资源，超心豆盖亚换知识
##核心判断点：新增了可用的规则，
##使用方式：在玩家选择的时候增加了可选内容
##3.数值修饰：更改数值，比如超星豆2倍效能，异空6能量宣城
##核心判断点：在计算中更改了数值
##使用方式：计算时需要更改计算数值
##4.注入事件：在某件事情完成后，增加效果，比如精矿新地形3k，女王新区域2ck，开局多一级科技
##核心判断点：在事件后自动执行，不需要选择
##使用方式：增加行动完成后的事件
class_name AbilityConfig
extends Resource

#===========配置参数=============
@export var id:int
@export_multiline var description:String

#================核心函数===============
#-------------钩子函数----------------
#-----------解锁获得效果-----------
func on_unlock(player:PlayerState,game:GameState):pass
#------------数值更改------------
func modify_power_value(ctx:ResourceSystem.PowerValueContext):pass
func modify_satellite_value(standard_num:int)->int:return standard_num
func modify_federation_power(standard_num:int)->int:return standard_num
func modify_building_power(stardard_num:int,player:PlayerState,tile:Tile)->int:return stardard_num
func modify_ring_value(stardard_num)->int:return stardard_num
#-----------规则覆盖-------------
func override_place_miner_occupy(player:PlayerState,tile:Tile)->bool:return false
func override_advance_level(type:Enums.ResearchType)->bool:return false
func override_gain_qic()->bool:return false
func override_federation_connected()->bool:return false
func override_green_cost_type()->bool:return false
func override_federation_cost_type()->bool:return false
func override_satellite_navi_point()->bool:return false
func override_burn_charge_power()->bool:return false
func override_special_round_phase(player:PlayerState,round_phase:RoundState.RoundPhaseType)->bool:return false
func override_passive_charge()->bool:return false
func override_power_spend(player:PlayerState,num:int)->bool:return false
func override_gaiaformer_expend()->bool:return false
#-----------触发器------------
func apply_trigger_award(player:PlayerState,trigger_type:ScoreEffectConfig.ConditionType):pass
func apply_building_ability_unlock(player:PlayerState,game:GameState,building_type:Enums.BuildingType):pass
func apply_passive_charge_addition_gain(player:PlayerState,game:GameState,building_power:int):pass
func on_round_phase(round_phase:RoundState.RoundPhaseType,player:PlayerState,game:GameState):pass
func on_apply_gaia(player:PlayerState,game:GameState):pass
func validate_enterspace_addition_cost(player:PlayerState)->bool:return true
func execute_enterspace_addtion_cost(player:PlayerState)->bool:return true
func apply_burn_charge_power(player:PlayerState,times:int):pass

class_name MCTSNode
extends RefCounted

var parent:MCTSNode ##父节点
var children:Array[MCTSNode]##子节点
var action_token:BaseCommand ##是通过什么指令来到这个节点
var untried_actions:Array[BaseCommand] #未测试的行动

var visits:float
var total_score:float
var is_dead:bool = false
var is_end:bool = false

func _init(p_parent:MCTSNode,p_action:BaseCommand,p_untried:Array) -> void:
	parent = p_parent
	action_token = p_action
	untried_actions = p_untried

##UCB1公式：平衡收益最高的动作和探索最少的动作
func get_ucb1_score(exploration_weight:float = 1.414)->float:
	if is_dead:
		return -INF
	if visits == 0:
		return INF
	var win_rate = total_score/ visits
	var exploration = exploration_weight *sqrt(log(parent.visits)/visits)
	return win_rate+exploration
	

func get_best_child(exploration_weight:float =1.414)->MCTSNode:
	var best_child:MCTSNode = null
	var best_score:float = -INF
	for child in children:
		var score = child.get_ucb1_score(exploration_weight)
		if score >best_score:
			best_score = score
			best_child = child
	return best_child
func check_and_mark_dead():
	if untried_actions.is_empty() and children.size()>0:
		var all_dead = true
		for child in children:
			if not child.is_dead:
				all_dead = false
				break
		if all_dead:
			self.is_dead
func check_end(game:GameState,id:int):
	if game.get_current_player_id() != id:
		is_end = true
	if action_token is EndTurnCommand:
		is_end = true
func get_message(game:GameState)->Dictionary:
	return {
		"cmd":action_token.get_log_message(game),
		"visits":visits,
		"total_score":total_score,
	}

class_name PaymentSystem

const RESOURCE_ORDER:Array[Enums.ResourceType]=[Enums.ResourceType.KNOWLEDGE,Enums.ResourceType.QIC,Enums.ResourceType.ORE,
	Enums.ResourceType.CREDITS,Enums.ResourceType.POWER,Enums.ResourceType.VP]

#计算出自动快速行动指令次数
static func calculate_exchange(player:PlayerState,cost:Dictionary[Enums.ResourceType,int],burn_power_prefer:bool = true,special_prefer:bool = true)->Dictionary[int,int]:
	var exchange:Dictionary[int,int]
	var sim_player = player.duplicate(true)
	
	for resource in RESOURCE_ORDER:
		var def = get_deficit(sim_player,resource,cost.get(resource,0))
		if def <= 0:
			continue
		
		var strategies = get_strategies_for_player(player,resource,special_prefer,burn_power_prefer)
		for strategy in strategies:
			def = strategy.try_fill_deficit(sim_player,def,exchange)
			if def == 0:
				break
		
		if def >0:
			return {}
	return exchange
static func calculate_power_count(player:PlayerState)->int:
	var context = ResourceSystem.PowerValueContext.new()
	for ability in player.get_abilities():
		ability.modify_power_value(context)
	var powers = player.get_power_count_in_area(Enums.PowerArea.POWER3)
	var power = (powers[PlayerState.PowerType.NORMAL]*context.normal_value+
		powers[PlayerState.PowerType.SPECIAL]*context.special_value)
	return power

static func get_deficit(sim_player:PlayerState,resource:Enums.ResourceType,cost:int)->int:
	var current = sim_player.get_resource_count(resource)
	if resource == Enums.ResourceType.POWER:
		current = calculate_power_count(sim_player)
	return max(0,cost-current)

static func get_strategies_for_player(player:PlayerState,resource:Enums.ResourceType,special_prefer:bool,burn_power_prefer)->Array[ExchangeStratege]:
	var strategies:Array[ExchangeStratege] = []
	match resource:
		Enums.ResourceType.KNOWLEDGE:
			if player.exchanges.has(15):
				if special_prefer:
					strategies = [
						NormalExchangeStrategy.new(15,1),
						BurnPowerStrategy.new(15,1,1,burn_power_prefer)
					]
				else:
					strategies = [
						NormalExchangeStrategy.new(13,1),
						NormalExchangeStrategy.new(2,1),
						BurnPowerStrategy.new(13,1,4,burn_power_prefer),
						BurnPowerStrategy.new(2,1,4,burn_power_prefer),
						NormalExchangeStrategy.new(15,1),
						BurnPowerStrategy.new(15,1,1,burn_power_prefer)
					]
			else:
				strategies = [
					NormalExchangeStrategy.new(19,1),
					NormalExchangeStrategy.new(2,1),
					BurnPowerStrategy.new(2,1,4,burn_power_prefer),
				]
		Enums.ResourceType.QIC:
			strategies = [
				NormalExchangeStrategy.new(20,1),
				NormalExchangeStrategy.new(12,1),
				NormalExchangeStrategy.new(18,1),
				NormalExchangeStrategy.new(3,1),
				BurnPowerStrategy.new(12,1,4,burn_power_prefer),
				BurnPowerStrategy.new(3,1,4,burn_power_prefer),
			]
		Enums.ResourceType.ORE:
			if burn_power_prefer:
				strategies = [
					NormalExchangeStrategy.new(14,2),
					NormalExchangeStrategy.new(10,1),
					NormalExchangeStrategy.new(17,1),
					NormalExchangeStrategy.new(1,1),
					BurnPowerStrategy.new(14,2,6,burn_power_prefer),
					BurnPowerStrategy.new(10,1,4,burn_power_prefer),
					BurnPowerStrategy.new(1,1,3,burn_power_prefer),
					NormalExchangeStrategy.new(4,1),
					ChainExchangeStrategy.new([20,4],1),
				]
			else:
				strategies = [
					NormalExchangeStrategy.new(14,2),
					NormalExchangeStrategy.new(10,1),
					NormalExchangeStrategy.new(17,1),
					NormalExchangeStrategy.new(1,1),
					ChainExchangeStrategy.new([20,4],1),
					NormalExchangeStrategy.new(4,1),
					BurnPowerStrategy.new(14,2,6,burn_power_prefer),
					BurnPowerStrategy.new(10,1,4,burn_power_prefer),
					BurnPowerStrategy.new(1,1,3,burn_power_prefer),
				]
		Enums.ResourceType.CREDITS:
			if burn_power_prefer:
				strategies = [
					NormalExchangeStrategy.new(11,2),
					NormalExchangeStrategy.new(22,3),
					NormalExchangeStrategy.new(0,1),
					BurnPowerStrategy.new(11,2,2,burn_power_prefer),
					BurnPowerStrategy.new(22,3,3,burn_power_prefer),
					BurnPowerStrategy.new(0,1,1,burn_power_prefer),
					NormalExchangeStrategy.new(5,1),
					NormalExchangeStrategy.new(6,1),
					ChainExchangeStrategy.new([20,4,5],1),
					ChainExchangeStrategy.new([4,5],1),
				]
			else:
				strategies = [
					NormalExchangeStrategy.new(11,2),
					NormalExchangeStrategy.new(22,3),
					NormalExchangeStrategy.new(0,1),
					NormalExchangeStrategy.new(5,1),
					NormalExchangeStrategy.new(6,1),
					ChainExchangeStrategy.new([20,4,5],1),
					ChainExchangeStrategy.new([4,5],1),
					BurnPowerStrategy.new(11,2,2,burn_power_prefer),
					BurnPowerStrategy.new(22,3,3,burn_power_prefer),
					BurnPowerStrategy.new(0,1,1,burn_power_prefer),
				]
		Enums.ResourceType.POWER:
			if burn_power_prefer:
				strategies = [
					NormalPowerSrategy.new(8),
					NormalPowerSrategy.new(16),
					NormalPowerSrategy.new(21)
				]
			else :
				strategies = [
					NormalPowerSrategy.new(21),
					NormalPowerSrategy.new(8),
					NormalPowerSrategy.new(16),
				]
				
	return strategies
class ExchangeStratege:
	func try_fill_deficit(sim_player:PlayerState,def:int,out_record:Dictionary)->int:
		return def
class NormalExchangeStrategy:
	extends ExchangeStratege
	var exchange_id:int
	var amount_per_exchange:int
	
	func _init(id:int,amount:int) -> void:
		exchange_id = id
		amount_per_exchange = amount
	
	func try_fill_deficit(sim_player:PlayerState,def:int,out_record:Dictionary)->int:
		while def > 0 and sim_player.exchanges.has(exchange_id):
			if ResourceSystem.validate_exchange(sim_player,exchange_id,1):
				ResourceSystem.apply_exchange(sim_player,exchange_id,1)
				out_record[exchange_id] = out_record.get(exchange_id,0) + 1
				def -= amount_per_exchange
			else:
				break
		return max(0,def)

class NormalPowerSrategy:
	extends ExchangeStratege
	var exchange_id
	
	func _init(id:int) -> void:
		exchange_id = id
	func try_fill_deficit(sim_player:PlayerState,def:int,out_record:Dictionary)->int:
		var need_power = def + PaymentSystem.calculate_power_count(sim_player)
		while def > 0 and sim_player.exchanges.has(exchange_id):
			if ResourceSystem.validate_exchange(sim_player,exchange_id,1):
				ResourceSystem.apply_exchange(sim_player,exchange_id,1)
				out_record[exchange_id] = out_record.get(exchange_id,0) + 1
				def = need_power - PaymentSystem.calculate_power_count(sim_player)
			else:
				break
		return max(0,def)
class ChainExchangeStrategy:
	extends ExchangeStratege
	
	var exchange_chain:Array[int]
	var final_amount:int
	
	func _init(chain:Array[int],amount:int) -> void:
		exchange_chain = chain
		final_amount = amount
	
	func try_fill_deficit(sim_player:PlayerState,def:int,out_record:Dictionary)->int:
		while def >0:
			if ResourceSystem.validate_exchange(sim_player,exchange_chain[0],1):
				for exchange_id in exchange_chain:
					ResourceSystem.apply_exchange(sim_player,exchange_id,1)
					out_record[exchange_id] = out_record.get(exchange_id,0) + 1
				def -= final_amount
			else:
				break
		return max(0,def)
					
class BurnPowerStrategy:
	extends ExchangeStratege
	var resource_exchange_id:int
	var amount_per_exchange:int
	var power_cost:int
	var burn_power_prefer:bool = true
	static var EXCHANGE_STRATEGY:Dictionary[bool,Array] = {
		true:[
			NormalPowerSrategy.new(8),#普通爆豆
			NormalPowerSrategy.new(16),#伊塔爆豆
			NormalPowerSrategy.new(21),##o_p3
		],
		false:[
			NormalPowerSrategy.new(21),
			NormalPowerSrategy.new(16),
			NormalPowerSrategy.new(8)
		]
	}
	
	func _init(exchange_id:int,amount:int,cost:int,prefer:bool) -> void:
		resource_exchange_id = exchange_id
		amount_per_exchange = amount
		power_cost = cost
		burn_power_prefer = prefer
			
	func try_fill_deficit(sim_player:PlayerState,def:int,out_record:Dictionary)->int:
		while def >0 and sim_player.exchanges.has(resource_exchange_id):
			if ResourceSystem.validate_exchange(sim_player,resource_exchange_id,1):
				ResourceSystem.apply_exchange(sim_player,resource_exchange_id,1)
				out_record[resource_exchange_id] = out_record.get(resource_exchange_id,0) + 1
				def -= amount_per_exchange
				continue
			
			var strategies = EXCHANGE_STRATEGY[burn_power_prefer]
			var power_def:int
			
			var power_sim_player = sim_player.duplicate(true)
			var power_sim_record = out_record.duplicate(true)
			for strategy in strategies:
				power_def =  strategy.try_fill_deficit(power_sim_player,power_cost-PaymentSystem.calculate_power_count(power_sim_player),power_sim_record)
				if power_def == 0:
					break
			if power_def > 0:
				break
			else :
				for strategy in strategies:
					strategy.try_fill_deficit(sim_player,power_cost-PaymentSystem.calculate_power_count(sim_player),out_record)
			
		return max(0,def)

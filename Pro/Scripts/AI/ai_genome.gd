class_name AIGenome
extends RefCounted

#=============权重================

var vp_weight:float = 1 ##得分基准
##收入权重 以及 触发科技权重 权重乘以剩余回合数
var income_weight:Dictionary[Enums.IncomeType,float] = {
	Enums.IncomeType.GAIN_CREDITS:1,
	Enums.IncomeType.GAIN_ORE:3,
	Enums.IncomeType.GAIN_KNOWLEDGE:2,
	Enums.IncomeType.GAIN_QIC:4,
	Enums.IncomeType.CHARGE_POWER:0.5,
	Enums.IncomeType.GAIN_POWER1:1,
	Enums.IncomeType.GAIN_POWER3:2
}
var each_or_pass_high_tech_weight:float = 5
##存量与立即触发权重，根据回合不同乘以不同系数
#存量资源
var resource_weight:Dictionary[Enums.ResourceType,float]={
	Enums.ResourceType.CREDITS:1,
	Enums.ResourceType.ORE:3,
	Enums.ResourceType.KNOWLEDGE:2,
	Enums.ResourceType.QIC:4,
}
var power_weight:Dictionary[Enums.PowerArea,float] ={
	Enums.PowerArea.POWER1:0.5,
	Enums.PowerArea.POWER2:0.7,
	Enums.PowerArea.POWER3:1,
	Enums.PowerArea.POWER_GAIA:0.5,
}
var building_weight:Dictionary[Enums.BuildingType,float] = {
	Enums.BuildingType.MINER:1,
	Enums.BuildingType.LOSTMINER:1,
	Enums.BuildingType.TRADING_CENTER:2,
	Enums.BuildingType.RESEARCH_LAB:2,
	Enums.BuildingType.PLANETARY_INSTITUE:3,
	Enums.BuildingType.ACADEMIES_LEFT:3,
	Enums.BuildingType.GAIAFORMER:0.5
}
var spaceship_weight:Dictionary[Enums.SpaceshipType,float]={
	Enums.SpaceshipType.GAIA_FEDERATION:10,
	Enums.SpaceshipType.ERIDANI_EMPIRE:10,
	Enums.SpaceshipType.VOKRON_DIRECTORATE:10,
	Enums.SpaceshipType.NAUTILAKS:10.
}
#大局观（版图控制等等）
var avaliable_federation_token_weight:float = 3
var power_not_in_federation_weight:float = 1
var navi_weight:float = 10
var terra_weight:float = 10
var gaia_count_weight:float = 10
var expand_action_weight:float = 10
##虚拟分数，未来的得分权重
#终局竞争
#下回合资源预测以及下回合行动得分
##随机特征
static func create_random()->AIGenome:
	var genome = AIGenome.new()
	##随机权重
	for type in genome.income_weight:
		genome.income_weight[type] *= randf_range(1,1000)/100
	genome.each_or_pass_high_tech_weight *= randf_range(1,1000)/100
	for type in genome.resource_weight:
		genome.resource_weight[type] *= randf_range(1,1000)/100
	for type in genome.power_weight:
		genome.power_weight[type] *= randf_range(1,1000)/100
	for type in genome.building_weight:
		genome.building_weight[type] *= randf_range(1,1000)/100
	for type in genome.spaceship_weight:
		genome.spaceship_weight[type] *= randf_range(1,1000)/100
	genome.avaliable_federation_token_weight *= randf_range(1,1000)/100
	genome.power_not_in_federation_weight *= randf_range(1,1000)/100
	genome.navi_weight *= randf_range(1,1000)/100
	genome.terra_weight *= randf_range(1,1000)/100
	genome.gaia_count_weight *= randf_range(1,1000)/100
	genome.expand_action_weight *= randf_range(1,1000)/100
	return genome

##随机从两个父母哪里继承特征
static func crossover(parent_a:AIGenome,parent_b:AIGenome)->AIGenome:
	var child = AIGenome.new()
	for type in child.income_weight:
		child.income_weight[type] = parent_a.income_weight[type] if randf()>0.5 else parent_b.income_weight[type]
	child.each_or_pass_high_tech_weight  = parent_a.each_or_pass_high_tech_weight if randf()>0.5 else parent_b.each_or_pass_high_tech_weight
	for type in child.resource_weight:
		child.resource_weight[type] = parent_a.resource_weight[type] if randf()>0.5 else parent_b.resource_weight[type]
	for type in child.power_weight:
		child.power_weight[type] = parent_a.power_weight[type] if randf()>0.5 else parent_b.power_weight[type]
	for type in child.building_weight:
		child.building_weight[type] = parent_a.building_weight[type] if randf()>0.5 else parent_b.building_weight[type]
	for type in child.spaceship_weight:
		child.spaceship_weight[type] = parent_a.spaceship_weight[type] if randf()>0.5 else parent_b.spaceship_weight[type]
	child.avaliable_federation_token_weight = parent_a.avaliable_federation_token_weight if randf()>0.5 else parent_b.avaliable_federation_token_weight
	child.power_not_in_federation_weight = parent_a.power_not_in_federation_weight if randf()>0.5 else parent_b.power_not_in_federation_weight
	child.navi_weight = parent_a.navi_weight if randf()>0.5 else parent_b.navi_weight
	child.terra_weight = parent_a.terra_weight if randf()>0.5 else parent_b.terra_weight
	child.gaia_count_weight = parent_a.gaia_count_weight if randf()>0.5 else parent_b.gaia_count_weight
	child.expand_action_weight = parent_a.expand_action_weight if randf()>0.5 else parent_b.expand_action_weight
	return child

##变异
func mutate(mutate_rate:float = 0.15,mutation_strength:float = 0.15):
	for type in income_weight:
		if randf() < mutate_rate:
			income_weight[type] *= randf_range(1-mutation_strength,1+mutation_strength)
	if randf() < mutate_rate:
		each_or_pass_high_tech_weight *= randf_range(1-mutation_strength,1+mutation_strength)
	for type in resource_weight:
		if randf() < mutate_rate:
			resource_weight[type] *= randf_range(1-mutation_strength,1+mutation_strength)
	for type in power_weight:
		if randf() < mutate_rate:
			power_weight[type] *= randf_range(1-mutation_strength,1+mutation_strength)
	for type in building_weight:
		if randf() < mutate_rate:
			building_weight[type] *= randf_range(1-mutation_strength,1+mutation_strength)
	for type in spaceship_weight:
		if randf() < mutate_rate:
			spaceship_weight[type] *= randf_range(1-mutation_strength,1+mutation_strength)
	if randf() < mutate_rate:
		avaliable_federation_token_weight *= randf_range(1-mutation_strength,1+mutation_strength)
	if randf() < mutate_rate:
		power_not_in_federation_weight *= randf_range(1-mutation_strength,1+mutation_strength)
	if randf() < mutate_rate:
		navi_weight *= randf_range(1-mutation_strength,1+mutation_strength)
	if randf() < mutate_rate:
		terra_weight *= randf_range(1-mutation_strength,1+mutation_strength)
	if randf() < mutate_rate:
		gaia_count_weight *= randf_range(1-mutation_strength,1+mutation_strength)
	if randf() < mutate_rate:
		expand_action_weight *= randf_range(1-mutation_strength,1+mutation_strength)

func to_dict()->Dictionary:
	return {
		"income_weight":income_weight,
		"resource_weight":resource_weight,
		"power_weight":power_weight,
		"building_weight":building_weight,
		"spaceship_weight":spaceship_weight,
		"each_or_pass_high_tech_weight":each_or_pass_high_tech_weight,
		"avaliable_federation_token_weight":avaliable_federation_token_weight,
		"power_not_in_federation_weight":power_not_in_federation_weight,
		"navi_weight":navi_weight,
		"terra_weight":terra_weight,
		"gaia_count_weight":gaia_count_weight,
		"expand_action_weight":expand_action_weight
	}

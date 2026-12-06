class_name ExchangeConfig
extends Resource

#=====配置属性======
@export var id:int
@export var name:String
@export var cost:Dictionary[Enums.ResourceType,int]
@export var special_cost:Dictionary[Enums.SpecialCostType,int]
@export var gain:Dictionary[Enums.IncomeType,int]
@export var icon:Texture2D

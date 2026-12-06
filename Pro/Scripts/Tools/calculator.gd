##辅助计算的工具
class_name Calculator

static func sumi_array(array:Array[int])->int:
	var sum:int = 0
	for n in array:
		sum+=n
	return sum

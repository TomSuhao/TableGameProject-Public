##作用：计算六边形坐标工具类
##注意：偏移坐标统一为map里的情况
class_name HexCalculator
#============枚举===============
const CUBE_DIRECTION = [
	Vector3i(+1, 0, -1), Vector3i(+1, -1, 0), Vector3i(0, -1, +1), 
	Vector3i(-1, 0, +1), Vector3i(-1, +1, 0), Vector3i(0, +1, -1), 
]
#============核心函数==================
#--------------坐标转换---------------
##将偏移坐标转换成轴坐标
static func to_axial(vector:Vector2i)->Vector2i:
	var col = vector[0]
	var row = vector[1]
	var parity = row & 1
	var q = col - (row+parity)/2
	var r = row
	return Vector2i(q,r)
##将轴坐标转换成偏移坐标
static func to_offset(vector:Vector2i)->Vector2i:
	var q = vector[0]
	var r = vector[1]
	var parity = r & 1
	var col = q + (r+parity)/2
	var row = r
	return Vector2i(col,row)
##将轴坐标转换成立方体坐标
static func to_cube(vector : Vector2i)->Vector3i:
	return Vector3i(vector[0],vector[1],-vector[0]-vector[1])
##将立方体坐标转换成轴坐标
static func cube_to_axial(vector : Vector3i)->Vector2i:
	return Vector2i(vector[0],vector[1])
#----------------计算距离-------------------------
##轴坐标中计算两点的距离
static func cal_distance_axial(a1:Vector2i,a2:Vector2i)->int:
	var c1 = to_cube(a1)
	var c2 = to_cube(a2)
	var result = 0
	for n in 3:
		result += abs(c1[n]-c2[n])
	return result/2

##偏移坐标计算两点距离
static func cal_distance_offset(p1:Vector2i,p2:Vector2i)->int:
	var a1 = to_axial(p1)
	var a2 = to_axial(p2)
	return cal_distance_axial(a1,a2)

static func cal_distance_map(p1:Vector2i,p2:Vector2i)->int:
	var a1 = to_axial(p1)
	var a2 = to_axial(p2)
	return cal_distance_axial(a1,a2)
#---------------旋转--------------------------	
##偏移坐标中一点围绕着中心顺时针旋转60度
static func rotate_60_offset_clockwise(pos:Vector2i, center :Vector2i)->Vector2i:
	var c1 = to_cube(to_axial(pos))
	var cc = to_cube(to_axial(center))
	var abstrat = c1 - cc
	var c_rotate = rotate_60_clockwise(abstrat)
	var cn = c_rotate+cc
	return to_offset(Vector2i(cn[0],cn[1]))
	
##轴坐标坐标中一点围绕着中心顺时针旋转60度
static func rotate_60_axial_clockwise(pos:Vector2i, center :Vector2i,num : int)->Vector2i:
	var c1 = to_cube(pos)
	var cc = to_cube(center)
	var abstrat = c1 - cc
	var c_rotate =abstrat
	if num > 0:
		for i in num:
			c_rotate = rotate_60_clockwise(c_rotate)
	var cn = c_rotate+cc
	return Vector2i(cn[0],cn[1])
##立方体坐标中一点围绕着中心顺时针旋转60度
static func rotate_60_clockwise(c:Vector3i)->Vector3i:
	var q = c[0]
	var r = c[1]
	var s = c[2]
	return Vector3i(-r,-s,-q)

#------------邻居----------------------------
##立方体坐标中返回一个在这个方向上的邻居
static func cube_neighbor(pos:Vector3i,direction : int)->Vector3i:
	return pos+CUBE_DIRECTION[direction]

##偏移坐标中返回一个围绕中心的圆环坐标数组
##如果半径长度为0，则返回中心坐标自己
static func cube_ring_offset(center:Vector2i,radius:int)->Array[Vector2i]:
	if radius == 0:
		return [center]
	var array: Array[Vector2i]
	var pos_array_cube: Array[Vector3i]
	var pos_cube = to_cube(to_axial(center))+CUBE_DIRECTION[4]*radius
	for i in 6:
		for j in radius:
			pos_array_cube.append(pos_cube)
			pos_cube =  cube_neighbor(pos_cube,i)
	for n in pos_array_cube.size():
		array.append(to_offset(cube_to_axial(pos_array_cube[n])))
	return array

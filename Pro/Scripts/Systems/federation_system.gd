class_name FederationSystem
#=========常数===========
const FEDERATION_POWER = 7
const  MAX_WIDTH = 25
const  MAX_TILES = 224
const MAX_COST = 50
#=========静态属性============
static var adjacency_list:Array[PackedInt32Array] 
static var coords_to_id:Dictionary[Vector2i,int]
static var id_to_coords:Array[Vector2i]

#=========核心函数===========
#---------validator---------
static func validate_score_federation(player:PlayerState,type:Enums.FederationType)->bool:
	if not player.has_federation(type):
		return false
	return true
static func validate_gain_federation(player:PlayerState,research:ResearchState,type:Enums.FederationType,ctx:BaseCommand.SourceContext)->bool:
	var federation_area = ConfigLoader.get_federation_config(type).federation_area
	if ctx.source_type == Enums.PendingSourceType.FEDERATION:
		if not research.federations.has(type):
			return false
		#是否还有联邦片
		if research.federations[type] == 0:
			return false
		if federation_area == Enums.FederationArea.SPACESHIP:
			if not player.spaceship.has(research.get_spaceship_type_of_federation(type)):
				return false
	return true
static func validate_federation(player:PlayerState,map:BoardState,federations:Array[Vector2i])->bool:
	if federations.size()<2:
		return false
	#种族能力改变能量
	var federation_power = FEDERATION_POWER
	var federation_connect = false
	var federation_cost_override = false
	var federation_cost:Enums.ResourceType
	var special_satellite_power:int = 0
	for ability in player.abilities:
		federation_power = ConfigLoader.get_ability_config(ability).modify_federation_power(federation_power)
		special_satellite_power = ConfigLoader.get_ability_config(ability).modify_satellite_value(special_satellite_power)
		if ConfigLoader.get_ability_config(ability).override_federation_connected():
			federation_connect = true
		if ConfigLoader.get_ability_config(ability).override_federation_cost_type():
			federation_cost_override = true
			federation_cost = ConfigLoader.get_ability_config(ability).cost
	if federation_connect:
		federation_power = (map.get_federation(player.player_id).size()+1)*FEDERATION_POWER
	
	##将周围的建筑都加入进来
	if federations.size() < get_federation_cluster(player,map,federations).size():
		return false
	
	var satellites = _get_federation_satellites(player,map,federations)
	var buildings = _get_federation_buildings(map,federations)
	var all_buildings = map.get_building_on_map(player.player_id)
	var all_special_satellites = map.get_special_satellite_on_map(player.player_id)
	var special_satellites = _get_special_satellites(player,map,federations)
	if special_satellite_power >0:
		buildings.append_array(special_satellites)
	if federation_connect:
		buildings.append_array(_get_exist_satellites(player,map,federations))
	#判断卫星消耗
	if federation_cost_override:
		if player.get_resource_count(federation_cost)<satellites.size():
			return false
	else:
		if player.get_power_count()< satellites.size():
			return false
	#计算总卫星数量 注意没考虑特殊卫星数量
	if MapSystem.calculate_statellite_count(player,map)+satellites.size()>25:
		return false
	#判断建筑能量
	var power:int = 0
	for coords in buildings:
		if map.get_tile_at_map(coords).has_building():
			var building = map.get_tile_at_map(coords).get_building()[player.player_id]
			power += calculate_building_power(player,building,map.get_tile_at_map(coords))
		elif map.get_tile_at_map(coords)._statellites[player.player_id] == Tile.SatelliteType.SPECIAL:
			power += special_satellite_power
	if power < federation_power:
		return false
	
	#判断数组否合法
	for coords in federations:
		if _is_obstacle(player,map,coords,federations,all_buildings,all_special_satellites,federation_connect):
			return false
	
	#判断是否连通
	if _get_buildings_in_cluster(federations,federations[0]).size() != federations.size():
		return false
	#是否有更短路径
	if federation_connect:
		#计算蜂人新联邦是否包含旧联邦
		if not map.get_federation(player.player_id).is_empty():
			if not _is_include_old_federation(federations,map.get_federation(player.player_id).back()):
				return false
	#计算是否更短路径
	#if federations.size() != calculate_deep_BFS_federation_path(player,map,buildings).size():
	if satellites.size() != _get_federation_satellites(player,map,calculate_deep_BFS_federation_path(player,map,buildings)).size():
		return false
	
	#是否有更小建筑组合
	if power > federation_power and satellites.size()>0:
		for building in buildings:
			if federation_connect and not map.get_federation(player.player_id).is_empty() and map.get_federation(player.player_id).back().has(building):
				continue
			var small_buildings = buildings.duplicate()
			var small_power:int = 0
			var building_cluster = get_building_cluster(player,map,building)
			for b in building_cluster:
				small_buildings.erase(b)
			for coords in small_buildings:
				if map.get_tile_at_map(coords).has_building():
					small_power += calculate_building_power(player,map.get_tile_at_map(coords).get_building()[player.player_id],map.get_tile_at_map(coords))
				elif map.get_tile_at_map(coords)._statellites[player.player_id] == Tile.SatelliteType.SPECIAL:
					small_power += special_satellite_power
			var small_statellites = _get_federation_satellites(player,map,calculate_deep_BFS_federation_path(player,map,small_buildings)) 
			if small_power >= federation_power and small_statellites.size()<satellites.size():
				return false
	return true
#---------calculator---------
##计算所选区域的总能量
static func calculate_federations_total_power(federations:Array[Vector2i],player:PlayerState,game:GameState)->int:
	var map = game._board_state
	var special_satellite_power:int = 0
	for ability in player.abilities:
		special_satellite_power = ConfigLoader.get_ability_config(ability).modify_satellite_value(special_satellite_power)
	
	var buildings = _get_federation_buildings(map,federations)
	var special_satellites = _get_special_satellites(player,map,federations)
	if special_satellite_power >0:
		buildings.append_array(special_satellites)
	var power:int = 0
	for coords in buildings:
		if map.get_tile_at_map(coords).has_building():
			var building = map.get_tile_at_map(coords).get_building()[player.player_id]
			power += calculate_building_power(player,building,map.get_tile_at_map(coords))
		elif map.get_tile_at_map(coords)._statellites[player.player_id] == Tile.SatelliteType.SPECIAL:
			power += special_satellite_power
	return power
##计算玩家联邦所需能量
static func calculate_federation_power(player:PlayerState,game:GameState)->int:
	var map = game._board_state
	#种族能力改变能量
	var federation_power = FEDERATION_POWER
	var federation_connect = false
	for ability in player.abilities:
		federation_power = ConfigLoader.get_ability_config(ability).modify_federation_power(federation_power)
		if ConfigLoader.get_ability_config(ability).override_federation_connected():
			federation_connect = true
	if federation_connect:
		federation_power = (map.get_federation(player.player_id).size()+1)*FEDERATION_POWER
	return federation_power
##计算在一个地图上的建筑能量
static func  calculate_building_power(player:PlayerState,type:Enums.BuildingType,tile:Tile)->int:
	var power = ConfigLoader.get_building_config(type).power
	var ring_power:int = 0
	for ability in player.abilities:
		power = ConfigLoader.get_ability_config(ability).modify_building_power(power,player,tile)
		ring_power = ConfigLoader.get_ability_config(ability).modify_ring_value(ring_power)
	if type == Enums.BuildingType.PLANETARY_INSTITUE or type == Enums.BuildingType.ACADEMIES_LEFT or type == Enums.BuildingType.ACADEMIES_RIGHT:
		for tech_tile in player.tech_tiles:
			if player.tech_tiles[tech_tile]:
				power += ConfigLoader.get_tech_tile_config(tech_tile).get_big_building_power_add()
	if tile._special_token.has(player.player_id) and tile._special_token[player.player_id] == Tile.SpecialTokenType.POWER_RING:
		power += ring_power
	return power
#===========================A星算法===========================
##计算cluster到target的距离,用缓存存下连接过的通道
static func calculate_path_to_target(cluster:Dictionary[Vector2i,bool],target:Vector2i,cache:Dictionary[String,AStartPath],player:PlayerState,map:BoardState,
	unvisited:Array[Vector2i],buildings:Array[Vector2i],obstacle:Array[Vector2i])->AStartPath:
	var sorted_cluster = cluster.keys().duplicate()
	sorted_cluster.sort()
	var state_key = str(sorted_cluster)+ "_to_" + str(target)
	#如果缓存里有，则直接拿去结果
	if cache.has(state_key):
		return cache[state_key]
	#A*寻路，返回的是起点到点之间的桥梁
	var path = _a_star_search_to_cluster(player,map,target,cluster,unvisited,buildings,obstacle)
	cache[state_key] = path
	return path
##使用A*算法计算两点之间最小距离，通过计算未连接建筑到已连接集群的最小距离，算出整个最小连接集群
static func calculate_deep_federation_path(player:PlayerState,map:BoardState,buildings:Array[Vector2i])->Array[Vector2i]:
	var federation_connect = false
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_federation_connected():
			federation_connect = true
	var best_cost:int = 9999
	var best_path:Array[Vector2i]
	var cache:Dictionary[String,AStartPath]
	##如果是蜂人连续联邦
	if federation_connect and not map.get_federation(player.player_id).is_empty():
		return calculate_deep_connected_federation_path(player,map,buildings,map.get_federation(player.player_id).back())
	##普通联邦
	for index in buildings.size():
		var path = calculate_federation_path(player,map,buildings,index,cache)
		if path.size()>0 and path.size()<best_cost:
			best_cost = path.size()
			best_path = path
	return best_path
##计算连接联邦的最小连接距离
static func calculate_deep_connected_federation_path(player:PlayerState,map:BoardState,buildings:Array[Vector2i],federations:Array[Vector2i])->Array[Vector2i]:
	var best_cost:int = 9999
	var best_path:Array[Vector2i] = federations
	var unvisited:Array[Vector2i] = buildings.duplicate()
	var cache:Dictionary[String,AStartPath]
	for fede in federations:
		unvisited.erase(fede)
	
	for index in unvisited.size():
		var path = calculate_connected_federation_path(player,map,buildings,federations,index,cache)
		if path.size()>0 and path.size()<best_cost:
			best_cost = path.size()
			best_path = path
	return best_path
##计算新联邦建筑到旧联邦的距离
static func calculate_connected_federation_path(player:PlayerState,map:BoardState,buildings:Array[Vector2i],federations:Array[Vector2i],start_index:int,cache:Dictionary[String,AStartPath])->Array[Vector2i]:
	var federation_array:Array[Vector2i]
	var cluster:Dictionary[Vector2i,bool]
	var unvisited:Array[Vector2i] = buildings.duplicate()
	for fede in federations:
		cluster[fede] = true
		unvisited.erase(fede)
	if start_index<0 or start_index >= unvisited.size():
		return federation_array
	##把startindex移到队首
	var start_node = unvisited.pop_at(start_index)
	unvisited.push_front(start_node)
	
	var select_buildings = unvisited.duplicate()
	select_buildings.append_array(federations)
	var obstacle:Array[Vector2i]
	var all_buildings = map.get_building_on_map(player.player_id)
	var all_special_satellites = map.get_special_satellite_on_map(player.player_id)
	for pos in map._tiles:
		if _is_obstacle(player,map,pos,select_buildings,all_buildings,all_special_satellites, true):
			obstacle.append(pos)
		
	#需要全排列方式去计算每一个连接方式
	while not unvisited.is_empty():
		var best_path:Array[Vector2i]
		var min_cost:float = 99999.0
		var best_index = -1##最好路径标记
		#遍历每一个未连接的建筑，用A*算法计算连入Cluster的代价,先连接最近的建筑
		for i in unvisited.size():
			var candidate = unvisited[i]
			
			var result = calculate_path_to_target(cluster,candidate,cache,player,map,unvisited,buildings,obstacle)
			
			#var result = _a_star_search_to_cluster(player,map,candidate,cluster,unvisited,buildings,obstacle)
			
			if result.path.is_empty() and result.cost == -1:
				continue
			
			if result.cost < min_cost:
				min_cost = result.cost
				best_path = result.path
				best_index = i
			
		if best_index == -1:
			return []
		#合并路径
		for coord in best_path:
			cluster[coord] = true
		var connected_node = unvisited[best_index]
		cluster[connected_node] = true
		unvisited.remove_at(best_index)
	
	for coord in  cluster:
		federation_array.append(coord)
	return federation_array
##计算普通联邦的最小连接距离
static func calculate_federation_path(player:PlayerState,map:BoardState,buildings:Array[Vector2i],start_index:int,cache:Dictionary[String,AStartPath])->Array[Vector2i]:
	var federation_array:Array[Vector2i]
	if buildings.size()<2:
		return federation_array
	
	var cluster:Dictionary[Vector2i,bool]
	var unvisited:Array[Vector2i] = buildings.duplicate()
	if start_index<0 or start_index >= unvisited.size():
		return federation_array
	var start_node = unvisited.pop_at(start_index)
	cluster[start_node] = true
	var all_buildings = map.get_building_on_map(player.player_id)
	var all_special_satellites = map.get_special_satellite_on_map(player.player_id)
	var obstacle:Array[Vector2i]
	for pos in map._tiles:
		if _is_obstacle(player,map,pos,buildings,all_buildings,all_special_satellites):
			obstacle.append(pos)
	#需要全排列方式去计算每一个连接方式
	while not unvisited.is_empty():
		var best_path:Array[Vector2i]
		var min_cost:float = 99999.0
		var best_index = -1##最好路径标记
		#遍历每一个未连接的建筑，用A*算法计算连入Cluster的代价,先连接最近的建筑
		for i in unvisited.size():
			var candidate = unvisited[i]
			
			var result = calculate_path_to_target(cluster,candidate,cache,player,map,unvisited,buildings,obstacle)
			#A*寻路，返回的是起点到点之间的桥梁
			#var result = _a_star_search_to_cluster(player,map,candidate,cluster,unvisited,buildings,obstacle)
			
			if result.path.is_empty() and result.cost == -1:
				continue
			
			if result.cost < min_cost:
				min_cost = result.cost
				best_path = result.path
				best_index = i
			
		if best_index == -1:
			return []
		#合并路径
		for coord in best_path:
			cluster[coord] = true
		var connected_node = unvisited[best_index]
		cluster[connected_node] = true
		unvisited.remove_at(best_index)
	
	for coord in  cluster:
		federation_array.append(coord)
	return federation_array
##返回start_node到cluster中任意一点的最小代价路径，返回的是起点到点之间的桥梁
static func _a_star_search_to_cluster(player:PlayerState,map:BoardState,start_node:Vector2i,cluster:Dictionary[Vector2i,bool],
	unvisited:Array[Vector2i],buildings:Array[Vector2i],obstacle:Array[Vector2i])->AStartPath:
	
	#待评估节点集合
	#var opent_set:Array[Vector2i] = [start_node]
	var opent_set:Dictionary[Vector2i,bool]
	opent_set[start_node] = true
	#记录路径回溯，key = 当前点，value=上一点
	var came_from:Dictionary[Vector2i,Vector2i]
	#从起点到当前的实际代价 
	var g_score:Dictionary[Vector2i,float]
	g_score[start_node] = 0
	#预估总代价（G+H）
	var f_score:Dictionary[Vector2i,float]
	f_score[start_node] = _heuristic_cost_estimate(start_node,cluster)
	
	var start_cluster = _get_buildings_in_cluster(buildings,start_node)
	
	while not opent_set.is_empty():
		##从openset中取出F值最小的节点
		
		var current = _get_lowest_f_score_node(opent_set,f_score)
		##如果到达cluster，表示已经联通
		if cluster.has(current):
			var path_context = AStartPath.new()
			path_context.path = _reconstruct_path(came_from,current)
			#不需要最后连接上的步数
			path_context.cost = g_score[current]
			return path_context
		
		opent_set.erase(current)
		
		for neighbor in HexCalculator.cube_ring_offset(current,1):
			#如果是障碍物，则不可以通行
			if not map.get_tile_at_map(neighbor) or obstacle.has(neighbor):
				continue
			
			#计算移动代价
			var move_cost = 1.0
			#如果经过连接上未连接的建筑，返回0
			#尽量选择离其他最近未连接建筑的方向前进
			var min_distance_to_future = 0.99
			
			var is_all_in_start_cluster:bool = true
			for target in unvisited:
				if HexCalculator.cal_distance_offset(target,neighbor) == 0:
					move_cost = 0
					min_distance_to_future = 0.0
					break
				#判断未连接的建筑不应该在起始连成片的建筑里
				if not start_cluster.has(target):
					is_all_in_start_cluster = false
					min_distance_to_future = min(min_distance_to_future,HexCalculator.cal_distance_offset(target,neighbor)*0.01)
			#如果未连接的建筑都在开始节点的连接里，则不计算建筑距离
			if is_all_in_start_cluster:
				min_distance_to_future = 0.0
			move_cost = min_distance_to_future + move_cost
			#若进入cluster，则不计算移动代价
			if cluster.has(neighbor):
				move_cost = 0
			
			var tentative_g_score = g_score.get(current,9999)+move_cost
			if tentative_g_score < g_score.get(neighbor,9999):
				came_from[neighbor] = current
				g_score[neighbor] = tentative_g_score
				f_score[neighbor] = tentative_g_score + _heuristic_cost_estimate(neighbor,cluster)
				
				if not opent_set.has(neighbor):
					#opent_set.append(neighbor)
					opent_set[neighbor] = true
			
	return AStartPath.new()

#=============================BFS算法=============================
##计算联邦最小连接组合
static func calculate_deep_BFS_federation_path(player:PlayerState,map:BoardState,buildings:Array[Vector2i])->Array[Vector2i]:
	##计算准备
	#if adjacency_list.is_empty():
	_calculate_adjacency_list(map)
	##地图状态
	var map_state:PackedInt32Array
	map_state.resize(MAX_TILES)
	map_state.fill(0)
	
	##计算cluster
	var cluster_cache:PackedInt32Array
	var clusters:Array[PackedInt32Array] 
	for coords in buildings:
		map_state[coords_to_id[coords]] = 1
		if cluster_cache.has(coords_to_id[coords]):
			continue
		var cluster = FederationSystem.get_building_cluster(player,map,coords)
		var cluster_id:PackedInt32Array
		for pos in cluster:
			cluster_cache.append(coords_to_id[pos])
			cluster_id.append(coords_to_id[pos])
		clusters.append(cluster_id)
	
	##种族能力
	var federation_connect = false
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_federation_connected():
			federation_connect = true
			break
	##计算障碍
	var all_buildings = map.get_building_on_map(player.player_id)
	
	for coords in all_buildings:
		if all_buildings[coords] == Enums.BuildingType.GAIAFORMER:
			continue
		map_state[coords_to_id[coords]] = 1
	
	var all_special_satellites = map.get_special_satellite_on_map(player.player_id)
	for pos in map._tiles:
		if _is_obstacle(player,map,pos,buildings,all_buildings,all_special_satellites,federation_connect):
			map_state[coords_to_id[pos]] = 2
	
	##计算最短路径
	var result =  calculate_BFS_federation_path(clusters,map_state)
	
	##还原成Vector
	var path:Array[Vector2i]
	for id in result:
		path.append(id_to_coords[id])
	return path
static func calculate_BFS_federation_path(clusters:Array[PackedInt32Array],map_state:PackedInt32Array)->PackedInt32Array:
	var size = clusters.size()
	#防御编码
	if clusters.size() ==1:
		return clusters[0]
	if clusters.size() ==0:
		return []
	if clusters.size()>8:
		return []
	var best_cost:int = 999
	var best_path:PackedInt32Array
	#for start_index in size:
		#var current_total_cost = 0
		#var temp_map_state = map_state.duplicate()
		#var mega_clusters = clusters[start_index].duplicate()
		#var remaining_clusters:Array[PackedInt32Array]
		#for i in size:
			#if i != start_index:
				#remaining_clusters.append(clusters[i])
		#
		#while remaining_clusters.size()>0:
			#var result = BFS_search_to_cluster(mega_clusters,remaining_clusters,map_state)
			#
			#if result.is_empty():
				#current_total_cost = 9999
				#break
			#
			#current_total_cost += result["cost"]
			#
			#for path_id in result["path"]:
				#temp_map_state[path_id] = 1
				#mega_clusters.append(path_id)
			#
			#var hit_cluster_id = result["hit_cluster"]
			#for i in remaining_clusters.size():
				#var remain = remaining_clusters[i]
				#if remain.has(hit_cluster_id):
					#mega_clusters.append_array(remain)##是拷贝加入的吧
					#remaining_clusters.remove_at(i)
					#break
			#
		#if current_total_cost <best_cost:
			#best_cost = current_total_cost
			#best_path = mega_clusters
	
	var K = clusters.size()
	var N = map_state.size()
	var num_mask = 1 << K
	var dp:Array[PackedInt32Array]
	var came_from:Array[PackedInt32Array]
	
	for i in num_mask:
		var arr : PackedInt32Array
		var trak_arr : PackedInt32Array
		arr.resize(N)
		trak_arr.resize(N)
		arr.fill(999)
		trak_arr.fill(-9999)
		dp.append(arr)
		came_from.append(trak_arr)
	
	##初始化单建筑群
	for i in K:
		var mask = 1 <<i
		BFS_all_map(clusters[i],map_state,dp[mask],came_from[mask])
	
	##DP状态合并与层级松弛
	for mask in range(1,num_mask):
		if _is_power_of_two(mask):
			continue
		var submask = (mask-1) & mask
		while submask > 0:
			var comp_mask = mask ^ submask
			if submask<comp_mask:
				for u in range(N):
					var u_cost = 1 if map_state[u]==0 else 0
					var combine_cost = dp[submask][u] + dp[comp_mask][u] - u_cost
					if combine_cost < dp[mask][u]:
						dp[mask][u] = combine_cost
						came_from[mask][u] = -submask
			submask = (submask - 1) & mask
		
		
		_relax_dp_and_track(dp[mask],came_from[mask],map_state)
	
	##提取答案与回溯
	var full_mask = num_mask-1
	var best_u = -1
	for u in N:
		if dp[full_mask][u]<best_cost:
			best_cost = dp[full_mask][u]
			best_u = u
	
	if best_cost>MAX_COST:
		return []
	var path:Dictionary[int,bool]
	_back_track_path(full_mask,best_u,came_from,path)
	
	for cluster in clusters:
		for id in cluster:
			path[id] = true
	return PackedInt32Array(path.keys()) 
static func _back_track_path(mask:int,u:int,came_from:Array[PackedInt32Array],path:Dictionary[int,bool]):
	var track = came_from[mask][u]
	path[u] = true
	if track == -9999:
		return
	elif track<0:
		var submask = -track
		var comp_mask = mask ^ submask
		_back_track_path(submask,u,came_from,path)
		_back_track_path(comp_mask,u,came_from,path)
	else:
		_back_track_path(mask,track,came_from,path)
##蔓延连接建筑群
static func _relax_dp_and_track(dp:PackedInt32Array,came_from:PackedInt32Array,map_state:PackedInt32Array):
	var buckets:Array[PackedInt32Array]
	for i in MAX_COST+1:
		buckets.append(PackedInt32Array())
	
	for u in map_state.size():
		var cost = dp[u]
		if cost <= MAX_COST:
			buckets[cost].append(u)
	
	for current_cost in MAX_COST+1:
		var bucket = buckets[current_cost]
		var head = 0
		while head <bucket.size():
			var u = bucket[head]
			head += 1
			
			if dp[u]<current_cost:
				continue
			
			var neibors = adjacency_list[u]
			for neibor_id in neibors:
				if map_state[neibor_id] == 2:
					continue
				var extra_cost = 1 if map_state[neibor_id]==0 else 0
				var next_cost = current_cost+extra_cost
				
				if next_cost<= MAX_COST and next_cost< dp[neibor_id]:
					dp[neibor_id] = next_cost
					came_from[neibor_id] = u
					buckets[next_cost].append(neibor_id)
			
static func _is_power_of_two(n:int)->bool:
	return n>0 and (n&(n-1)) == 0
static func BFS_all_map(start_cluster:PackedInt32Array,map_state:PackedInt32Array,dp:PackedInt32Array,came_from:PackedInt32Array):
	##map_state 0表示太空，1表示需要连接的建筑，2表示不可通行
	#记录访问的格子
	#var visited_cost:PackedInt32Array
	#visited_cost.resize(MAX_TILES)
	#visited_cost.fill(-1)
	##记录从哪个格子走过来的
	#came_from.resize(MAX_TILES)
	#came_from.fill(-1)
	
	var queue_0: PackedInt32Array
	var queue_1: PackedInt32Array
	queue_0.resize(MAX_TILES)
	queue_1.resize(MAX_TILES)
	
	var q0_head = 0
	var q1_head = 0
	var q0_tail = 0
	var q1_tail = 0
	##插入所有的起始格子
	for start_id in start_cluster:
		queue_0[q0_tail] = start_id
		q0_tail += 1
		dp[start_id] = 0
		came_from[start_id] = -9999 #表示源头
	
	var current_cost = 0
	
	while true:
		
		if q0_head >= q0_tail:
			if q1_head >= q1_tail:
				
				break
			
			var temp_queue = queue_0
			queue_0 = queue_1
			queue_1 = temp_queue
			
			q0_head = q1_head
			q0_tail = q1_tail
			q1_head = 0
			q1_tail = 0
			
			current_cost += 1
		
		var current_id = queue_0[q0_head]
		q0_head += 1
		if dp[current_id]<current_cost:
			continue
		var neibors = adjacency_list[current_id]
		for i in neibors.size():
			var neibor_id = neibors[i]
			if map_state[neibor_id] == 2:
				continue
			###找到目标
			#for target_cluster in target_clusters:
					#if target_cluster.has(neibor_id):
						#
						#came_from[neibor_id] = current_id
						#
						#var path_ids:PackedInt32Array
						#var backtrack_id = current_id
						#while backtrack_id != -1 and not start_cluster.has(backtrack_id):
							#path_ids.append(backtrack_id)
							#backtrack_id = came_from[backtrack_id]
						#
						#return {
							#"cost":current_cost,
							#"path": path_ids,
							#"hit_cluster": neibor_id,
						#}
			
			var extra_cost = 1 if map_state[neibor_id]==0 else 0
			var next_cost = current_cost+extra_cost
			
			if next_cost<dp[neibor_id]:
				dp[neibor_id] = next_cost
				came_from[neibor_id] = current_id
				if extra_cost == 0:
					queue_0[q0_tail] = neibor_id
					q0_tail += 1
				else:
					queue_1[q1_tail] = neibor_id
					q1_tail += 1
				
static func _calculate_adjacency_list(map:BoardState):
	id_to_coords.resize(MAX_TILES)
	var num:int = 0
	for coords in map.get_tiles():
		coords_to_id[coords] = num
		id_to_coords[num] = coords
		num += 1
	adjacency_list.resize(MAX_TILES)
	for coords in map.get_tiles():
		var neibor:PackedInt32Array
		for pos in HexCalculator.cube_ring_offset(coords,1):
			if map.get_tiles().has(pos):
				neibor.append(coords_to_id[pos])
		adjacency_list[coords_to_id[coords]] = neibor

##是否可以被联邦选中
static func can_federation_select(player:PlayerState,map:BoardState,coords:Vector2i)->bool:
	var federation_connect = false
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_federation_connected():
			federation_connect = true
	##是否靠近已经成为联邦的地区
	if not federation_connect:
		for federation in map.get_federation(player.player_id):
			for fede_coords in federation:
				if HexCalculator.cal_distance_offset(fede_coords,coords)<=1:
					return false
	##是否是非玩家星球
	if not map.get_tile_at_map(coords):
		return false
	if map.get_tile_at_map(coords)._tile_type == Enums.TileType.SPACESHIP:
		return false
	elif map.get_tile_at_map(coords)._tile_type == Enums.TileType.PLANET:
		if not map.get_tile_at_map(coords).has_player_building(player.player_id):
			return false
		elif map.get_tile_at_map(coords).get_building()[player.player_id] == Enums.BuildingType.GAIAFORMER:
			return false
	return true
##选择一点，返回与这个点相连的该玩家建筑,包括卫星
static func get_building_cluster(player:PlayerState,map:BoardState,coords:Vector2i)->Array[Vector2i]:
	var building:Array[Vector2i]
	var cluster:Dictionary[Vector2i,bool]
	cluster[coords] =  true
	var open_set:Array[Vector2i] = [coords]
	var buildings = map.get_building_on_map(player.player_id)
	var satellites = map.get_satellite_on_map(player.player_id)
	while not open_set.is_empty():
		var current = open_set.front()
		open_set.erase(current)
		for neighbor in HexCalculator.cube_ring_offset(current,1):
			if cluster.has(neighbor):
				continue
			if (buildings.has(neighbor) and buildings[neighbor]!=Enums.BuildingType.GAIAFORMER) or satellites.has(neighbor):
				cluster[neighbor] = true
				if not open_set.has(neighbor) :
					open_set.append(neighbor)
	for pos in cluster:
		building.append(pos)
	return building
##选择一个建筑群，返回与这个联邦相连的所有建筑
static func get_federation_cluster(player:PlayerState,map:BoardState,federations:Array[Vector2i])->Array[Vector2i]:
	var new_federation:Array[Vector2i] = federations.duplicate(true)
	var buildings = map.get_building_on_map(player.player_id)
	var satellites = map.get_satellite_on_map(player.player_id)
	var open_set = federations.duplicate(true)
	while  not open_set.is_empty():
		var current = open_set.front()
		open_set.erase(current)
		for neighbor in HexCalculator.cube_ring_offset(current,1):
			if new_federation.has(neighbor):
				continue
			if (buildings.has(neighbor) and buildings[neighbor]!=Enums.BuildingType.GAIAFORMER) or satellites.has(neighbor):
				new_federation.append(neighbor)
				if not open_set.has(neighbor) :
					open_set.append(neighbor)
	return new_federation
#-------------辅助计算函数--------------
##选择一个初始点,在Buildings这个格子数组有多少格子和这个点连通
static func _get_buildings_in_cluster(buildings:Array[Vector2i],building:Vector2i)->Dictionary[Vector2i,bool]:
	var cluster:Dictionary[Vector2i,bool]
	cluster[building] =  true
	var open_set:Array[Vector2i] = [building]
	
	while not open_set.is_empty():
		var current = open_set.front()
		open_set.erase(current)
		for neighbor in HexCalculator.cube_ring_offset(current,1):
			if cluster.has(neighbor):
				continue
			if buildings.has(neighbor):
				cluster[neighbor] = true
				if not open_set.has(neighbor) :
					open_set.append(neighbor)
	return cluster
static func _heuristic_cost_estimate(start_node:Vector2i,cluster:Dictionary[Vector2i,bool])->int:
	var min_dist = 9999
	for target in cluster:
		min_dist = mini(min_dist,HexCalculator.cal_distance_offset(target,start_node))
	return min_dist
#获取F_score 最小的点
static func _get_lowest_f_score_node(open_set:Dictionary[Vector2i,bool],f_score:Dictionary[Vector2i,float])->Vector2i:
	
	#var lowest_node = open_set[0]
	#var lowest_val = f_score.get(lowest_node,999)
	##遍历openset，找到f_socre最小的点
	#for i in range(1,open_set.size()):
		#var node = open_set[i]
		#var val = f_score.get(node,9999)
		#if val<lowest_val:
			#lowest_val = val
			#lowest_node = node
	
	var lowest_node:Vector2i
	var lowest_val:float = 9999
	for node in open_set:
		var val = f_score.get(node,999)
		if val < lowest_val:
			lowest_val = val
			lowest_node = node
	
	return lowest_node

static func _reconstruct_path(came_from:Dictionary[Vector2i,Vector2i],current:Vector2i)->Array[Vector2i]:
	var path:Array[Vector2i]
	#终点倒退回起点，只返回建筑中间的桥梁，current即在cluster内部,start没有在循环中加入
	var temp = current
	while came_from.has(temp):
		var prev = came_from[temp]
		
		if temp != current:
			path.append(temp)
		temp = prev
	
	path.reverse()
	return path
##返回是否是卫星无法放置的地方，true则是障碍
static func _is_obstacle(player:PlayerState,map:BoardState,coords:Vector2i,select_buildings:Array[Vector2i],
	buildings:Dictionary[Vector2i,Enums.BuildingType],special_satellite:Array[Vector2i],is_connected_federation:bool = false)->bool:
	var tile = map.get_tile_at_map(coords)
	##是否是非玩家星球
	if not tile:
		return true
	if tile._tile_type == Enums.TileType.SPACESHIP:
		return true
	elif tile._tile_type == Enums.TileType.PLANET:
		if not tile.has_player_building(player.player_id):
			return true
		elif tile.get_building()[player.player_id] == Enums.BuildingType.GAIAFORMER:
			return true
	##如果是玩家未选中的星球，周围是障碍
	#for building in buildings:
		#if buildings[building] == Enums.BuildingType.GAIAFORMER:
			#if building == coords:
				#return true
		#else:
			#if not select_buildings.has(building):
				#if HexCalculator.cal_distance_offset(building,coords)<=1:
					#return true
	###如果是玩家未选中的特殊卫星，周围是障碍
	#for satellite in special_satellite:
		#if not select_buildings.has(satellite):
			#if HexCalculator.cal_distance_offset(satellite,coords)<=1:
				#return true
	if not is_connected_federation:
		##是否靠近已经成为联邦的地区
		for federation in map.get_federation(player.player_id):
			for fede_coords in federation:
				if HexCalculator.cal_distance_offset(fede_coords,coords)<=1:
					return true
	else:
		##如果靠近没有选中的联邦，周围是障碍
		if not map.get_federation(player.player_id).is_empty():
			for fede in map.get_federation(player.player_id).back():
				if not select_buildings.has(fede):
					if HexCalculator.cal_distance_offset(fede,coords)<=1:
						return true
	return false
static func _is_include_old_federation(new_federation:Array[Vector2i],old_federation:Array[Vector2i])->bool:
	for coords in old_federation:
		if not new_federation.has(coords):
			return false
	return true
static func _get_federation_satellites(player:PlayerState,map:BoardState,federations:Array[Vector2i])->Array[Vector2i]:
	var array:Array[Vector2i]
	for coords in federations:
		if map.get_tile_at_map(coords)._tile_type == Enums.TileType.SPACE:
			if not map.get_tile_at_map(coords).has_owern_satellite(player.player_id):
				array.append(coords)
	return array
static func _get_federation_buildings(map:BoardState,federations:Array[Vector2i])->Array[Vector2i]:
	var array:Array[Vector2i]
	for coords in federations:
		if map.get_tile_at_map(coords)._tile_type == Enums.TileType.PLANET:
			array.append(coords)
	return array
static func _get_special_satellites(player:PlayerState,map:BoardState,federations:Array[Vector2i])->Array[Vector2i]:
	var array:Array[Vector2i]
	for coords in federations:
		if map.get_tile_at_map(coords)._tile_type == Enums.TileType.SPACE:
			if (
				map.get_tile_at_map(coords).has_owern_satellite(player.player_id) 
				and map.get_tile_at_map(coords)._statellites[player.player_id] == Tile.SatelliteType.SPECIAL
			):
				array.append(coords)
	return array
static func _get_exist_satellites(player:PlayerState,map:BoardState,federations:Array[Vector2i])->Array[Vector2i]:
	var array:Array[Vector2i]
	for coords in federations:
		if map.get_tile_at_map(coords)._tile_type == Enums.TileType.SPACE:
			if (
				map.get_tile_at_map(coords).has_owern_satellite(player.player_id) 
				and map.get_tile_at_map(coords)._statellites[player.player_id] == Tile.SatelliteType.NORMAL
			):
				array.append(coords)
	return array
#---------excutor-----------
static func apply_gain_federation(player:PlayerState,game:GameState,type:Enums.FederationType,ctx:BaseCommand.SourceContext):
	var research = game._research_state
	if not validate_gain_federation(player,research,type,ctx):
		return false
	#玩家获得城邦片
	if ctx.source_type == Enums.PendingSourceType.RESEARCH_LEVEL:
		research.take_terra_federation()
	elif ctx.source_type == Enums.PendingSourceType.FEDERATION:
		research.take_federation(type)
		game.pop_request(player.player_id,)
	player.gain_federation(type)
	#玩家获得城邦奖励
	var source_ctx = PendingRequestFactory.create_source_context(
		player.player_id,
		Enums.PendingSourceType.FEDERATION,
		type,
		Enums.PendingSourceType.FEDERATION
		)
	for effect in ConfigLoader.get_federation_config(type).effect_config:
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	##触发得分
	ScoreSystem.apply_trigger_score(player,game._round_state,ScoreEffectConfig.ConditionType.FEDERATION)
	return true
static func apply_score_federation(player:PlayerState,game:GameState,type:Enums.FederationType,ctx:BaseCommand.SourceContext)->bool:
	if not validate_score_federation(player,type):
		return false
	##如果是特殊行动，花费
	if ctx.source_type == Enums.PendingSourceType.ACTION:
		var action_cost:Dictionary[Enums.ResourceType,int] =  ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
		for resource in action_cost:
			ResourceSystem.apply_spend_resource(player,resource,action_cost[resource])
		if not game._action_state.take_action(ctx.subtype):
			player.take_action(ctx.subtype)
		ScoreSystem.apply_trigger_score(player,game._round_state,ScoreEffectConfig.ConditionType.QIC_ACTION)
	var source_ctx = PendingRequestFactory.create_source_context(
		player.player_id,
		Enums.PendingSourceType.FEDERATION,
		type,
		ctx.source_type
		)
	game.pop_request(player.player_id)
	for effect in ConfigLoader.get_federation_config(type).effect_config:
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	
	##触发得分
	return true
static func apply_federation(player:PlayerState,game:GameState,federations:Array[Vector2i])->bool:
	var map = game._board_state
	if not validate_federation(player,map,federations):
		return false
	var satellites = _get_federation_satellites(player,map,federations)
	var federation_cost_override = false
	var federation_cost:Enums.ResourceType
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_federation_cost_type():
			federation_cost_override = true
			federation_cost = ConfigLoader.get_ability_config(ability).cost
	#花费资源
	if federation_cost_override:
		ResourceSystem.apply_spend_resource(player,federation_cost,satellites.size())
	else:
		ResourceSystem.apply_special_cost(player,Enums.SpecialCostType.DISCARD_POWER,satellites.size())
	
	#连接城邦
	map.add_federation(player.player_id,federations)
	for coords in satellites:
		map.get_tile_at_map(coords).set_satellite(player.player_id)
	
	#获得奖励
	var source_ctx = PendingRequestFactory.create_source_context(
		player.player_id,
		Enums.PendingSourceType.FEDERATION,
		-1,
		)
	var effect = SpecialAwardConfig.new()
	effect.special_award = Enums.SpecialGainType.GAIN_FEDERATION
	EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	return true

class AStartPath:
	var path:Array[Vector2i] = []
	var cost:float = -1.0

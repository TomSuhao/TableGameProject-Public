shader_type canvas_item;

// 定义外部可以控制的参数
uniform vec4 glow_color : source_color = vec4(1.0, 1.0, 1, 1.0); // 光晕颜色
uniform float glow_width : hint_range(0.0, 30.0) = 25.0;            // 光晕宽度
uniform float glow_intensity : hint_range(0.0, 5.0) = 1.2;  // 光晕强度

void fragment() {
	// 1. 获取原本的建筑颜色
	vec4 col = texture(TEXTURE, UV)*COLOR;
	
	// 2. 核心：计算边缘算法 (向四周采样)
	// 检查这个像素点周围的透明度差，差越大，说明是边缘
	float alpha = col.a;
	alpha += texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y) * glow_width).a;
	alpha += texture(TEXTURE, UV + vec2(0.0, -TEXTURE_PIXEL_SIZE.y) * glow_width).a;
	alpha += texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0) * glow_width).a;
	alpha += texture(TEXTURE, UV + vec2(-TEXTURE_PIXEL_SIZE.x, 0.0) * glow_width).a;
	
	// alpha 越接近 1，说明越在建筑内部；alpha 越在 0 到 1 之间，说明是边缘
	// clamp 将其限制在 0-1
	float alpha_edge = clamp(alpha, 0.0, 1.0);
	
	// 3. 霓虹灯核心：如果 वर्ल्ड एनवायरनमेंट 启用了 Glow + Additive
	// 我们可以让光晕的 RGB 值超过 1.0，使其“产生爆亮度”
	// 用 final_glow_color = 颜色 * 强度。如果强度>1，由于Additive，看起来就是发光
	vec4 final_glow_color = glow_color * glow_intensity;
	
	// 4. 混合原本颜色和光晕颜色
	// 原本建筑的 Alpha 作为混合因子
	vec4 final_col = mix(final_glow_color, col, col.a);
	
	// 5. 将 final_glow_color 的 Alpha 设为 alpha_edge (让光晕向外淡出)
	final_col.a = alpha_edge * mix(1.0, col.a, col.a); // 这里的 mix 是为了保留建筑本来的透明部分

	COLOR = final_col;
}

// Grass & Wind Kit - stylized grass (REEBOO Labs). Godot 4.4+, Forward+ / Mobile / Compatibility.
// Use on the grass meshes of the kit (UV.y = 0 at the root, 1 at the tip) in a MultiMeshInstance3D or a MeshInstance3D.
// Wind direction, strength and gusts come from the global shader parameters (see wind_common.gdshaderinc).
shader_type spatial;
render_mode cull_disabled, world_vertex_coords, specular_schlick_ggx;

#include "res://addons/grass_wind_kit/shaders/wind_common.gdshaderinc"

group_uniforms colors;
uniform vec4 base_color : source_color = vec4(0.10, 0.28, 0.08, 1.0);
uniform vec4 tip_color : source_color = vec4(0.56, 0.82, 0.30, 1.0);
uniform float gradient_power : hint_range(0.2, 4.0) = 1.2;
uniform vec4 patch_color : source_color = vec4(0.78, 0.80, 0.30, 1.0);
uniform float patch_amount : hint_range(0.0, 1.0) = 0.35;
uniform float patch_size : hint_range(1.0, 40.0) = 7.0;
uniform vec4 dry_tip_color : source_color = vec4(0.85, 0.78, 0.45, 1.0);
uniform float dry_tip_chance : hint_range(0.0, 1.0) = 0.12;
uniform float clump_brightness_jitter : hint_range(0.0, 0.5) = 0.12;
uniform float root_darkness : hint_range(0.0, 1.0) = 0.4;
uniform float gust_highlight : hint_range(0.0, 1.0) = 0.22;
uniform float translucency : hint_range(0.0, 1.0) = 0.35;
uniform float tip_emission : hint_range(0.0, 4.0) = 0.0;
uniform float normal_up : hint_range(0.0, 1.0) = 0.75;
uniform float roughness : hint_range(0.0, 1.0) = 0.85;
group_uniforms snow;
uniform float snow_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 snow_color : source_color = vec4(0.93, 0.96, 1.0, 1.0);
group_uniforms wind;
uniform float wind_influence : hint_range(0.0, 3.0) = 1.0;
uniform float sway : hint_range(0.0, 1.0) = 0.25;
uniform float flutter : hint_range(0.0, 0.5) = 0.06;
uniform float stiffness : hint_range(0.5, 3.0) = 1.4;
group_uniforms interaction;
uniform float push_strength : hint_range(0.0, 2.0) = 0.9;
uniform float push_flatten : hint_range(0.0, 1.0) = 0.45;

varying float v_h;
varying float v_rnd;
varying float v_gust;
varying vec3 v_root;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float h = clamp(UV.y, 0.0, 1.0);
	float rnd = gw_hash(root.xz * 1.37 + vec2(3.1, 9.7));
	float gust;
	vec2 bend = gw_wind_bend(root, rnd, wind_influence, sway, flutter, h, gust);
	vec3 push = gw_push(root);
	float hy = max(VERTEX.y - root.y, 0.0);
	float curve = pow(h, stiffness);
	vec2 off = bend * hy * curve + push.xy * push_strength * hy * curve;
	vec3 v = gw_apply_bend(VERTEX, root, off);
	v.y = mix(v.y, root.y + (v.y - root.y) * (1.0 - push_flatten), clamp(push.z, 0.0, 1.0));
	VERTEX = v;
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), normal_up));
	v_h = h;
	v_rnd = rnd;
	v_gust = gust * gw_wind.w * clamp(gw_wind.z, 0.0, 1.5);
	v_root = root;
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	float g = pow(v_h, gradient_power);
	vec3 col = mix(base_color.rgb, tip_color.rgb, g);
	float pn = gw_noise(v_root.xz / patch_size) * 0.7 + gw_noise(v_root.xz / patch_size * 2.7 + 11.0) * 0.3;
	col = mix(col, patch_color.rgb * mix(0.55, 1.0, g), smoothstep(0.45, 0.8, pn) * patch_amount);
	float dry = step(1.0 - dry_tip_chance, fract(v_rnd * 7.13));
	col = mix(col, dry_tip_color.rgb, dry * smoothstep(0.45, 1.0, v_h) * 0.8);
	col *= 1.0 + (fract(v_rnd * 3.7) - 0.5) * 2.0 * clump_brightness_jitter;
	col *= mix(1.0 - root_darkness, 1.0, smoothstep(0.0, 0.6, v_h));
	col += tip_color.rgb * v_gust * gust_highlight * g;
	float sn = smoothstep(1.0 - snow_amount * 1.15, 1.05 - snow_amount, v_h + (gw_noise(v_root.xz * 3.0) - 0.5) * 0.3);
	col = mix(col, snow_color.rgb, sn * step(0.001, snow_amount));
	ALBEDO = col;
	ROUGHNESS = roughness;
	SPECULAR = 0.25;
	BACKLIGHT = tip_color.rgb * translucency * g * (1.0 - sn);
	EMISSION = tip_color.rgb * tip_emission * g * g * (0.6 + v_gust);
}

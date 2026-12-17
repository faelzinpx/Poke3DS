// Grass & Wind Kit - shared wind code (REEBOO Labs).
// Global shader parameters (Project Settings > Shader Globals, added by the plugin):
//   gw_wind       vec4  x,y = wind direction on the XZ plane, z = strength (0..2), w = gust strength (0..2)
//   gw_wind_time  vec4  x = sway clock, y = gust scroll distance (m), z = gust size (m), w = 1 when driven by the GrassWind autoload
//   gw_push_0..3  vec4  xyz = pusher position (world), w = radius (0 = off)        (3D grass, flowers, bushes)
//   gw_push2d_0..1 vec4 xy = pusher position (canvas), z = radius px, w = strength (2D sway)
// Without the autoload (for example in the editor) the wind still runs from TIME.

global uniform vec4 gw_wind;
global uniform vec4 gw_wind_time;
global uniform vec4 gw_push_0;
global uniform vec4 gw_push_1;
global uniform vec4 gw_push_2;
global uniform vec4 gw_push_3;

// gw_hash: adapted from "Hash without Sine" by David Hoskins (MIT, 2014), see LICENSE.txt, third-party code.
float gw_hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

float gw_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = gw_hash(i);
	float b = gw_hash(i + vec2(1.0, 0.0));
	float c = gw_hash(i + vec2(0.0, 1.0));
	float d = gw_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

vec2 gw_dir() {
	float l = length(gw_wind.xy);
	return l > 0.0001 ? gw_wind.xy / l : vec2(1.0, 0.0);
}

float gw_clock() {
	return gw_wind_time.w > 0.5 ? gw_wind_time.x : TIME;
}

// Gust field 0..1 at a world XZ position. Travels along the wind direction.
float gw_gust(vec2 xz) {
	vec2 dir = gw_dir();
	bool driven = gw_wind_time.w > 0.5;
	float scroll = driven ? gw_wind_time.y : TIME * 3.0;
	float size = driven ? max(gw_wind_time.z, 0.5) : 9.0;
	vec2 p = (xz - dir * scroll) / size;
	float g = gw_noise(p) * 0.65 + gw_noise(p * 2.31 + vec2(7.1, 3.7)) * 0.35;
	return smoothstep(0.32, 0.82, g);
}

// Wind bend per metre of height above the root (XZ). rnd: 0..1 per plant.
// sway: idle oscillation amount, flutter: fast side shake.
vec2 gw_wind_bend(vec3 root, float rnd, float influence, float sway, float flutter, float h, out float gust) {
	vec2 dir = gw_dir();
	float strength = gw_wind.z * influence;
	float t = gw_clock();
	gust = gw_gust(root.xz);
	float lean = strength * (0.18 + gw_wind.w * gust * 0.62);
	float phase = rnd * 6.2831 + dot(root.xz, dir) * 0.45;
	float osc = sin(t * (1.55 + rnd * 0.7) + phase) * sway * (0.25 + strength * 0.75);
	float flick = sin(t * (6.5 + rnd * 3.0) + rnd * 31.0 + h * 2.5) * flutter * strength * (0.4 + gust);
	vec2 side = vec2(-dir.y, dir.x);
	return dir * (lean + osc * 0.55) + side * (osc * 0.3 + flick);
}

// Push away from up to 4 pushers. Returns XZ push (m per m of height) in xy and a 0..1 flatten amount in z.
vec3 gw_push_one(vec4 p, vec3 root) {
	if (p.w <= 0.0) {
		return vec3(0.0);
	}
	vec2 d = root.xz - p.xz;
	float dist = length(d);
	float f = 1.0 - smoothstep(p.w * 0.25, p.w, dist);
	f *= 1.0 - smoothstep(1.2, 2.5, abs(root.y - p.y));
	vec2 n = dist > 0.0001 ? d / dist : vec2(1.0, 0.0);
	return vec3(n * f, f);
}

vec3 gw_push(vec3 root) {
	return gw_push_one(gw_push_0, root) + gw_push_one(gw_push_1, root) + gw_push_one(gw_push_2, root) + gw_push_one(gw_push_3, root);
}

// Bend a vertex that is hy metres above its root by a horizontal offset (m), keeping the length about the same.
vec3 gw_apply_bend(vec3 v, vec3 root, vec2 off) {
	float hy = max(v.y - root.y, 0.0);
	float l = length(off);
	float maxl = hy * 0.92;
	if (l > maxl && l > 0.0) {
		off *= maxl / l;
		l = maxl;
	}
	float ny = sqrt(max(hy * hy - l * l, 0.0));
	return vec3(v.x + off.x, root.y + ny + (v.y - root.y - hy), v.z + off.y);
}

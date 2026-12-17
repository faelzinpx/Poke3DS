// Adaptado de Lesus, CC0, https://godotshaders.com/shader/water-shader-3d-godot-4-3/
// Original em assets/agua/water_shader/water.gdshader
shader_type spatial;
render_mode depth_draw_always, cull_disabled;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear;
uniform sampler2D DEPTH_TEXTURE : hint_depth_texture, filter_nearest;
uniform sampler2D normalmap_a : repeat_enable,filter_linear_mipmap;
uniform sampler2D normalmap_b : repeat_enable,filter_linear_mipmap;
uniform sampler2D foam_texture : repeat_enable,filter_linear_mipmap;
uniform float beers_law = .39;
uniform float time_factor = 2.3;
uniform float noise_zoom = 1.;
uniform float noise_amp = .045;
uniform vec4 wave_1 = vec4(0.3, 4.0, 0.0360, 19.0);
uniform vec4 wave_2 = vec4(-0.26, -0.19, 0.0018, 34.0);
uniform vec4 wave_3 = vec4(-7.67, 5.63, 0.0180, 27.0);
uniform vec4 wave_4 = vec4(-0.42, -1.63, 0.0180, 23.0);
uniform vec4 wave_5 = vec4(1.66, 0.07, 0.027, 15.0);
uniform vec4 wave_6 = vec4(1.20, 1.14, 0.0018, 29.0);
uniform vec4 wave_7 = vec4(-1.6, 7.3, 0.0198, 17.0);
uniform vec4 wave_8 = vec4(-0.42, -1.63, 0.0270, 13.0);

// Fresnel function to calculate the reflection/refraction effect
float fresnel(float amount, vec3 normal, vec3 view) {
    return pow((1.0 - clamp(dot(normalize(normal), normalize(view)), 0.0, 1.0)), amount);
}

// Function to calculate dynamic amplitude based on position and time
float dynamic_amplitude(vec2 pos, float time) {
    return 1.0 + 0.5 * sin(time + length(pos) * 0.1);
}

// Hash function for noise generation
float hash(vec2 p) {
    return fract(sin(dot(p * 17.17, vec2(14.91, 67.31))) * 4791.9511);
}

// 2D noise function
float noise(vec2 x) {
    vec2 p = floor(x);
    vec2 f = fract(x);
    f = f * f * (3.0 - 2.0 * f);
    vec2 a = vec2(1.0, 0.0);
    return mix(mix(hash(p + a.yy), hash(p + a.xy), f.x),
               mix(hash(p + a.yx), hash(p + a.xx), f.x), f.y);
}

// Fractional Brownian Motion (fBM) function for generating complex noise
float fbm(vec2 x) {
    float height = 0.0;
    float amplitude = 0.5;
    float frequency = 3.0;
    for (int i = 0; i < 6; i++) {
        height += noise(x * frequency) * amplitude;
        amplitude *= 0.5;
        frequency *= 2.0;
    }
    return height;
}

// Structure to hold wave results: displacement, tangent, binormal, and normal
struct WaveResult {
    vec3 displacement;
    vec3 tangent;
    vec3 binormal;
    vec3 normal;
};

// Gerstner wave function to calculate wave displacement and normals
WaveResult gerstner_wave(vec4 params, vec2 pos, float time) {
    float steepness = params.z * dynamic_amplitude(pos, time);
    float wavelength = params.w;
    float k = 2.0 * PI / wavelength;
    float c = sqrt(9.81 / k);
    vec2 d = normalize(params.xy);
    float f = k * (dot(d, pos.xy) - c * time);
    float a = steepness / k;

    vec3 displacement = vec3(d.x * (a * cos(f)), a * sin(f), d.y * (a * cos(f)));

    vec3 tangent = vec3(1.0 - d.x * d.x * steepness * sin(f), d.x * steepness * cos(f), -d.x * d.y * steepness * sin(f));
    vec3 binormal = vec3(-d.x * d.y * steepness * sin(f), d.y * steepness * cos(f), 1.0 - d.y * d.y * steepness * sin(f));
    vec3 normal = normalize(cross(binormal, tangent));

    return WaveResult(displacement, tangent, binormal, normal);
}

// Function to combine multiple Gerstner waves
WaveResult wave(vec2 pos, float time) {
    WaveResult waveResult;
    waveResult.displacement = vec3(0.0);
    waveResult.tangent = vec3(1.0, 0.0, 0.0);
    waveResult.binormal = vec3(0.0, 0.0, 1.0);
    waveResult.normal = vec3(0.0, 1.0, 0.0);

    WaveResult wr;
    wr = gerstner_wave(wave_1, pos, time);
    waveResult.displacement += wr.displacement;
    waveResult.tangent += wr.tangent;
    waveResult.binormal += wr.binormal;
    waveResult.normal += wr.normal;

    wr = gerstner_wave(wave_2, pos, time);
    waveResult.displacement += wr.displacement;
    waveResult.tangent += wr.tangent;
    waveResult.binormal += wr.binormal;
    waveResult.normal += wr.normal;

    wr = gerstner_wave(wave_3, pos, time);
    waveResult.displacement += wr.displacement;
    waveResult.tangent += wr.tangent;
    waveResult.binormal += wr.binormal;
    waveResult.normal += wr.normal;

    wr = gerstner_wave(wave_4, pos, time);
    waveResult.displacement += wr.displacement;
    waveResult.tangent += wr.tangent;
    waveResult.binormal += wr.binormal;
    waveResult.normal += wr.normal;

    wr = gerstner_wave(wave_5, pos, time);
    waveResult.displacement += wr.displacement;
    waveResult.tangent += wr.tangent;
    waveResult.binormal += wr.binormal;
    waveResult.normal += wr.normal;

    wr = gerstner_wave(wave_6, pos, time);
    waveResult.displacement += wr.displacement;
    waveResult.tangent += wr.tangent;
    waveResult.binormal += wr.binormal;
    waveResult.normal += wr.normal;

    wr = gerstner_wave(wave_7, pos, time);
    waveResult.displacement += wr.displacement;
    waveResult.tangent += wr.tangent;
    waveResult.binormal += wr.binormal;
    waveResult.normal += wr.normal;

    wr = gerstner_wave(wave_8, pos, time);
    waveResult.displacement += wr.displacement;
    waveResult.tangent += wr.tangent;
    waveResult.binormal += wr.binormal;
    waveResult.normal += wr.normal;

    // Add noise to the wave displacement for more natural look
    waveResult.displacement.y += fbm(pos.xy * (noise_zoom / 50.0)) * noise_amp;

    return waveResult;
}


varying vec3 world_position;
varying float height;
varying vec3 swell;
void vertex(){
    float strength=(1.-smoothstep(85.,135.,distance(CAMERA_POSITION_WORLD,VERTEX)))*smoothstep(.0,3.,UV.x)*(1.-smoothstep(18.,24.,UV.x));
    vec3 n=vec3(0.,1.,0.);
    height=0.;
    if(strength>.0){
        WaveResult wr=wave(VERTEX.xz,TIME/time_factor);
        VERTEX+=wr.displacement*strength;
        height=wr.displacement.y*strength;
        n=normalize(mix(n,normalize(wr.normal),strength));
    }
    swell=n;
    world_position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
#include "mar_comum.gdshaderinc"
void fragment(){
    vec2 uv=world_position.xz;
    float dist=distance(CAMERA_POSITION_WORLD,world_position);
    float detail=1.-smoothstep(65.,480.,dist);
    ROUGHNESS=.32;
    SPECULAR=.26;
    vec3 deep=vec3(.009,.087,.254);
    vec3 far_color=distant_color(UV,COLOR,NORMAL,VIEW);
    if(dist>135.){
        ALBEDO=far_color;
    }else{
    vec2 a=uv*.048+vec2(.018,.012)*TIME;
    vec2 b=uv*.123-vec2(.013,.023)*TIME;
    vec2 na=texture(normalmap_a,a).rg*2.-1.;
    vec2 nb=texture(normalmap_b,b+.023*na).rg*2.-1.;
    vec2 slope=mix(na,nb,.4)*(.024+.18*detail)*(1.-smoothstep(90.,135.,dist));
    vec3 n=normalize(swell+vec3(slope.x,0.,slope.y));
    NORMAL=normalize(mat3(VIEW_MATRIX)*n);
    float depth_raw=texture(DEPTH_TEXTURE,SCREEN_UV).r;
    float depth=PROJECTION_MATRIX[3][2]/max(.000001,depth_raw+PROJECTION_MATRIX[2][2]);
    float gap=max(0.,depth+VERTEX.z);
    float water_depth=min(max(UV.x,0.),gap);
    float depth_blend=1.-exp(-water_depth*beers_law);
    float power=pow(depth_blend,2.5);
    vec3 screen_color=texture(SCREEN_TEXTURE,SCREEN_UV).rgb;
    vec3 shallow=vec3(.014,.655,.605);
    vec3 color=mix(shallow,deep,power);
    color=mix(color,pow(COLOR.rgb,vec3(2.2)),.24*(1.-smoothstep(9.,18.,UV.x)));
    float ripple=texture(foam_texture,b*.57+na*.031).r;
    float caustic=1.-smoothstep(.008,.055,abs(ripple-.49));
    color=mix(screen_color*(vec3(.72,1.,1.)+.36*caustic*detail),color,.28+.72*depth_blend);
    float reflection=fresnel(4.,NORMAL,VIEW);
    color=mix(color,vec3(.32,.68,.89),reflection*.46);
    float foam=texture(foam_texture,uv*.21+nb*.052+TIME*.034).r;
    float edge=1.-smoothstep(.04,.27+.32*foam,water_depth);
    float rim=(1.-smoothstep(.04,.13,abs(water_depth-.66-.17*sin(TIME*1.6+4.*ripple))))*smoothstep(.38,.69,foam);
    float peak=smoothstep(.086,.17,height)*smoothstep(.53,.73,foam);
    ALBEDO=mix(color,vec3(.88,1.,1.),clamp(edge+.55*rim+.6*peak,0.,1.));
    ALBEDO=mix(ALBEDO,far_color,smoothstep(85.,135.,dist));
    }
}

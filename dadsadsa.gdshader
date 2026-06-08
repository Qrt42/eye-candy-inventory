shader_type canvas_item;

uniform float position = -0.2;

uniform float speed = 1.0;
uniform float ray1_density = 8.0;
uniform float ray2_density = 30.0;
uniform float ray2_intensity : hint_range(0.0, 1.0) = 0.3;

uniform vec4 color : source_color = vec4(1.0, 0.9, 0.65, 0.8);

uniform bool hdr = false;
uniform float seed = 5.0;

uniform float amplitude = 0.5;
uniform float frequency = 3.0;


float random(vec2 uv) {
    return fract(sin(dot(uv.xy,
        vec2(12.9898,78.233))) *
            43758.5453123);
}


float noise(vec2 uv) {
    vec2 uv_index = floor(uv);
    vec2 uv_fract = fract(uv);

    // Four corners in 2D of a tile
    float a = random(uv_index);
    float b = random(uv_index + vec2(1.0, 0.0));
    float c = random(uv_index + vec2(0.0, 1.0));
    float d = random(uv_index + vec2(1.0, 1.0));

	vec2 blur = uv_fract * uv_fract * (3.0-2.0 * uv_fract);
    //vec2 blur = smoothstep(0.0, 1.0, uv_fract);

    return mix(a, b, blur.x) +
            (c - a) * blur.y * (1.0 - blur.x) +
            (d - b) * blur.x * blur.y;
}


float fbm(vec2 uv, int octaves, float p_amplitude, float p_frequency) {
	float value = 0.0;

    for(int i = 0; i < octaves; i++) {
        value += p_amplitude * noise(p_frequency * uv);
        p_amplitude *= 0.5;
        p_frequency *= 2.0;
    }
    return value;
}

vec4 screen(vec4 base, vec4 blend){
	return 1.0 - (1.0 - base) * (1.0 - blend);
}

vec2 polar_coordinates(vec2 uv, vec2 center, float zoom, float repeat)
{
	vec2 dir = uv - center;
	float radius = length(dir) * 2.0;
	float angle = atan(dir.y, dir.x) * 1.0/(3.1416 * 2.0);
	return mod(vec2(radius * zoom, angle * repeat), 1.0);
}

void fragment() {
	vec2 transformed_uv = polar_coordinates(UV, vec2(0.5), .5, 1.0);
	// Animate the ray according the the new transformed UVs
	vec2 ray1 = vec2(transformed_uv.y * ray1_density + (TIME * speed * 0.1) * (ray1_density * 0.2) + seed, 1.0);
	vec2 ray2 = vec2(transformed_uv.y * ray2_density + (TIME * speed * .2) * (ray2_density * 0.2) + seed, 1.0);

	// Apply the noise pattern (i.e. create the rays)
	float rays;

	if (hdr){
		float mask1 = pow(noise(ray1), 1.5);
		float mask2 = pow(noise(ray2) * ray2_intensity, 1.5);
		rays = mask1 + mask2;
	} else {
		 rays = clamp(noise(ray1) + (noise(ray2) * ray2_intensity), 0., 1.);
	}

	// Fade out edges
	//rays *= smoothstep(0.0, falloff, (1.0 - transformed_uv.x)); // Bottom
	//rays *= smoothstep(0.0 + cutoff, edge_fade + cutoff, transformed_uv.x); // Left
	//rays *= smoothstep(0.0 + cutoff, edge_fade + cutoff, 1.0 - transformed_uv.x); // Right

	// Color to the rays
	vec3 shine = vec3(rays) * color.rgb * 10.0 * fbm(UV, 6, amplitude, frequency);

	// Try different blending modes for a nicer effect. "Screen" is included in the code,
	// but take a look at https://godotshaders.com/snippet/blending-modes/ for more.
	// With "Screen" blend mode:
	//shine = screen(COLOR, vec4(color)).rgb;

	COLOR = vec4(shine * rays, 1.0);
	//COLOR = show_uv_as_color(rect_uv);
}

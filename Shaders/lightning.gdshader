shader_type canvas_item;

uniform sampler2D textureNoise: repeat_enable;
uniform float radius: hint_range(0.0, 1.0) = 0.459;
uniform float effectControl: hint_range(0.0, 1.0) = 0.309;
uniform float burnSpeed: hint_range(0.0, 3.0) = 0.076;
uniform float shape: hint_range(0.0, 10.0) = 1.0;
uniform vec3 color : source_color = vec3(1.0);
uniform bool vertical = false;

void fragment() {
    vec2 centerDistVec = vec2(0.5) - UV;

	float distToCircleEdge = length(centerDistVec) * radius;
	float distToSquareEdge = 0.5*(0.5 - min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y)));
	float distToEdge = mix(distToCircleEdge,distToSquareEdge,shape);

    float gradient = smoothstep(0.5, 0.5 - radius, distToEdge);

    float y = vertical ? 1.0 : 0.0;
	float x = -1.0;
	if (vertical)
	{
		x = 0.0;
	}

    vec2 direction = vec2(x, y) * burnSpeed;
    float noiseValue = texture(textureNoise, UV + direction * TIME).r;

    float opacity = step(radius, mix(gradient, noiseValue, effectControl) - distToEdge);

    COLOR = texture(TEXTURE, UV) * vec4(color.r, color.g, color.b, opacity);
}


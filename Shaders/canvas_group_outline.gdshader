shader_type canvas_item;

uniform vec4 line_colour : source_color = vec4(1.0);
uniform int line_thickness : hint_range(0, 10) = 1;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	vec4 base = texture(screen_texture, SCREEN_UV);
	vec2 pixel = SCREEN_PIXEL_SIZE * float(line_thickness);

	bool edge = false;

	float up    = texture(screen_texture, SCREEN_UV + vec2(0.0, -pixel.y)).a;
	float down  = texture(screen_texture, SCREEN_UV + vec2(0.0,  pixel.y)).a;
	float left  = texture(screen_texture, SCREEN_UV + vec2(-pixel.x, 0.0)).a;
	float right = texture(screen_texture, SCREEN_UV + vec2( pixel.x, 0.0)).a;

	if (up > 0.0 || down > 0.0 || left > 0.0 || right > 0.0) {
		edge = true;
	}

	vec4 result = base;

	if (base.a == 0.0 && edge) {
		result = line_colour;
	}

	COLOR = result;
}
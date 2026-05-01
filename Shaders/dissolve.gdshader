shader_type canvas_item;

uniform sampler2D dissolve_texture : source_color;
uniform float dissolve_value : hint_range(0,1) = 2;
uniform float burn_size: hint_range(0.0, 1.0, 0.01) = 0.08;
uniform vec4 burn_color: source_color = vec4(0.96, 0.41, 0.00, 1.0);
uniform float flash : hint_range(0.0, 1.0) = 0.0;   // 0 = no flash, 1 = full white
uniform float fade : hint_range(0.0, 1.0) = 0.0;    // 0 = white, 1 = black

void fragment() {
    vec4 base = texture(TEXTURE, UV);
    vec4 noise = texture(dissolve_texture, UV);

    /* -----------------------------
       1. FLASH TO WHITE
    ----------------------------- */
    vec3 flash_color = mix(base.rgb, vec3(1.0), flash);

    /* -----------------------------
       2. WHITE → BLACK FADE
    ----------------------------- */
    vec3 faded_color = mix(flash_color, vec3(0.0), fade);

    /* -----------------------------
       3. DISSOLVE
    ----------------------------- */

    float burn_gate = step(0.001, dissolve_value) * step(dissolve_value, 0.999);
    float burn = burn_size * burn_gate;

    float threshold = smoothstep(noise.r - burn, noise.r, dissolve_value);
    float border = smoothstep(noise.r, noise.r + burn, dissolve_value);

    vec3 final_rgb = mix(burn_color.rgb, faded_color, border);
    float final_alpha = base.a * threshold;

    COLOR = vec4(final_rgb, final_alpha);
}

//void fragment(){
    //vec4 main_texture = texture(TEXTURE, UV);
    //vec4 noise_texture = texture(dissolve_texture, UV);
	//
	//// This is needed to avoid keeping a small burn_color dot with dissolve being 0 or 1
	//// is there another way to do it?
	//float burn_size_step = burn_size * step(0.001, dissolve_value) * step(dissolve_value, 0.999);
	//float threshold = smoothstep(noise_texture.x-burn_size_step, noise_texture.x, dissolve_value);
	//float border = smoothstep(noise_texture.x, noise_texture.x + burn_size_step, dissolve_value);
	//
	//COLOR.a *= threshold;
	//COLOR.rgb = mix(burn_color.rgb, main_texture.rgb, border);
//}
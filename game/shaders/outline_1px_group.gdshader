shader_type canvas_item;
// Contorno de 1 pixel para CanvasGroup (boneco composto). CanvasGroup entrega o conteudo
// renderizado via screen_texture (nao via TEXTURE). Requer fit_margin >= 2 no CanvasGroup.

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 outline_color : source_color = vec4(0.0784314, 0.0627451, 0.0745098, 1.0);

void fragment() {
	vec4 c = texture(screen_texture, SCREEN_UV);
	vec2 px = SCREEN_PIXEL_SIZE;
	float neighbors = 0.0;
	neighbors = max(neighbors, texture(screen_texture, SCREEN_UV + vec2(px.x, 0.0)).a);
	neighbors = max(neighbors, texture(screen_texture, SCREEN_UV - vec2(px.x, 0.0)).a);
	neighbors = max(neighbors, texture(screen_texture, SCREEN_UV + vec2(0.0, px.y)).a);
	neighbors = max(neighbors, texture(screen_texture, SCREEN_UV - vec2(0.0, px.y)).a);
	if (c.a < 0.5 && neighbors > 0.5) {
		COLOR = outline_color;
	} else {
		COLOR = c;
	}
}

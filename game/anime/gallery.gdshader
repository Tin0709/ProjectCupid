shader_type canvas_item;
uniform float scroll;
uniform float viewport_width;
uniform sampler2D hall : source_color, filter_linear_mipmap, repeat_disable;
void fragment() {
	vec2 p = UV;
	// Window reflections move with the terrazzo floor.
	float y = p.y < .615 ? p.y*.686/.615 : .686+(p.y-.615)*.314/.385;
	float x = (p.x*viewport_width + scroll*(p.y < .615 ? .79 : 1.0))/1320.;
	float seam = min(fract(x),1.-fract(x));
	x = fract(x);
	vec3 col = texture(hall,vec2(.006+.988*x,y)).rgb;
	if (p.y >= .615) {
		vec3 reflected = texture(hall,vec2(.006+.988*fract(x+.5),y)).rgb;
		col=mix(col,reflected,1.0*(1.-smoothstep(.0,.13,seam)));
	}
	col = mix(col,vec3(1.,.926,.89),.15);
	COLOR = vec4(col*(1.-.11*pow(abs(p.x*2.-1.),3.)),1.);
}

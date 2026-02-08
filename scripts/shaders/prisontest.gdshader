shader_type spatial;
/// Scroll 'albedo' texture over time.


uniform sampler2D albedo : source_color, filter_nearest;


uniform vec2 scroll = vec2(1.0, 0.0);


void fragment() {
  ALBEDO = texture(albedo, mod(fma(scroll, vec2(TIME), UV), vec2(1.0))).rgb;
}
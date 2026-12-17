shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D input_texture : filter_nearest;

uniform vec2 point_a[10];
uniform vec2 point_b[10];

uniform vec4 line_color[10];

void fragment() {
    // Dimensions of the supplied texture, in pixels.
    ivec2 tex_size = textureSize(input_texture, 0);

    // Pixel coordinates of the fragment.
    vec2 pixel = UV * vec2(tex_size);

    // Sample the existing texture.
    vec4 base = texture(input_texture, UV);
	vec3 rgb = base.rgb;
	for (int i = 0; i <10; i++)
	{
		if(point_a[i] != vec2(0,0) && point_b[i] != vec2(0,0))
		{
			vec2 ab = point_b[i] - point_a[i];
    		float ab_len_sq = dot(ab, ab);
    		float t = 0.0;
    		if (ab_len_sq > 0.0) {
        		t = clamp(dot(pixel - point_a[i], ab) / ab_len_sq, 0.0, 1.0);
    		}
    		vec2 closest = point_a[i] + t * ab;
    		// Distance from the pixel to the line segment.
    		float dist = length(pixel - closest);
    		float mask = step(dist, 2.0);
			//Add line to texture
    		rgb +=  line_color[i].rgb * mask;
		}
	}

    COLOR = vec4(clamp(rgb, 0.0, 1.0), 1.0);
}
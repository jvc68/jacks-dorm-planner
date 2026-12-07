shader_type spatial;
render_mode blend_mix, depth_draw_opaque, unshaded;

uniform vec4 gridColor: source_color;
uniform vec4 checkerColor: source_color;
uniform float fadeStart = 0.0;
uniform float fadeEnd = 10.0;
uniform float unitSize = 1.0;
uniform int subdivisions: hint_range(1, 10) = 5;
uniform float majorLineThickness = 2.0;
uniform float minorLineThickness = 1.0;
uniform float minorLineAlpha: hint_range(0.0, 1.0) = .3;
uniform vec3 centerOffset = vec3(0.0, 0.0, 0.0);

float grid(vec2 pos, float unit, float thickness){
	vec2 threshold = fwidth(pos) * thickness * .5 / unit;
	vec2 posWrapped = pos / unit;
	vec2 line = step(fract(-posWrapped), threshold) + step(fract(posWrapped), threshold);
	return max(line.x, line.y);
}

float checker(vec2 pos, float unit){
	float square1 = step(.5, fract(pos.x / unit *.5));
	float square2 = step(.5, fract(pos.y / unit *.5));
	return max(square1,square2) - square1 * square2;
}

void fragment() {
	// Fragment position in world space (the mesh sitting in front of the camera)
	vec3 fragWorld = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	
	// Detect orthogonal projection (PROJECTION_MATRIX[3][3] is 1.0 in ortho, 0.0 in perspective)
	bool is_ortho = PROJECTION_MATRIX[3][3] > 0.5;
	
	// In ortho: ray starts at the pixel on the quad and shoots straight along camera -Z
	// In perspective: ray starts at camera position and shoots through the pixel
	vec3 rayOrigin = is_ortho ? fragWorld : CAMERA_POSITION_WORLD;
	vec3 rayWorld = is_ortho ? -normalize(INV_VIEW_MATRIX[2].xyz) : normalize(fragWorld - CAMERA_POSITION_WORLD);
	
	// Calculate intersection with the horizontal plane at centerOffset.y
	// (Note: changed sign convention to standard forward ray t > 0)
	float denom = rayWorld.y;
	if (abs(denom) < 0.0001) {
		discard;
	}
	
	float t = (centerOffset.y - rayOrigin.y) / denom;
	
	// Eliminate grid behind the camera / above the horizon
	if (t <= 0.0) {
		discard;
	}
	
	vec3 posWorld;
	posWorld.y = centerOffset.y;
	posWorld.xz = rayOrigin.xz + t * rayWorld.xz;
	
	// Calculate planar distance from centerOffset (note: subtracted centerOffset.xz for grid alignment)
	vec2 gridPos = posWorld.xz - centerOffset.xz;
	float distPlanar = length(gridPos);
	
	// Grid
	float line = grid(gridPos, unitSize, majorLineThickness);
	line += grid(gridPos, unitSize / float(subdivisions), minorLineThickness) * minorLineAlpha;
	line = clamp(line, 0.0, 1.0);

	// Checkerboard
	float chec = checker(gridPos, unitSize);
	
	// Distance fade factor
	float fadeFactor = 1.0 - clamp((distPlanar - fadeStart) / (fadeEnd - fadeStart), 0.0, 1.0);
	
	// Write ground plane depth into z buffer
	vec4 pp = PROJECTION_MATRIX * VIEW_MATRIX * vec4(posWorld, 1.0);
	DEPTH = pp.z / pp.w;
	
	// Final alpha
	float alphaGrid = line * gridColor.a;
	float alphaChec = chec * checkerColor.a;
	ALPHA = clamp(alphaGrid + alphaChec, 0.0, 1.0) * fadeFactor;

	// Final color (premultiplied alpha blend)
	ALBEDO = (checkerColor.rgb * alphaChec) * (1.0 - alphaGrid) + (gridColor.rgb * alphaGrid);
}
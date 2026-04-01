// Vertex Shader

struct InstanceInput {
    @location(5) model_matrix_0: vec4<f32>,
    @location(6) model_matrix_1: vec4<f32>,
    @location(7) model_matrix_2: vec4<f32>,
    @location(8) model_matrix_3: vec4<f32>,
}

struct CameraUniform {
    view_proj: mat4x4<f32>
}

@group(1) @binding(0)
var<uniform> camera: CameraUniform;

struct VertexInput {
    @location(0) position: vec3<f32>,
    @location(1) tex_coords: vec2<f32>
}

// Data passed from vertex shader to fragment shader.
// Each field is interpolated across the triangle for the fragment shader.
struct VertexOutput {
    @builtin(position) clip_position: vec4<f32>, // final position in clip space (GPU uses this for rasterization)
    @location(0) tex_coords: vec2<f32>,
}

// Runs once per vertex. No vertex buffer — generates a triangle from vertex_index alone.
// vertex_index: 0, 1, 2 -> three corners of the triangle.
@vertex
fn vs_main(
    model: VertexInput,
    instance: InstanceInput,
) -> VertexOutput {

    let model_matrix = mat4x4<f32>(
        instance.model_matrix_0,
        instance.model_matrix_1,
        instance.model_matrix_2,
        instance.model_matrix_3,
    );
    var out: VertexOutput;

    out.tex_coords = model.tex_coords;
    out.clip_position = camera.view_proj * model_matrix * vec4<f32>(model.position, 1.0);

    return out;
}

@group(0) @binding(0)
var t_diffuse: texture_2d<f32>;

@group(0) @binding(1)
var s_diffuse: sampler;
// Fragment Shader
// Runs once per pixel covered by the triangle. Returns the final color for that pixel.
// `in` contains interpolated values from the three vertices.
@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    return textureSample(t_diffuse, s_diffuse, in.tex_coords); // solid brown (RGBA)
}

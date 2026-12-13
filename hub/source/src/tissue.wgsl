// Animated "tissue under the microscope" background, in a dark H&E-inspired palette.
import { voronoi2d } from "@vgpu/wgsl-std/noise";
import { fbmSimplex3d } from "@vgpu/wgsl-std/noise/simplex";

struct Params {
  time: f32,
  texel: vec2f,
  pointer: vec2f,
}
@group(0) @binding(0) var<uniform> params: Params;

@fragment fn fs_main(@location(0) uv: vec2f) -> @location(0) vec4f {
  // Keep cells round on any screen shape: texel = 1 / size, so width / height = texel.y / texel.x.
  let aspect = params.texel.y / params.texel.x;
  // Wider screens get more, smaller cells so they look similar in size to a phone's.
  let density = 5.0 * pow(max(1.0, aspect / 0.46), 0.15);
  let p = vec2f((uv.x - 0.5) * aspect, uv.y - 0.5) * density;
  let t = params.time * 0.06;

  // Slow domain warp makes the cells drift and wobble like living tissue.
  let warp = vec2f(
    fbmSimplex3d(vec3f(p * 0.35, t), 4, 2.0, 0.5),
    fbmSimplex3d(vec3f(p * 0.35 + vec2f(7.3, 2.1), t), 4, 2.0, 0.5),
  );
  let q = p + warp * 0.9;
  let cell = voronoi2d(q);

  let membrane = 1.0 - smoothstep(0.0, 0.07, cell.f2 - cell.f1);
  let nucleus = 1.0 - smoothstep(0.12, 0.2, cell.f1);
  let grain = fbmSimplex3d(vec3f(q * 3.0, t * 2.0), 3, 2.0, 0.5) * 0.5 + 0.5;

  // Dark base, faint eosin-pink cytoplasm, hematoxylin-purple nuclei, teal highlights.
  let base = vec3f(0.035, 0.03, 0.07);
  let cytoplasm = vec3f(0.22, 0.09, 0.2) * (0.35 + 0.4 * grain);
  let membraneColor = vec3f(0.75, 0.35, 0.55);
  let nucleusColor = vec3f(0.33, 0.25, 0.75);
  let accent = vec3f(0.18, 0.72, 0.66);

  var color = base + cytoplasm;
  color = mix(color, membraneColor, membrane * 0.45);
  color = mix(color, nucleusColor, nucleus * 0.55);

  // Soft teal glow that follows the finger or mouse.
  let pointer = vec2f((params.pointer.x - 0.5) * aspect, params.pointer.y - 0.5) * density;
  let glow = exp(-dot(p - pointer, p - pointer) * 0.35);
  color += accent * glow * (0.12 + membrane * 0.5);

  // Vignette keeps the edges dark so the text stays readable.
  let vignette = smoothstep(1.25, 0.2, length((uv - 0.5) * vec2f(1.2, 1.0)));
  return vec4f(color * (0.45 + 0.55 * vignette), 1.0);
}

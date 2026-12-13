import { wgslVitePlugin } from "@vgpu/wgsl/loader-vite";

// base "./" makes the built files work from any GitHub Pages sub-path.
export default { base: "./", plugins: [wgslVitePlugin()] };

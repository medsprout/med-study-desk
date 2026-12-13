# MedSprout Study Hub

A landing page that links to my study sites, with a live "tissue under the microscope" background drawn on the GPU with [vgpu](https://github.com/vercel-labs/vgpu) (WebGPU). Browsers without WebGPU show a still image instead.

- The files in this `hub/` folder are the built site that GitHub Pages serves.
- `source/` holds the code: the shader is `source/src/tissue.wgsl`, the page is `source/index.html`.

To change it: `cd source && npm install && npm run dev`, edit, then `npm run build` and copy `source/dist/*` into this `hub/` folder.

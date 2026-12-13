import { clock, effect, frameLoop, init, surface } from "vgpu";
import tissueShader from "./tissue.wgsl";

const canvas = document.querySelector("#bg");

async function start() {
  // Phones and browsers without WebGPU keep the still image set in CSS.
  if (!("gpu" in navigator)) return;

  const gpu = await init();
  const view = surface(gpu, canvas, { dpr: [1, 1.5] });

  const pointer = [0.5, 0.35];
  const tissue = effect(gpu, tissueShader, {
    set: { params: { time: 0, texel: view.texelSize, pointer } },
  });
  view.onResize(() => tissue.set({ params: { texel: view.texelSize } }));

  // The glow follows the mouse or finger, easing toward it each frame.
  const goal = [...pointer];
  addEventListener("pointermove", (event) => {
    goal[0] = event.clientX / innerWidth;
    goal[1] = event.clientY / innerHeight;
  });

  // Respect "reduce motion": draw one still frame instead of animating.
  const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const time = clock(gpu);
  const loop = frameLoop(gpu, (frame) => {
    pointer[0] += (goal[0] - pointer[0]) * 0.06;
    pointer[1] += (goal[1] - pointer[1]) * 0.06;
    tissue.set({ params: { time: still ? 20 : 20 + time.time, pointer } });
    frame.pass(view, tissue);
    if (still) loop.stop();
  });

  document.body.classList.add("gpu-on");
}

start().catch((error) => console.warn("WebGPU background unavailable:", error));

// First launch: no window. The app dims and blurs the real desktop, then floats its mark as a line of light in glass.
{
const $ = id => document.getElementById(id), root = $('intro'), canvas = $('metal'), reduce = matchMedia('(prefers-reduced-motion: reduce)');
const M = 220, R = 28, CAP = 9, RINGS = M + CAP * 2, LOOP = 14;
let T, renderer, scene, camera, tube, geo, clock = 0, last = 0, on = false, loading, S = [];
const smooth = x => { x = Math.min(1, Math.max(0, x)); return x * x * (3 - 2 * x); };
// Evenly spaced points on the mark, with depth so the line passes over itself.
function curve() {
  const p = document.createElementNS('http://www.w3.org/2000/svg', 'path'); p.setAttribute('d', Mark.REST); const L = p.getTotalLength(), n = 400;
  S = Array.from({ length: n + 1 }, (_, i) => { const u = i / n, q = p.getPointAtLength(L * u); return [(q.x - 50) / 21, (53 - q.y) / 21, .42 * Math.sin((u - .5) * Math.PI * 2.1)]; });
}
const at = u => { const f = Math.min(1, Math.max(0, u)) * (S.length - 1), i = Math.min(S.length - 2, f | 0), k = f - i, a = S[i], b = S[i + 1]; return [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]; };
function shape(tail, head, t) {
  const pos = geo.attributes.position.array, nor = geo.attributes.normal.array, al = geo.attributes.along.array, len = 9, r = .148, cap = r / len; let o = 0;
  const span = Math.max(head - tail, cap * 2.02);
  for (let i = 0; i < RINGS; i++) {
    let u, k = 1, lean = 0;
    if (i < CAP) { const a = i / CAP * Math.PI / 2; u = tail + cap * (1 - Math.cos(a)); k = Math.sin(a); lean = -Math.cos(a); }
    else if (i >= CAP + M) { const a = (RINGS - 1 - i) / CAP * Math.PI / 2; u = tail + span - cap * (1 - Math.cos(a)); k = Math.sin(a); lean = Math.cos(a); }
    else u = tail + cap + (span - 2 * cap) * (i - CAP) / (M - 1);
    const p = at(u), a = at(u - .004), b = at(u + .004); let x = b[0] - a[0], y = b[1] - a[1], z = b[2] - a[2]; const l = Math.hypot(x, y, z) || 1; x /= l; y /= l; z /= l;
    const q = Math.hypot(x, y) || 1, nx = y / q, ny = -x / q, bx = -z * ny, by = z * nx, bz = x * ny - y * nx; // frame across the line
    const wob = Math.sin(t * .9 - u * 5) * .03, rr = r;
    for (let j = 0; j <= R; j++) {
      const c = Math.cos(j / R * Math.PI * 2), s = Math.sin(j / R * Math.PI * 2), X = nx * c + bx * s, Y = ny * c + by * s, Z = bz * s;
      pos[o] = p[0] + X * rr * k; pos[o + 1] = p[1] + wob + Y * rr * k; pos[o + 2] = p[2] + Z * rr * k;
      nor[o] = X * k + x * lean; nor[o + 1] = Y * k + y * lean; nor[o + 2] = Z * k + z * lean; al[o / 3] = u; o += 3;
    }
  }
  geo.attributes.position.needsUpdate = geo.attributes.normal.needsUpdate = geo.attributes.along.needsUpdate = true;
}
async function load() {
  T = await import('https://cdn.jsdelivr.net/npm/three@0.160.0/build/three.module.min.js');
  renderer = new T.WebGLRenderer({ canvas, alpha: true, antialias: true, powerPreference: 'low-power' });
  scene = new T.Scene; camera = new T.PerspectiveCamera(30, 1, .1, 50); camera.position.z = 11;
  geo = new T.BufferGeometry; const count = RINGS * (R + 1), idx = [];
  geo.setAttribute('position', new T.BufferAttribute(new Float32Array(count * 3), 3)); geo.setAttribute('along', new T.BufferAttribute(new Float32Array(count), 1)); geo.setAttribute('normal', new T.BufferAttribute(new Float32Array(count * 3), 3));
  for (let i = 0; i < RINGS - 1; i++) for (let j = 0; j < R; j++) { const a = i * (R + 1) + j, b = a + R + 1; idx.push(a, a + 1, b, b, a + 1, b + 1); }
  geo.setIndex(idx); curve();
  // A line of light in soft glass, in the same colors as the flat mark.
  tube = new T.Mesh(geo, new T.ShaderMaterial({ transparent: true, uniforms: { flow: { value: 0 } },
    vertexShader: 'attribute float along;varying float u;varying vec3 n,v;void main(){u=along;vec4 p=modelViewMatrix*vec4(position,1.);n=normalMatrix*normal;v=-p.xyz;gl_Position=projectionMatrix*p;}',
    fragmentShader: `varying float u;varying vec3 n,v;uniform float flow;
vec3 tint(float x){vec3 a=vec3(1.,.50,.39),b=vec3(1.,.97,.95),c=vec3(.45,.93,.72);return x<.46?mix(a,b,smoothstep(0.,.46,x)):mix(b,c,smoothstep(.46,1.,x));}
void main(){
  vec3 N=normalize(n),V=normalize(v);float f=clamp(dot(N,V),0.,1.),edge=pow(1.-f,2.4);
  vec3 c=tint(u);
  vec3 col=mix(c,vec3(1.),.42*pow(f,3.));                           // bright core: it gives light, it has no shadow side
  col=mix(col,c*mix(vec3(1.),c,.8)*.80,edge*.9);                    // richer color at the rim, so it stays clear where it crosses
  col+=.10*pow(max(dot(N,normalize(vec3(-.3,.85,.5))),0.),6.);
  float w=u-flow;col+=.30*c*exp(-w*w*60.);                          // one slow pulse travels along
  gl_FragColor=vec4(min(col,1.),1.);
}` })); tube.frustumCulled = false; scene.add(tube);
  fit(); root.classList.add('metal');
}
function fit() { if (!renderer) return; const b = canvas.getBoundingClientRect(), w = canvas.offsetWidth, h = canvas.offsetHeight; if (!w || !b.width) return; renderer.setPixelRatio(Math.min(2, devicePixelRatio)); renderer.setSize(w, h, false); camera.aspect = w / h; camera.position.z = w / h < 1.2 ? 14 : 11; camera.updateProjectionMatrix(); }
function render(t) {
  if (!renderer) return; const c = t % LOOP;
  // It is written in, stays, runs out at the tick, and is written in again.
  shape(smooth((c - 11.6) / 2), smooth(c / 2.6), t);
  tube.visible = c > .03 && c < 13.55; tube.material.uniforms.flow.value = ((t / 3.5) % 1) * 1.8 - .4;
  tube.rotation.y = Math.sin(t * Math.PI * 2 / LOOP) * .5; tube.rotation.x = Math.cos(t * Math.PI * 2 / LOOP) * .16;
  renderer.render(scene, camera);
}
function frame(now) { if (!on) return; requestAnimationFrame(frame); const dt = Math.min(.05, (now - last) / 1000); last = now; if (document.hidden || reduce.matches || fx.calm) return; clock += dt; render(clock); }
const Intro = {
  start() {
    if (on) return; on = true; clock = 0; canvas.style.cssText = ''; root.classList.remove('leave'); root.hidden = false; void root.offsetWidth; root.classList.add('on');
    loading ||= load().catch(() => { root.classList.add('flat'); new Mark($('flatmark'), 'rest', { width: 6 }); });
    loading.then(() => { fit(); if (reduce.matches || fx.calm) render(4); clock = 0; }); last = performance.now(); requestAnimationFrame(frame);
  },
  stop() { on = false; root.classList.remove('on', 'leave'); root.hidden = true; },
  // The mark shrinks into the notch, and the desktop comes back.
  leave() { return new Promise(done => { if (!on) return done(); const b = canvas.getBoundingClientRect(), n = fx.notch(); root.classList.add('leave'); canvas.style.transform = `translate(${n.x - b.x - b.width / 2}px,${n.y - b.y - b.height / 2}px) scale(.05)`; setTimeout(() => { Intro.stop(); done(); }, reduce.matches ? 0 : 950); }); },
  render, at: t => { on = false; render(t); }, ready: () => loading,
};
addEventListener('resize', fit);
globalThis.Intro = Intro;
}

// epiphany's live figures on the web: the <ep-live> element that the package's `live` primitive
// writes in HTML export, and the registry pages use to supply the widget behind each one.
//
//   import { register, lightLines } from '.../web/live.js';
//   register('solver', () => import('./solver.js'));     // loaded when the figure nears the screen
//   register('counter', { mount(stage, props, figure) { ... } });
//
// A widget is an object, or a module, with `mount(stage, props, figure)`: `stage` is an empty
// element to draw in, `props` the figure's props from the document, `figure` the <ep-live>
// element. Once it mounts, the element gets `data-ready` and its still picture is hidden.
// A standalone document carries this file inline, and also finds the registry at
// `globalThis.epiphany`, for scripts that are not modules.

/** Every registered widget, by figure name: an object with `mount`, or a function that loads one. */
const widgets = new Map();
/** Figures that came into view before their widget was registered, by name. */
const waiting = new Map();

/**
 * Supplies the widget for the figures named `name`: an object (or module) with
 * `mount(stage, props, figure)`, or a function that returns one or a promise of one (a dynamic
 * import, so a widget's code loads only when its figure nears the screen). Mounts any figure of
 * that name already waiting.
 */
export function register(name, widget) {
  widgets.set(name, widget);
  for (const figure of waiting.get(name) ?? []) start(figure, widget);
  waiting.delete(name);
}

/**
 * Lights up lines `lines` (numbers as the pseudocode shows them) of the algorithm labelled
 * `label` (`<alg:...>` in the document, without the angle brackets), and turns the light off on
 * its other lines; an empty list clears it. Lets a figure show which lines it is running.
 */
export function lightLines(label, lines) {
  document.querySelectorAll(`.ep-algorithm[data-label="${CSS.escape(label)}"] .ep-line[data-n]`).forEach((line) => {
    line.classList.toggle('ep-live-on', lines.includes(Number(line.dataset.n)));
  });
}

/** Mounts `widget` in `figure` once: loads it if it is a loader, then hides the still picture. */
async function start(figure, widget) {
  if (figure.dataset.ready !== undefined || figure.dataset.starting) return;
  figure.dataset.starting = '';
  let props = {};
  try { props = JSON.parse(figure.getAttribute('props') ?? '{}'); } catch { /* no props */ }
  const loaded = typeof widget === 'function' ? await widget() : widget;
  // A module namespace has the widget as its default export, or exports `mount` itself.
  const owner = typeof loaded.mount === 'function' ? loaded : loaded.default;
  if (typeof owner?.mount !== 'function') throw new Error(`epiphany: the widget for "${figure.getAttribute('name')}" has no mount function`);
  const stage = document.createElement('div');
  stage.className = 'ep-live-stage';
  figure.append(stage);
  owner.mount(stage, props, figure);
  figure.dataset.ready = '';
  delete figure.dataset.starting;
}

class EpLive extends HTMLElement {
  connectedCallback() {
    // A figure starts when it comes within a screen or so of the viewport, not on page load.
    const seen = new IntersectionObserver((entries) => {
      if (!entries.some((e) => e.isIntersecting)) return;
      seen.disconnect();
      const name = this.getAttribute('name');
      const widget = widgets.get(name);
      if (widget) start(this, widget);
      else waiting.set(name, [...(waiting.get(name) ?? []), this]);
    }, { rootMargin: '400px 0px' });
    seen.observe(this);
  }
}

if (!customElements.get('ep-live')) customElements.define('ep-live', EpLive);
globalThis.epiphany ??= { register, lightLines };

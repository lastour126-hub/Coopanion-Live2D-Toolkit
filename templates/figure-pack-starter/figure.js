const SVG = 'http://www.w3.org/2000/svg';

function element(doc, name, attrs = {}) {
  const node = doc.createElementNS(SVG, name);
  for (const [key, value] of Object.entries(attrs)) node.setAttribute(key, String(value));
  return node;
}

function makePlaceholderFigure() {
  let initialized = false;
  return {
    extent: [62, 56, 194, 256],
    draw(petG) {
      if (initialized) return;
      initialized = true;
      const doc = petG.ownerDocument;
      const group = element(doc, 'g', { 'data-scaffold-placeholder': 'replace-with-runtime-bridge' });
      group.append(element(doc, 'ellipse', { cx: 128, cy: 187, rx: 55, ry: 66, fill: '#8eb9ff', stroke: '#263653', 'stroke-width': 5 }));
      group.append(element(doc, 'circle', { cx: 108, cy: 174, r: 6, fill: '#263653' }));
      group.append(element(doc, 'circle', { cx: 148, cy: 174, r: 6, fill: '#263653' }));
      group.append(element(doc, 'path', { d: 'M112 201 Q128 214 144 201', fill: 'none', stroke: '#263653', 'stroke-width': 4, 'stroke-linecap': 'round' }));
      petG.append(group);
    },
  };
}

export async function createFigureBody(_base, { kit, host }) {
  // This is an importable placeholder pack, not a Live2D renderer. Replace the
  // figure drawing with a runtime adapter only after a model loads in this sandbox.
  const figure = makePlaceholderFigure();
  return kit.createBody(host, { figure });
}

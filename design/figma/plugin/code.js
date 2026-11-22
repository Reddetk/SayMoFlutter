// SayMo Design Dump — reads the open Figma file and hands JSON to ui.html.
// Works on the free plan: plugin API has no MCP quota and no REST rate limit.
// Output contract: design/figma/README.md

const VERSION = 1;

figma.showUI(__html__, { width: 360, height: 520, themeColors: true });

// ---------------------------------------------------------------- helpers

function hex(c) {
  if (!c) return null;
  const to = (v) => Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16).padStart(2, '0');
  const a = c.a === undefined ? 1 : c.a;
  const base = '#' + to(c.r) + to(c.g) + to(c.b);
  return a >= 0.999 ? base.toUpperCase() : base.toUpperCase() + to(a).toUpperCase();
}

function num(v) {
  return typeof v === 'number' ? Math.round(v * 1000) / 1000 : null;
}

function safe(fn, fallback = null) {
  try { return fn(); } catch (e) { return fallback; }
}

async function varName(id) {
  if (!id) return null;
  const v = await safe(async () => figma.variables.getVariableByIdAsync(id));
  return v ? v.name : null;
}

function paintList(paints) {
  if (!Array.isArray(paints)) return null;
  return paints.map((p) => {
    if (p.type === 'SOLID') return { type: 'SOLID', color: hex(p.color), opacity: num(p.opacity), visible: p.visible !== false };
    if (p.type && p.type.indexOf('GRADIENT') === 0) {
      return {
        type: p.type,
        stops: (p.gradientStops || []).map((s) => ({ position: num(s.position), color: hex(s.color) })),
        transform: p.gradientTransform ? p.gradientTransform.map((row) => row.map(num)) : null,
        visible: p.visible !== false,
      };
    }
    if (p.type === 'IMAGE') return { type: 'IMAGE', scaleMode: p.scaleMode, imageHash: p.imageHash, visible: p.visible !== false };
    return { type: p.type, visible: p.visible !== false };
  });
}

function effectList(effects) {
  if (!Array.isArray(effects)) return null;
  return effects.map((e) => ({
    type: e.type,
    color: e.color ? hex(e.color) : null,
    offset: e.offset ? { x: num(e.offset.x), y: num(e.offset.y) } : null,
    radius: num(e.radius),
    spread: num(e.spread),
    visible: e.visible !== false,
  }));
}

function layoutGrids(grids) {
  if (!Array.isArray(grids)) return null;
  return grids.map((g) => ({
    pattern: g.pattern,
    sectionSize: num(g.sectionSize),
    count: g.count,
    gutterSize: num(g.gutterSize),
    offset: num(g.offset),
    alignment: g.alignment,
    color: g.color ? hex(g.color) : null,
  }));
}

async function nodeJson(node, depth, opts) {
  if (depth > opts.maxDepth) return { id: node.id, name: node.name, type: node.type, truncated: true };

  const out = {
    id: node.id,
    name: node.name,
    type: node.type,
  };

  if ('absoluteBoundingBox' in node && node.absoluteBoundingBox) {
    const b = node.absoluteBoundingBox;
    out.x = num(b.x); out.y = num(b.y); out.w = num(b.width); out.h = num(b.height);
  }
  if ('layoutMode' in node && node.layoutMode && node.layoutMode !== 'NONE') {
    out.layout = {
      mode: node.layoutMode,
      wrap: node.layoutWrap,
      gap: num(node.itemSpacing),
      counterGap: num(node.counterAxisSpacing),
      padding: [num(node.paddingTop), num(node.paddingRight), num(node.paddingBottom), num(node.paddingLeft)],
      primary: node.primaryAxisAlignItems,
      counter: node.counterAxisAlignItems,
      sizingH: node.layoutSizingHorizontal,
      sizingV: node.layoutSizingVertical,
      grids: layoutGrids(node.layoutGrids),
    };
  }
  if ('constraints' in node && node.constraints) out.constraints = { h: node.constraints.horizontal, v: node.constraints.vertical };
  if ('clipsContent' in node) out.clips = node.clipsContent;
  if ('opacity' in node && node.opacity !== 1) out.opacity = num(node.opacity);
  if ('visible' in node && node.visible === false) out.hidden = true;
  if ('fills' in node) out.fills = paintList(node.fills);
  if ('strokes' in node) out.strokes = paintList(node.strokes);
  if ('strokeWeight' in node && node.strokeWeight !== figma.mixed) out.strokeWeight = num(node.strokeWeight);
  if ('strokeAlign' in node) out.strokeAlign = node.strokeAlign;
  if ('cornerRadius' in node && node.cornerRadius !== figma.mixed) out.radius = num(node.cornerRadius);
  if ('rectangleCornerRadii' in node && node.rectangleCornerRadii) out.radii = node.rectangleCornerRadii.map(num);
  if ('effects' in node) out.effects = effectList(node.effects);
  if ('blendMode' in node && node.blendMode !== 'PASS_THROUGH') out.blendMode = node.blendMode;

  if (node.type === 'TEXT') {
    out.text = {
      characters: node.characters,
      fontSize: num(node.fontSize),
      fontName: node.fontName === figma.mixed ? 'MIXED' : node.fontName,
      lineHeight: node.lineHeight === figma.mixed ? null : node.lineHeight,
      letterSpacing: node.letterSpacing === figma.mixed ? null : node.letterSpacing,
      align: node.textAlignHorizontal,
      autoResize: node.textAutoResize,
      styleId: node.textStyleId || null,
    };
  }

  if (node.type === 'INSTANCE') {
    // componentId is gone in current builds; mainComponent is the reliable one.
    const main = await safe(async () => node.getMainComponentAsync());
    out.componentId = (main && main.id) || node.componentId || null;
    out.mainComponentName = main ? main.name : null;
    out.mainSetName = main && main.parent && main.parent.type === 'COMPONENT_SET' ? main.parent.name : null;
    out.props = safe(() => node.componentProperties, {});
    out.overrides = safe(() => node.overrides, []);
  }
  if (node.type === 'COMPONENT' || node.type === 'COMPONENT_SET') {
    out.componentSetId = node.type === 'COMPONENT' ? node.parent && node.parent.type === 'COMPONENT_SET' ? node.parent.id : null : null;
    if (node.type === 'COMPONENT_SET') out.variants = safe(() => node.componentPropertyDefinitions, {});
  }

  // Variable bindings: property -> variable name (raw ids are useless downstream).
  const binds = safe(() => node.boundVariables, null);
  if (binds && Object.keys(binds).length) {
    out.bindings = {};
    for (const key of Object.keys(binds)) {
      const val = binds[key];
      if (Array.isArray(val)) {
        const names = [];
        for (const v of val) names.push(await varName(v && v.id));
        out.bindings[key] = names;
      } else if (val && val.id) {
        out.bindings[key] = await varName(val.id);
      }
    }
  }
  if (typeof node.fillStyleId === 'string' && node.fillStyleId) {
    out.fillStyle = await safe(async () => (await figma.getStyleByIdAsync(node.fillStyleId)).name);
  }
  if (typeof node.strokeStyleId === 'string' && node.strokeStyleId) {
    out.strokeStyle = await safe(async () => (await figma.getStyleByIdAsync(node.strokeStyleId)).name);
  }
  if (typeof node.effectStyleId === 'string' && node.effectStyleId) {
    out.effectStyle = await safe(async () => (await figma.getStyleByIdAsync(node.effectStyleId)).name);
  }

  if (opts.withChildren && 'children' in node && node.children.length) {
    out.children = [];
    for (const child of node.children) out.children.push(await nodeJson(child, depth + 1, opts));
  }
  return out;
}

// ---------------------------------------------------------------- export parts

async function exportGlobals() {
  const collections = await figma.variables.getLocalVariableCollectionsAsync();
  const variables = await figma.variables.getLocalVariablesAsync();

  const colById = {};
  for (const c of collections) colById[c.id] = c;

  const vars = [];
  for (const v of variables) {
    const values = {};
    for (const modeId of Object.keys(v.valuesByMode)) {
      const raw = v.valuesByMode[modeId];
      if (raw && raw.type === 'VARIABLE_ALIAS') {
        const target = await safe(() => figma.variables.getVariableByIdAsync(raw.id));
        values[modeId] = { alias: target ? target.name : raw.id };
      } else if (raw && raw.r !== undefined) {
        values[modeId] = { color: hex(raw) };
      } else {
        values[modeId] = { value: raw };
      }
    }
    const col = colById[v.variableCollectionId];
    vars.push({
      id: v.id,
      name: v.name,
      type: v.resolvedType,
      collection: col ? col.name : null,
      scopes: safe(() => v.scopes, null),
      description: v.description || null,
      values,
    });
  }

  const styleList = async (kind, getter) => {
    const list = await getter();
    return list.map((s) => ({
      kind,
      name: s.name,
      id: s.id,
      description: s.description || null,
      consumers: safe(() => s.consumers.length, null),
      value: kind === 'TEXT'
        ? { fontName: s.fontName, fontSize: num(s.fontSize), lineHeight: s.lineHeight, letterSpacing: s.letterSpacing, textCase: s.textCase }
        : kind === 'EFFECT'
          ? effectList(s.effects)
          : kind === 'GRID'
            ? layoutGrids(s.layoutGrids)
            : paintList(s.paints),
    }));
  };

  const styles = [].concat(
    await styleList('PAINT', () => figma.getLocalPaintStylesAsync()),
    await styleList('TEXT', () => figma.getLocalTextStylesAsync()),
    await styleList('EFFECT', () => figma.getLocalEffectStylesAsync()),
    await styleList('GRID', () => figma.getLocalGridStylesAsync()),
  );

  const components = [];
  for (const page of figma.root.children) {
    const found = page.findAllWithCriteria({ types: ['COMPONENT', 'COMPONENT_SET'] });
    for (const n of found) {
      components.push({
        id: n.id,
        name: n.name,
        type: n.type,
        page: page.name,
        componentSetId: n.type === 'COMPONENT' && n.parent && n.parent.type === 'COMPONENT_SET' ? n.parent.id : null,
        variants: n.type === 'COMPONENT_SET' ? safe(() => n.componentPropertyDefinitions, {}) : null,
        w: n.width, h: n.height,
      });
    }
  }

  return {
    meta: {
      version: VERSION,
      fileKey: figma.fileKey || null,
      fileName: figma.root.name,
      exportedAt: new Date().toISOString(),
      pages: figma.root.children.map((p) => ({ id: p.id, name: p.name })),
    },
    collections: collections.map((c) => ({
      id: c.id,
      name: c.name,
      defaultModeId: c.defaultModeId,
      modes: c.modes,
      remote: c.remote,
    })),
    variables: vars,
    styles,
    components,
  };
}

async function exportPage(pageId, opts) {
  const page = figma.root.children.find((p) => p.id === pageId);
  if (!page) throw new Error('Page not found: ' + pageId);
  await page.loadAsync();

  const nodes = [];
  for (const child of page.children) nodes.push(await nodeJson(child, 0, opts));

  return {
    meta: {
      version: VERSION,
      fileKey: figma.fileKey || null,
      fileName: figma.root.name,
      pageId,
      pageName: page.name,
      exportedAt: new Date().toISOString(),
      selectionOnly: !!opts.selectionOnly,
    },
    nodes,
  };
}

async function exportSelection(opts) {
  const sel = figma.currentPage.selection;
  if (!sel.length) throw new Error('Nothing is selected');
  const nodes = [];
  for (const n of sel) nodes.push(await nodeJson(n, 0, opts));
  return {
    meta: {
      version: VERSION,
      fileKey: figma.fileKey || null,
      fileName: figma.root.name,
      pageId: figma.currentPage.id,
      pageName: figma.currentPage.name,
      exportedAt: new Date().toISOString(),
      selectionOnly: true,
    },
    nodes,
  };
}

// ---------------------------------------------------------------- messages

figma.ui.onmessage = async (msg) => {
  try {
    if (msg.type === 'list') {
      await figma.loadAllPagesAsync();
      figma.ui.postMessage({
        type: 'pages',
        pages: figma.root.children.map((p) => ({ id: p.id, name: p.name, current: p.id === figma.currentPage.id })),
        fileKey: figma.fileKey || null,
        fileName: figma.root.name,
      });
      return;
    }

    if (msg.type === 'export') {
      await figma.loadAllPagesAsync();
      const opts = { withChildren: msg.depth !== 'outline', maxDepth: msg.depth === 'deep' ? 40 : 8 };
      let payload;
      let filename;
      if (msg.target === 'globals') {
        payload = await exportGlobals();
        filename = 'saymo.globals.json';
      } else if (msg.target === 'selection') {
        payload = await exportSelection(opts);
        filename = 'saymo.selection.json';
      } else {
        payload = await exportPage(msg.pageId, opts);
        filename = 'saymo.page-' + (payload.meta.pageName || 'page').replace(/[^a-zA-Z0-9._-]+/g, '-').toLowerCase() + '.json';
      }
      figma.ui.postMessage({ type: 'file', filename, json: JSON.stringify(payload) });
      return;
    }

    if (msg.type === 'close') figma.closePlugin();
  } catch (e) {
    figma.ui.postMessage({ type: 'error', message: String((e && e.message) || e) });
  }
};

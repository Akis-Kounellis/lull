/* Lull web prototype runtime.
   Runs the design canvas screens (design/canvas/*.dc.html) in a plain browser:
   {{value}} holes, sc-if, sc-for, event holes, links between screens, and the
   component lifecycle (componentDidMount, setState, componentWillUnmount). */
(function () {
  'use strict';
  const SCREENS = JSON.parse(document.getElementById('screens-data').textContent);
  const HOLE = /\{\{\s*([^}]+?)\s*\}\}/g;
  const ONLY_HOLE = /^\{\{\s*([^}]+?)\s*\}\}$/;

  class DCLogic {
    constructor(props) { this.props = props; this.state = undefined; this.__host = null; }
    setState(patch) {
      this.state = Object.assign({}, this.state || {}, typeof patch === 'function' ? patch(this.state || {}) : patch);
      if (this.__host) this.__host.schedule();
    }
  }

  function lookup(expr, scope) {
    expr = expr.trim();
    if (expr === 'true') return true;
    if (expr === 'false') return false;
    if (/^-?\d+(\.\d+)?$/.test(expr)) return Number(expr);
    const parts = expr.split('.');
    let v = scope;
    for (const p of parts) { if (v == null) return undefined; v = v[p]; }
    return v;
  }
  const fill = (text, scope) => text.replace(HOLE, (_, e) => { const v = lookup(e, scope); return v == null ? '' : String(v); });

  // Build fresh nodes from a template node, resolving holes against scope.
  function build(tpl, scope, out) {
    if (tpl.nodeType === 3) { out.push(document.createTextNode(fill(tpl.nodeValue, scope))); return; }
    if (tpl.nodeType !== 1) return;
    const tag = tpl.localName;
    if (tag === 'sc-if') {
      if (lookup((tpl.getAttribute('value') || '').replace(/^\{\{|\}\}$/g, ''), scope)) for (const c of tpl.childNodes) build(c, scope, out);
      return;
    }
    if (tag === 'sc-for') {
      const list = lookup((tpl.getAttribute('list') || '').replace(/^\{\{|\}\}$/g, ''), scope) || [];
      const as = tpl.getAttribute('as') || 'item';
      list.forEach((item, i) => { const s = Object.create(scope); s[as] = item; s.index = i; for (const c of tpl.childNodes) build(c, s, out); });
      return;
    }
    const el = tpl.cloneNode(false);
    el.__on = {};
    for (const a of Array.from(tpl.attributes)) {
      if (a.name.startsWith('hint-')) { el.removeAttribute(a.name); continue; }
      const only = a.value.match(ONLY_HOLE);
      if (a.name.startsWith('on') && only) { el.removeAttribute(a.name); const fn = lookup(only[1], scope); if (typeof fn === 'function') el.__on[a.name.slice(2)] = fn; continue; }
      if (a.value.indexOf('{{') !== -1) el.setAttribute(a.name, fill(a.value, scope));
    }
    const kids = [];
    for (const c of tpl.childNodes) build(c, scope, kids);
    for (const k of kids) el.appendChild(k);
    out.push(el);
  }

  function wire(el) {
    if (el.nodeType !== 1) return;
    if (!el.__wired) {
      el.__wired = {};
    }
    for (const type of Object.keys(el.__on || {})) {
      if (!el.__wired[type]) { el.__wired[type] = true; el.addEventListener(type, (e) => { const f = el.__on && el.__on[type]; if (f) f(e); }, type === 'wheel' ? { passive: true } : false); }
    }
    for (const c of el.childNodes) wire(c);
  }

  // Patch live DOM so running CSS animations are not restarted on each update.
  function morph(live, next) {
    if (live.nodeType !== next.nodeType || live.nodeName !== next.nodeName) { live.replaceWith(next); wire(next); return next; }
    if (live.nodeType === 3) { if (live.nodeValue !== next.nodeValue) live.nodeValue = next.nodeValue; return live; }
    for (const a of Array.from(live.attributes)) if (!next.hasAttribute(a.name)) live.removeAttribute(a.name);
    for (const a of Array.from(next.attributes)) if (live.getAttribute(a.name) !== a.value) live.setAttribute(a.name, a.value);
    live.__on = next.__on; wire(live);
    morphChildren(live, Array.from(next.childNodes));
    return live;
  }
  function morphChildren(parent, nextKids) {
    const liveKids = Array.from(parent.childNodes);
    nextKids.forEach((n, i) => { if (liveKids[i]) morph(liveKids[i], n); else { parent.appendChild(n); wire(n); } });
    for (let i = nextKids.length; i < liveKids.length; i++) liveKids[i].remove();
  }

  function parseScreen(src) {
    const doc = new DOMParser().parseFromString(src, 'text/html');
    const xdc = doc.querySelector('x-dc');
    const helmet = xdc.querySelector('helmet');
    const css = helmet ? Array.from(helmet.querySelectorAll('style')).map((s) => s.textContent).join('\n') : '';
    if (helmet) helmet.remove();
    const scriptEl = doc.querySelector('script[data-dc-script]');
    let props = {};
    try { props = JSON.parse(scriptEl.getAttribute('data-props') || '{}'); } catch (e) { props = {}; }
    const defaults = {};
    for (const [k, v] of Object.entries(props)) if (!k.startsWith('$') && v && 'default' in v) defaults[k] = v.default;
    const Component = new Function('DCLogic', scriptEl.textContent + '\n;return Component;')(DCLogic);
    const title = (doc.querySelector('title') || {}).textContent || '';
    return { css, template: xdc, Component, defaults, title };
  }

  const cache = {};
  const getScreen = (name) => cache[name] || (cache[name] = parseScreen(SCREENS[name]));

  class Host {
    constructor(mount, onNavigate) {
      this.mount = mount; this.onNavigate = onNavigate;
      this.root = mount.attachShadow({ mode: 'open' });
      this.root.addEventListener('click', (e) => {
        const a = e.composedPath().find((n) => n.tagName === 'A' && n.getAttribute('href'));
        if (!a) return;
        const href = a.getAttribute('href');
        if (/\.dc\.html$/.test(href)) { e.preventDefault(); this.onNavigate(href); }
      });
      this.pending = false;
    }
    show(name) {
      if (this.comp && this.comp.componentWillUnmount) this.comp.componentWillUnmount();
      const sc = getScreen(name);
      this.screen = sc;
      this.comp = new sc.Component(Object.assign({}, sc.defaults));
      this.comp.__host = this;
      this.root.innerHTML = '';
      const style = document.createElement('style');
      style.textContent = ':host{display:block;width:416px;height:496px;overflow:hidden}\n' + sc.css;
      this.root.appendChild(style);
      this.body = document.createElement('div');
      this.root.appendChild(this.body);
      this.render(true);
      if (this.comp.componentDidMount) this.comp.componentDidMount();
      const first = this.body.querySelector('h1, [role="img"], p');
      return sc.title;
    }
    schedule() { if (this.pending) return; this.pending = true; requestAnimationFrame(() => { this.pending = false; this.render(false); }); }
    render(fresh) {
      const vals = this.comp.renderVals ? this.comp.renderVals() : {};
      const out = [];
      for (const c of this.screen.template.childNodes) build(c, vals, out);
      const kids = out.filter((n) => !(n.nodeType === 3 && !n.nodeValue.trim()));
      if (fresh) { this.body.replaceChildren(...kids); kids.forEach(wire); }
      else morphChildren(this.body, kids);
    }
  }

  window.LullPrototype = { Host, screens: Object.keys(SCREENS) };
})();

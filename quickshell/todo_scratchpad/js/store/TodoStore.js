function normalizeArray(arr) {
  if (!Array.isArray(arr)) return [];
  const out = [];
  for (let i = 0; i < arr.length; i++) {
    const it = arr[i] || {};
    const text = String(it.text ?? "").trim();
    if (!text.length) continue;
    out.push({ text, done: !!it.done });
  }
  return out;
}

function loadFromArray(model, arr) {
  model.clear();
  const normalized = normalizeArray(arr);
  for (let i = 0; i < normalized.length; i++) model.append(normalized[i]);
}

function toArray(model) {
  const out = [];
  for (let i = 0; i < model.count; i++) {
    const it = model.get(i);
    out.push({ text: String(it.text ?? ""), done: !!it.done });
  }
  return out;
}

function add(model, text) {
  const t = String(text ?? "").trim();
  if (!t.length) return false;
  model.append({ text: t, done: false });
  return true;
}

function remove(model, index) {
  if (index < 0 || index >= model.count) return false;
  model.remove(index);
  return true;
}

function setDone(model, index, done) {
  if (index < 0 || index >= model.count) return false;
  model.setProperty(index, "done", !!done);
  return true;
}

function move(model, from, to) {
  if (from < 0 || from >= model.count) return false;
  const clampedTo = Math.max(0, Math.min(model.count - 1, to));
  if (from === clampedTo) return false;
  model.move(from, clampedTo, 1);
  return true;
}

function clearDone(model) {
  let changed = false;
  for (let i = model.count - 1; i >= 0; i--) {
    if (model.get(i).done) { model.remove(i); changed = true; }
  }
  return changed;
}

function clearAll(model) {
  if (model.count === 0) return false;
  model.clear();
  return true;
}


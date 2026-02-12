function readJson(settings, key, defaultValue) {
  const raw = settings.value(key, "");
  if (raw === "" || raw === null || raw === undefined) return defaultValue;
  try {
    const parsed = JSON.parse(raw);
    return (parsed === null || parsed === undefined) ? defaultValue : parsed;
  } catch (_) {
    return defaultValue;
  }
}

function writeJson(settings, key, value) {
  settings.setValue(key, JSON.stringify(value));
  settings.sync();
}


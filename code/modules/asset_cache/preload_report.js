/////////////////////////////////////////////////////////////////////////
// Created by Lira for Rogue Star December 2026: Asset Preload Logging //
/////////////////////////////////////////////////////////////////////////

'use strict';

const manifestId = document.currentScript.dataset.manifest;
const reportJob = document.currentScript.dataset.job;
const referencesReady = document.currentScript.dataset.references === '1';
const recheck = document.currentScript.dataset.recheck === '1';
const storageKey = 'rogue-star.asset-preload.v1';
const shifts = [7, 12, 17, 22, 5, 9, 14, 20, 4, 11, 16, 23, 6, 10, 15, 21];
const constants = Array.from({ length: 64 }, (_, i) =>
  Math.floor(Math.abs(Math.sin(i + 1)) * 0x100000000));

function md5(buffer) {
  const size = buffer.byteLength;
  const bytes = new Uint8Array(Math.ceil((size + 9) / 64) * 64);
  bytes.set(new Uint8Array(buffer));
  bytes[size] = 0x80;
  const data = new DataView(bytes.buffer);
  data.setUint32(bytes.length - 8, size * 8, true);
  data.setUint32(bytes.length - 4, Math.floor(size / 0x20000000), true);
  const state = [0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476];
  for (let offset = 0; offset < bytes.length; offset += 64) {
    let [a, b, c, d] = state;
    for (let i = 0; i < 64; i++) {
      let mix, word;
      if (i < 16) {
        mix = (b & c) | (~b & d);
        word = i;
      } else if (i < 32) {
        mix = (d & b) | (~d & c);
        word = (5 * i + 1) % 16;
      } else if (i < 48) {
        mix = b ^ c ^ d;
        word = (3 * i + 5) % 16;
      } else {
        mix = c ^ (b | ~d);
        word = (7 * i) % 16;
      }
      const sum = (a + mix + constants[i] + data.getUint32(offset + word * 4, true)) | 0;
      const shift = shifts[(i >>> 4) * 4 + i % 4];
      a = d;
      d = c;
      c = b;
      b = (b + ((sum << shift) | (sum >>> (32 - shift)))) | 0;
    }
    state[0] = (state[0] + a) | 0;
    state[1] = (state[1] + b) | 0;
    state[2] = (state[2] + c) | 0;
    state[3] = (state[3] + d) | 0;
  }
  return state.map(word => [0, 8, 16, 24].map(shift =>
    ((word >>> shift) & 255).toString(16).padStart(2, '0')).join('')).join('');
}

function requestManifest() {
  return new Promise(resolve => {
    window.receivePreloadManifest = (job, id, entriesJson) => {
      if (job === reportJob && id === manifestId) {
        delete window.receivePreloadManifest;
        resolve(entriesJson);
      }
    };
    report('manifest');
  });
}

function readFile(name) {
  return new Promise((resolve, reject) => {
    const request = new XMLHttpRequest();
    request.open('GET', encodeURIComponent(name), true);
    request.responseType = 'arraybuffer';
    request.onload = () => request.status === 200 && request.response !== null
      ? resolve(request.response) : reject();
    request.onerror = request.ontimeout = reject;
    request.timeout = 10000;
    request.send();
  });
}

function report(baseline, changes = [], { checked, history } = {}) {
  window.location.href = 'byond://?asset_preload_report=' + reportJob
    + '&manifest=' + manifestId + '&baseline=' + baseline + '&changes=' + changes.filter(Boolean).join(',')
    + (checked ? '&checked=' + checked : '') + (history ? '&history=' + history : '');
}

function loadHistory() {
  const stores = [];
  let prior = null;
  let revision = 0;
  for (const name of ['domainStorage', 'serverStorage']) {
    try {
      const storage = window[name];
      if (!storage || stores.includes(storage)) continue;
      const raw = storage.getItem(storageKey);
      stores.push(storage);
      const saved = JSON.parse(raw);
      if (!saved || !saved.versions || typeof saved.versions !== 'object' || Array.isArray(saved.versions)) continue;
      const version = Number.isSafeInteger(saved.revision) ? saved.revision : 0;
      if (!prior || version > revision) {
        prior = saved;
        revision = version;
      }
    } catch (error) {}
  }
  return { stores, prior, revision };
}

function saveHistory(verified, complete) {
  const { stores, prior, revision } = loadHistory();
  if (!stores.length) return 'unavailable';
  const versions = Object.assign(Object.create(null), prior && prior.versions, verified);
  const record = JSON.stringify({ complete, versions, revision: revision + 1 });
  for (const [index, storage] of stores.entries()) {
    try {
      storage.setItem(storageKey, record);
      return index ? 'fallback' : '';
    } catch (error) {}
  }
  return 'write_failed';
}

function reusableIconDigest(version, source) {
  if (!recheck && Array.isArray(version) && version[0] === source
      && typeof version[1] === 'string' && /^[0-9a-f]{32}$/.test(version[1])) {
    return version[1];
  }
  return null;
}

async function verify() {
  const { prior } = loadHistory();
  if (!recheck && prior && prior.complete === manifestId) {
    report('history_match');
    return;
  }

  const entries = JSON.parse(await requestManifest());
  const previous = Object.assign(Object.create(null), prior && prior.versions);
  if (!referencesReady) {
    const requested = [];
    entries.forEach(([name, hash, reference], index) => {
      if (reference && !reusableIconDigest(previous[name], hash)) requested.push('r' + (index + 1));
    });
    if (requested.length) {
      report('references', requested);
      return;
    }
  }
  const verified = Object.create(null);
  const changes = [];
  let next = 0;
  let checked = 0;
  let lastReported = 0;
  let failed = false;

  function reportProgress() {
    if (checked === lastReported || checked === entries.length) return;
    const results = changes.map((change, index) => change.startsWith('f') ? change : 's' + (index + 1));
    report('progress', results, { checked });
    lastReported = checked;
  }

  async function verifyFiles() {
    while (next < entries.length) {
      const index = next++;
      const [name, expected, reference] = entries[index];
      const old = previous[name];
      try {
        const actual = md5(await readFile(name));
        let expectedBytes = expected;
        if (reference) {
          expectedBytes = reusableIconDigest(old, expected) || md5(await readFile(reference));
        }
        if (actual !== expectedBytes) throw new Error();
        verified[name] = reference ? [expected, actual] : expected;
        const oldBytes = Array.isArray(old) ? old[1] : old;
        changes[index] = prior && oldBytes !== actual ? (old ? 'u' : 'a') + (index + 1) : '';
      } catch (error) {
        failed = true;
        changes[index] = 'f' + (index + 1);
      }
      checked++;
      if (failed && !lastReported) reportProgress();
    }
  }
  const timer = window.setInterval?.(reportProgress, 10000);
  try {
    await Promise.all([verifyFiles(), verifyFiles()]);
  } finally {
    if (timer !== undefined) window.clearInterval(timer);
  }
  const history = saveHistory(verified, failed ? null : manifestId);
  report(prior ? 'known' : 'unknown', changes, { history });
}

verify().catch(() => report('unavailable'));

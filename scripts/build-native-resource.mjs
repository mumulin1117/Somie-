import { createCipheriv, randomBytes } from 'node:crypto';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { deflateRawSync } from 'node:zlib';
import { minify as minifyHTML } from 'html-minifier-terser';
import { minify as minifyJS } from 'terser';

const root = fileURLToPath(new URL('../', import.meta.url));
const sdk = path.join(root, 'js_sdk');
const outputDirectory = path.join(root, 'ios', 'Runner');
const targets = {
  somie0: { kind: 0, html: 'index.html' },
  somie1: { kind: 1, html: 'loginview.html' },
  somie2: {
    kind: 2,
    scripts: ['public/config.js', 'src/native-api.js', 'src/events.js'],
  },
};

async function compactJavaScript(source) {
  const result = await minifyJS(source, {
    compress: { passes: 3 },
    mangle: { toplevel: true },
    format: { comments: false, inline_script: true },
  });
  if (!result.code) throw new Error('JavaScript minification produced no code.');
  return result.code;
}

function localAsset(entry, source) {
  const resolved = path.resolve(path.dirname(entry), source);
  if (!resolved.startsWith(sdk + path.sep)) {
    throw new Error(`Only local SDK assets can be bundled: ${source}`);
  }
  return resolved;
}

async function inlineImage(entry, source) {
  const filename = localAsset(entry, source);
  const mime = {
    '.png': 'image/png',
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.svg': 'image/svg+xml',
    '.webp': 'image/webp',
  }[path.extname(filename).toLowerCase()];
  if (!mime) throw new Error(`Unsupported image format: ${source}`);
  return `data:${mime};base64,${(await readFile(filename)).toString('base64')}`;
}

async function bundleHTML(filename) {
  const entry = path.join(sdk, filename);
  let html = await readFile(entry, 'utf8');
  const scripts = [];

  // Move the source pages' deferred classic scripts after the body content.
  // Keeping execution after the DOM is built is essential for login.js.
  const scriptTag = /<script\b([^>]*)>([\s\S]*?)<\/script\s*>/gi;
  for (const match of html.matchAll(scriptTag)) {
    const src = /\bsrc\s*=\s*(["'])(.*?)\1/i.exec(match[1]);
    const source = src
      ? await readFile(localAsset(entry, src[2]), 'utf8')
      : match[2];
    scripts.push(source);
  }
  html = html.replace(scriptTag, '');

  const styleTags = /<link\b[^>]*\brel\s*=\s*(["'])stylesheet\1[^>]*>/gi;
  for (const match of [...html.matchAll(styleTags)]) {
    const href = /\bhref\s*=\s*(["'])(.*?)\1/i.exec(match[0]);
    if (!href) throw new Error('A stylesheet link has no href.');
    const css = await readFile(localAsset(entry, href[2]), 'utf8');
    html = html.replace(match[0], () => `<style>${css}</style>`);
  }

  const imageTag = /<img\b[^>]*>/gi;
  for (const match of [...html.matchAll(imageTag)]) {
    const src = /\bsrc\s*=\s*(["'])(.*?)\1/i.exec(match[0]);
    if (!src || /^data:/i.test(src[2])) continue;
    const dataURL = await inlineImage(entry, src[2]);
    html = html.replace(match[0], () => match[0].replace(src[0], () => `src="${dataURL}"`));
  }
  const cssImage = /url\(\s*(["']?)([^"')]+)\1\s*\)/gi;
  for (const match of [...html.matchAll(cssImage)]) {
    if (/^data:/i.test(match[2])) continue;
    const dataURL = await inlineImage(entry, match[2].trim());
    html = html.replace(match[0], () => `url("${dataURL}")`);
  }

  const code = await compactJavaScript(scripts.join('\n;\n'));
  if (!/<\/body\s*>/i.test(html)) throw new Error('The HTML entry must contain a body.');
  html = html.replace(/<\/body\s*>/i, () => `<script>${code}</script></body>`);
  return minifyHTML(html, {
    collapseWhitespace: true,
    removeComments: true,
    removeAttributeQuotes: true,
    removeRedundantAttributes: true,
    removeScriptTypeAttributes: true,
    removeStyleLinkTypeAttributes: true,
    useShortDoctype: true,
    minifyCSS: true,
    minifyJS: false,
  });
}

function pack(source, kind) {
  const plaintext = Buffer.from(source, 'utf8');
  const compressed = deflateRawSync(plaintext, { level: 9, memLevel: 9 });
  const key = randomBytes(32);
  const nonce = randomBytes(12);
  const header = Buffer.alloc(9);
  header.write('SME1', 0, 'ascii');
  header.writeUInt8(kind, 4);
  header.writeUInt32LE(plaintext.length, 5);

  const cipher = createCipheriv('aes-256-gcm', key, nonce);
  cipher.setAAD(header);
  const ciphertext = Buffer.concat([cipher.update(compressed), cipher.final()]);

  // Self-contained obfuscation: header + key + nonce + tag + encrypted DEFLATE.
  // Binary output avoids the size overhead of Base64 and JSON wrappers.
  return Buffer.concat([header, key, nonce, cipher.getAuthTag(), ciphertext]);
}

async function main() {
  const name = process.argv[2];
  const target = Object.hasOwn(targets, name) ? targets[name] : undefined;
  if (!target) throw new Error('Choose somie0, somie1, or somie2.');

  const source = target.html
    ? await bundleHTML(target.html)
    : await compactJavaScript((await Promise.all(
      target.scripts.map(file => readFile(path.join(sdk, file), 'utf8')),
    )).join('\n;\n'));

  const packed = pack(source, target.kind);
  await mkdir(outputDirectory, { recursive: true });
  await writeFile(path.join(outputDirectory, name), packed);
  console.log(`${name}: ${Buffer.byteLength(source)} bytes minified -> ${packed.length} bytes packed`);
}

main().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});

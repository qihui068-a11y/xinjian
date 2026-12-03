import { build } from 'esbuild';
import { copyFile, mkdir, readFile, writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';

const out = resolve('dist');
await mkdir(out, { recursive: true });
await build({
  entryPoints: ['src/main.js'], outfile: resolve(out, 'editor.js'), bundle: true,
  target: 'chrome110', format: 'esm', minify: true, legalComments: 'eof'
});
for (const file of ['index.html', 'lab.css']) await copyFile('src/' + file, resolve(out, file));
const lock = JSON.parse(await readFile('package-lock.json', 'utf8'));
const notices = [];
for (const [folder, pkg] of Object.entries(lock.packages)) {
  if (!folder || pkg.dev) continue;
  const license = await readFile(resolve(folder, 'LICENSE'), 'utf8');
  notices.push(folder.slice('node_modules/'.length) + ' ' + pkg.version + '\n\n' + license);
}
await writeFile(resolve(out, 'THIRD-PARTY-NOTICES.txt'), notices.join('\n\n'));

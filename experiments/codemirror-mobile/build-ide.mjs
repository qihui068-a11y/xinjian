import { build } from 'esbuild';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const lab = new URL('./', import.meta.url);
const output = new URL('../../modified/assets/www/ide-engine/', lab);
await mkdir(output, {recursive: true});
await build({
  absWorkingDir: fileURLToPath(lab), entryPoints: ['src/ide-engine.js'],
  outfile: fileURLToPath(new URL('codemirror.js', output)), bundle: true,
  target: 'chrome110', format: 'iife', minify: true, legalComments: 'eof'
});
await build({
  absWorkingDir: fileURLToPath(lab), entryPoints: ['src/source-syntax.js'],
  outfile: fileURLToPath(new URL('source-syntax.js', output)), bundle: true,
  target: 'chrome110', format: 'iife', globalName: 'SourceSyntax', minify: true, legalComments: 'eof'
});
const lock = JSON.parse(await readFile(new URL('package-lock.json', lab), 'utf8'));
const notices = await Promise.all(Object.entries(lock.packages).filter(([path, pkg]) => path && !pkg.dev).map(async ([path, pkg]) => {
  const license = await readFile(new URL(path + '/LICENSE', lab), 'utf8');
  return path.slice('node_modules/'.length) + ' ' + pkg.version + '\n\n' + license;
}));
await writeFile(new URL('NOTICE.txt', output), notices.join('\n\n'));

import { cpp } from '@codemirror/lang-cpp';
import { css } from '@codemirror/lang-css';
import { html } from '@codemirror/lang-html';
import { java } from '@codemirror/lang-java';
import { javascript } from '@codemirror/lang-javascript';
import { json } from '@codemirror/lang-json';
import { markdown } from '@codemirror/lang-markdown';
import { python } from '@codemirror/lang-python';
import { sql } from '@codemirror/lang-sql';
import { xml } from '@codemirror/lang-xml';
import { ensureSyntaxTree } from '@codemirror/language';

const modes = [
  ['text', '纯文本', '', () => []],
  ['py', 'Python', 'python pyw pyi', python],
  ['java', 'Java', '', java],
  ['js', 'JavaScript', 'mjs cjs javascript', javascript],
  ['jsx', 'JSX', '', () => javascript({jsx: true})],
  ['ts', 'TypeScript', 'mts cts', () => javascript({typescript: true})],
  ['tsx', 'TSX', '', () => javascript({jsx: true, typescript: true})],
  ['cpp', 'C / C++', 'c h cc hh cxx hxx hpp c++', cpp],
  ['html', 'HTML', 'htm', html],
  ['css', 'CSS', '', css],
  ['json', 'JSON', '', json],
  ['xml', 'XML', 'svg xhtml', xml],
  ['md', 'Markdown', 'markdown', markdown],
  ['sql', 'SQL', '', sql]
];
export const languages = modes.map(([id, label]) => ({id, label}));
const aliases = new Map(modes.flatMap(([id, , names]) =>
  [id, ...names.split(' ').filter(Boolean)].map(name => [name, id])));
const cache = new Map();

export function languageId(ext) { return aliases.get(ext) || 'text'; }

export function grammar(ext) {
  const id = languageId(ext);
  if (!cache.has(id)) cache.set(id, modes.find(mode => mode[0] === id)[3]());
  return cache.get(id);
}

const definitions = /^(?:Class(?:Declaration|Definition)|InterfaceDeclaration|EnumDeclaration|RecordDeclaration|StructSpecifier|Function(?:Declaration|Definition)|Method(?:Declaration|Definition)|ConstructorDeclaration|ATXHeading[1-6]|SetextHeading[12]|Element)$/;
const names = ['VariableDefinition', 'PropertyDefinition', 'VariableName', 'PropertyName',
  'Definition', 'Identifier', 'TypeName', 'TagName'];

export function outline(state) {
  const end = Math.min(state.doc.length, 160_000);
  const tree = ensureSyntaxTree(state, end, 35);
  if (!tree) return {items: [], partial: true};
  const items = [];
  tree.iterate({to: end, enter(ref) {
    if (items.length >= 200 || !definitions.test(ref.name)) return;
    const node = ref.node;
    let name = names.map(type => node.getChild(type)).find(Boolean);
    if (!name && ref.name === 'Element') name = node.getChild('OpenTag')?.getChild('TagName');
    if (!name && ref.name === 'FunctionDefinition') {
      name = node.getChild('FunctionDeclarator')?.getChild('Identifier');
    }
    const heading = /Heading/.test(ref.name);
    if (!name && !heading) return;
    const label = heading ? state.doc.lineAt(ref.from).text.replace(/^#+\s*/, '').trim().slice(0, 120) :
      state.sliceDoc(name.from, name.to).slice(0, 120);
    if (label) items.push({offset: ref.from, line: state.doc.lineAt(ref.from).number, label});
  }});
  return {items, partial: end < state.doc.length || items.length >= 200};
}

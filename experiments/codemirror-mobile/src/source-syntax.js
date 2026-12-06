import {parser as python} from '@lezer/python';
import {parser as javascript} from '@lezer/javascript';
import {parser as html} from '@lezer/html';
import {parser as css} from '@lezer/css';
import {parser as java} from '@lezer/java';
import {parser as cpp} from '@lezer/cpp';

const parsers = {py:python, pyw:python, python, js:javascript, mjs:javascript, cjs:javascript,
  javascript, html, htm:html, css, java, c:cpp, cc:cpp, cpp, cxx:cpp, h:cpp, hpp:cpp, hxx:cpp};
const types = new Set(['ClassDeclaration','InterfaceDeclaration','EnumDeclaration','RecordDeclaration','AnnotationTypeDeclaration']);
const optionalClose = new Set('html head body li dt dd p rt rp optgroup option colgroup thead tbody tfoot tr td th'.split(' '));
const read = (source, node) => node ? source.slice(node.from,node.to) : '';

function packageName(source, root) {
  const node = root.getChild('PackageDeclaration');
  if (!node) return '';
  const parts = [];
  const name = node.getChild('ScopedIdentifier') || node.getChild('Identifier');
  name?.cursor().iterate(cursor => {
    if (cursor.name === 'Identifier') parts.push(read(source,cursor));
  });
  return parts.join('.');
}

function declarations(source, root) {
  const result = [];
  for (let node=root.firstChild; node; node=node.nextSibling) {
    if (!types.has(node.name)) continue;
    const name = node.getChild('Definition') || node.getChild('Identifier');
    if (!name?.to || name.from === name.to) continue;
    const body = node.getChild('ClassBody') || node.getChild('EnumBody') || node.getChild('RecordBody') ||
      node.getChild('InterfaceBody');
    const main = body?.getChildren('MethodDeclaration').find(method =>
      read(source,method.getChild('Definition')) === 'main' && method.getChild('Modifiers')?.getChild('static'));
    const parameters = main?.getChild('FormalParameters');
    const parameter = parameters?.getChild('FormalParameter') || parameters?.getChild('SpreadParameter');
    result.push({name:read(source,name),from:name.from,to:name.to,public:!!node.getChild('Modifiers')?.getChild('public'),
      hasMain:!!main,parameter:read(source,parameter?.getChild('Definition'))});
  }
  return result;
}

function javaInfo(source, path, tree = java.parse(source)) {
  const entries = declarations(source,tree.topNode);
  const diagnostics = [];
  const names = new Set();
  // Java resolves Unicode escapes before tokenization. Defer ambiguous files to javac.
  if (!/\\u+[0-9a-f]{4}/i.test(source)) for (const item of entries) {
    const basename = path.split('/').pop();
    if (item.public && item.name + '.java' !== basename) diagnostics.push({...item,severity:'error',
      message:'公共顶级类型 ' + item.name + ' 应声明在 ' + item.name + '.java 中。请重命名文件或类型。'});
    if (names.has(item.name)) diagnostics.push({...item,severity:'error',message:'顶级类型 ' + item.name + ' 重复声明。'});
    names.add(item.name);
  }
  return {entries, diagnostics, packageName:packageName(source,tree.topNode)};
}

function resourcePath(path, value) {
  if (!value || /^(?:[a-z][\w+.-]*:|\/\/|[?#])/i.test(value) || value.includes('&')) return '';
  try {
    const origin = 'https://project.invalid';
    const base = origin + '/' + path.split('/').map(encodeURIComponent).join('/');
    const url = new URL(value,base);
    return url.origin === origin ? decodeURIComponent(url.pathname.slice(1)) : '';
  } catch (_) { return ''; }
}

function analyze(path, source, projectPaths) {
  const ext = path.split('.').pop().toLowerCase();
  const parser = parsers[ext];
  if (!parser || source.length > 128 * 1024) return [];
  const tree = parser.parse(source), fixes = [];
  const exists = projectPaths ? new Set(projectPaths) : null;
  const emit = (node, message, severity='error') => fixes.push({from:node.from,to:node.to,message,severity});
  // C files may use syntax outside the shared C++ grammar. Real C compilation remains authoritative.
  if (ext === 'c' || ext === 'h') return [];
  if (parser === java) fixes.push(...javaInfo(source,path,tree).diagnostics);
  tree.iterate({enter(reference) {
    if (fixes.length >= 24) return false;
    if (reference.type.isError) {
      emit(reference,parser === python ? 'SyntaxError: Python 语法不完整或无效' :
        parser === html ? 'HTML 标签、嵌套或属性结构有误' :
        parser === css ? 'CSS 选择器或声明结构有误，请检查分号和花括号' : '语法不完整或存在无法解析的标记');
      return false;
    }
    const node = reference.node;
    if (parser === css && node.name === 'Declaration' && node.lastChild?.name === ':') {
      emit(node.lastChild,'CSS 声明缺少属性值');
    }
    if (parser !== html || node.name !== 'Element') return;
    const tag = node.firstChild;
    const nameNode = tag?.getChild('TagName');
    const name = read(source,nameNode).toLowerCase();
    if (tag?.name === 'OpenTag' && name && !optionalClose.has(name) && !node.getChild('CloseTag') &&
        !node.getChildren('⚠').length) emit(nameNode,'缺少结束标签 </' + name + '>');
    if (!exists || !/^(script|link|img|audio|video|source|track|iframe)$/.test(name)) return;
    const attributes = tag.getChildren('Attribute');
    const wanted = name === 'link' ? 'href' : 'src';
    const attribute = attributes.find(item => read(source,item.getChild('AttributeName')).toLowerCase() === wanted);
    const valueNode = attribute?.getChild('AttributeValue') || attribute?.getChild('UnquotedAttributeValue');
    const target = resourcePath(path,read(source,valueNode).replace(/^(["'])(.*)\1$/s,'$2').trim());
    if (target && !exists.has(target)) emit(valueNode,'工程中找不到资源 /' + target,'warning');
  }});
  const unique = new Map();
  for (const item of fixes) {
    let {from,to} = item;
    if (from === to && (from === source.length || /\s/.test(source[from] || ''))) {
      while (from > 0 && /[ \t\r\n]/.test(source[from-1])) from--;
      if (from > 0) { to = from; from--; }
    }
    to = Math.max(from+1,to);
    const key = from + ':' + item.severity;
    if (!unique.has(key)) unique.set(key,{from,to:Math.min(to,source.length),severity:item.severity,message:item.message});
  }
  return [...unique.values()];
}

export {analyze, javaInfo};

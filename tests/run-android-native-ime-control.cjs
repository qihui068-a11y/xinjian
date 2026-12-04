'use strict';

const assert = require('node:assert/strict');
const d = require('../experiments/codemirror-mobile/android.cjs');
const pkg = 'tt.xinjian.cn.imecontrol';
const ime = 'org.fcitx.fcitx5.android/.input.FcitxInputMethodService';
const positions = {n:[756,1698],i:[811,1407],h:[648,1548],a:[108,1548],o:[917,1407],
  erase:[1003,1698],first:[82,1309],globe:[324,1848]};

async function type(...keys) {
  for (const key of keys) { d.tap(...positions[key]); await d.wait(155); }
}
function fieldText() {
  const file = '/data/local/tmp/xj-native-ime-test.xml';
  try {
    d.device('shell','uiautomator','dump',file);
    const xml = d.device('shell','cat',file);
    const node = xml.match(/<node [^>]+>/g)?.find(item => item.includes('class="android.widget.EditText"') && item.includes(pkg));
    assert.ok(node,'Native Android EditText is not visible');
    return /\btext="([^"]*)"/.exec(node)[1];
  } finally { d.device('shell','rm','-f',file); }
}
function trace() {
  const pid = d.device('shell','pidof',pkg);
  return d.device('shell','logcat','--pid='+pid,'-d','-s','XinJianImeControl:I','*:S')
    .split(/\r?\n/).filter(line => line.includes('length='));
}
async function main() {
  const original = d.device('shell','settings','get','secure','default_input_method');
  d.device('shell','ime','set',ime);
  const report=[];
  try {
    for (let round=1;round<=3;round++) {
      d.device('shell','am','force-stop',pkg);
      d.device('shell','am','start','-W','-n',pkg+'/.ImeNativeControl');
      await d.wait(750);
      d.tap(120,150);
      await d.wait(450);
      if (round===1 && process.env.XJ_IDE_FCITX_STARTS_ENGLISH) await type('globe');
      await type('n','i','h','a','o','first');
      const committed = fieldText()==='你好';
      const before = trace().length;
      await type('erase');
      const afterFirst = trace();
      const firstErased = fieldText()==='你';
      if (!firstErased) await type('erase');
      const record = {round,committed,firstErased,erased:fieldText()==='你',firstOperations:afterFirst.slice(before),trace:trace()};
      report.push(record);
      d.save('android-native-edittext-ime.json',report);
      console.log('Native EditText',JSON.stringify({...record,trace:undefined}));
      d.key(4);
    }
  } finally {
    d.device('shell','am','force-stop',pkg);
    d.device('shell','ime','set',original);
  }
}
main().catch(error => { console.error(error); process.exitCode = 1; });

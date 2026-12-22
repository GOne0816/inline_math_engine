'use strict';
const $ = id => document.getElementById(id);
const samples = [...document.querySelectorAll('[data-input]')];
const field = $('input');
const ready = typeof window.completeMath === 'function';
$('state').textContent = ready ? 'Live' : 'Offline';

function literal(value) {
  // Use a single-quoted Dart string, including when the input contains $.
  return "'" + value.replace(/[\\'$]/g, "\\$&")
    .replace(/[\x00-\x1f\x7f\u2028\u2029]/g, c => '\\u' + c.charCodeAt(0).toString(16).padStart(4, '0')) + "'";
}

function snippet(source, precision, grouping, currency, completed) {
  const el = $('code');
  el.replaceChildren();
  function token(value, kind = '') {
    const span = document.createElement('span');
    span.className = kind;
    if (kind === 'str library') {
      const split = value.indexOf('/') + 1;
      span.append(value.slice(0, split), document.createElement('wbr'), value.slice(split));
    } else {
      span.textContent = value;
    }
    el.append(span);
  }
  token('import ', 'kw');
  token("'package:inline_math_engine/inline_math_engine.dart'", 'str library');
  token(';\n\n');
  token('void ', 'kw');
  token('main() {\n  ');
  token('final ', 'kw');
  token('text = ');
  token('InlineMath', 'type');
  token('.complete(\n    ');
  token(literal(source), 'str');
  token(',\n    precision: ');
  token(String(precision), 'num');
  token(',\n    grouping: ');
  token('DigitGrouping', 'type');
  token('.' + grouping + ',\n    showCurrency: ');
  token(String(currency), 'num');
  token(',\n  );\n  print(text);\n}');
  if (completed) token('\n// ' + completed.replace(/[\r\n\u2028\u2029]/g,' '), 'comment');
}

function update() {
  const text = field.value.trimEnd();
  const source = !text || /(?:=\s*\??|\}\})$/.test(text) ? text : text + '=';
  const precision = Number($('precision').value);
  const grouping = $('grouping').value;
  const currency = $('currency').checked;
  const completed = ready ? window.completeMath(source, precision, grouping, currency) : source;
  const changed = completed !== source;
  let value = 'No calculation detected. Try 20 + 5.';
  if (changed) value = completed.slice(completed.lastIndexOf(' = ') + 3);
  else if (!ready) value = 'Engine unavailable. Reload the page to try again.';
  else if (!text) value = 'Type a calculation to begin.';
  else if (/(?:^|\s)\d{4}-\d\d?-\d\d?\s*=?$/.test(text)) value = 'Date detected. The text stays unchanged.';
  else if (/[\/÷]\s*0+(?:\.0*)?\s*=?$/.test(text)) value = 'Cannot divide by zero.';
  $('result').textContent = value;
  $('result').parentElement.parentElement.classList.toggle('empty', !changed);
  samples.forEach(b => b.setAttribute('aria-pressed', b.dataset.input === text));
  snippet(source, precision, grouping, currency, completed);
}

samples.forEach(b => b.addEventListener('click', () => {
  field.value = b.dataset.input;
  update();
}));
field.addEventListener('input', update);
for (const id of ['precision','grouping','currency']) $(id).addEventListener('change', update);
$('clear').onclick = () => {
  field.value = '';
  update();
  field.focus();
};
$('reset').onclick = () => {
  field.value = field.defaultValue;
  $('precision').value = '2';
  $('grouping').value = 'indian';
  $('currency').checked = true;
  update();
};

let toastTimer;
function notify(text) {
  window.clearTimeout(toastTimer);
  $('toast').textContent = text;
  toastTimer = window.setTimeout(() => $('toast').textContent = '', 1800);
}
document.querySelectorAll('[data-copy]').forEach(button => {
  button.addEventListener('click', async () => {
    const target = $(button.dataset.copy);
    try {
      await navigator.clipboard.writeText(target.textContent);
      const icon = button.querySelector('use');
      icon.setAttribute('href', '#i-check');
      window.setTimeout(() => icon.setAttribute('href', '#i-copy'), 1500);
      notify('Copied to clipboard');
    } catch {
      const range = document.createRange();
      range.selectNodeContents(target);
      const selection = window.getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
      notify('Text selected. Use Copy on your device.');
    }
  });
});
update();

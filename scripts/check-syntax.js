// Parse app.js with acorn to find syntax errors without needing a browser env
const fs = require('fs');
const src = fs.readFileSync('public/assets/js/app.js', 'utf8');

// Simple regex-based checks for common issues
const lines = src.split('\n');
let errors = [];

lines.forEach((line, i) => {
  const lineNum = i + 1;
  // Check for unescaped single quotes inside single-quoted strings (simplified heuristic)
  // Count unescaped single quotes
  let inSQ = false, inDQ = false;
  for (let j = 0; j < line.length; j++) {
    const ch = line[j];
    const prev = line[j-1];
    if (ch === "'" && prev !== '\\' && !inDQ) inSQ = !inSQ;
    if (ch === '"' && prev !== '\\' && !inSQ) inDQ = !inDQ;
  }
});

// Use Node's vm to check syntax (wrap in a function so 'document' etc. aren't needed)
const vm = require('vm');
try {
  new vm.Script('(function(){' + src + '})');
  console.log('✅ Syntax OK - no errors found in app.js');
} catch(e) {
  console.log('❌ Syntax ERROR:', e.message);
  if (e.loc) console.log('   At line:', e.loc.line, 'column:', e.loc.column);
}

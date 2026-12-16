const fs = require('fs');
let src = fs.readFileSync('public/assets/js/app.js', 'utf8');

// Fix line 840: broken onerror with unescaped single quotes inside single-quoted string
const OLD = `               ' onerror="this.onerror=null;this.src='assets/images/logo.png'" />' +`;
const NEW = `               ' onerror="this.onerror=null;this.src=\\'assets/images/logo.png\\'" />' +`;

if (src.includes(OLD)) {
  src = src.replace(OLD, NEW);
  fs.writeFileSync('public/assets/js/app.js', src, 'utf8');
  console.log('Fixed: unescaped single quotes in onerror attribute');
} else {
  // Show what's around line 840
  const lines = src.split('\n');
  for (let i = 837; i < 843; i++) {
    console.log(`Line ${i+1}: ${JSON.stringify(lines[i])}`);
  }
}

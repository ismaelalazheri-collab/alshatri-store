const fs = require('fs');
let content = fs.readFileSync('public/assets/js/app.js', 'utf8');

const OLD = "            img.src = src;\n            img.removeAttribute('data-src');\n          }\n          _imgObserver.unobserve(img);";
const NEW = "            img.onload = function() { img.classList.add('img-loaded'); };\n            img.onerror = function() { img.classList.add('img-loaded'); img.src = 'assets/images/logo.png'; };\n            img.src = src;\n            img.removeAttribute('data-src');\n          }\n          _imgObserver.unobserve(img);";

if (content.includes(OLD)) {
  content = content.replace(OLD, NEW);
  fs.writeFileSync('public/assets/js/app.js', content, 'utf8');
  console.log('SUCCESS: onload/onerror handlers added to lazy img observer');
} else {
  // Try to show what we have around img.src = src
  const idx = content.indexOf("img.src = src;");
  if (idx >= 0) {
    console.log('Found img.src at:', idx);
    console.log('Context:', JSON.stringify(content.slice(idx - 100, idx + 150)));
  } else {
    console.log('ERROR: img.src = src not found');
  }
}

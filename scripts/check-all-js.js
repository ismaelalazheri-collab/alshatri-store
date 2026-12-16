const vm = require('vm');
const fs = require('fs');

const files = [
  'public/assets/js/api.js',
  'public/assets/js/cart.js',
  'public/assets/js/firebase-config.js',
];

files.forEach(file => {
  try {
    const src = fs.readFileSync(file, 'utf8');
    new vm.Script('(function(window,document,navigator,location){' + src + '})');
    console.log('✅ OK:', file);
  } catch(e) {
    console.log('❌ ERROR in', file + ':', e.message);
  }
});

const fs = require('fs');
const https = require('https');

// 1. Check for common HTML issues in index.html
const html = fs.readFileSync('public/index.html', 'utf8');
const issues = [];

// Check script tags are closed
const scriptOpens = (html.match(/<script/g) || []).length;
const scriptCloses = (html.match(/<\/script>/g) || []).length;
if (scriptOpens !== scriptCloses) {
  issues.push(`Script tags mismatch: ${scriptOpens} opens vs ${scriptCloses} closes`);
}

// Check all JS files referenced actually exist
const scriptSrcs = [...html.matchAll(/src="([^"]+\.js)"/g)].map(m => m[1]);
scriptSrcs.forEach(src => {
  const localPath = 'public/' + src.replace(/^\//, '').replace(/^assets/, 'assets');
  const fullPath = src.startsWith('/') ? 'public' + src : 'public/' + src;
  if (!fs.existsSync(fullPath)) {
    issues.push(`Missing JS file: ${fullPath}`);
  }
});

// Check CSS references
const cssSrcs = [...html.matchAll(/href="([^"]+\.css)"/g)].map(m => m[1]);
cssSrcs.forEach(src => {
  const fullPath = src.startsWith('/') ? 'public' + src : 'public/' + src;
  if (!fs.existsSync(fullPath)) {
    issues.push(`Missing CSS file: ${fullPath}`);
  }
});

// Check for duplicate IDs
const ids = [...html.matchAll(/\bid="([^"]+)"/g)].map(m => m[1]);
const idCounts = {};
ids.forEach(id => { idCounts[id] = (idCounts[id] || 0) + 1; });
Object.entries(idCounts).filter(([,v]) => v > 1).forEach(([id, count]) => {
  issues.push(`Duplicate ID: #${id} appears ${count} times`);
});

console.log('=== HTML Checks ===');
console.log('Script tags: opens=' + scriptOpens + ' closes=' + scriptCloses);
console.log('Referenced JS files:', scriptSrcs.length);
console.log('Referenced CSS files:', cssSrcs.length);

if (issues.length === 0) {
  console.log('✅ No HTML issues found');
} else {
  issues.forEach(i => console.log('❌', i));
}

// 2. Check live site returns 200
function checkUrl(url) {
  return new Promise(resolve => {
    const parsed = new URL(url);
    const req = https.request({ hostname: parsed.hostname, path: parsed.pathname, method: 'HEAD' }, res => {
      resolve({ url, status: res.statusCode, ct: res.headers['content-type'] });
    });
    req.on('error', e => resolve({ url, error: e.message }));
    req.end();
  });
}

async function checkLive() {
  console.log('\n=== Live URL Checks ===');
  const urls = [
    'https://alshatri.online/',
    'https://alshatri.online/assets/js/app.js',
    'https://alshatri.online/assets/js/api.js',
    'https://alshatri.online/assets/css/style.css',
    'https://alshatri.online/sitemap.xml',
    'https://alshatri.online/google-product-feed.xml',
    'https://alshatri.online/robots.txt',
  ];
  for (const url of urls) {
    const r = await checkUrl(url);
    if (r.error) {
      console.log('❌', url, '→', r.error);
    } else {
      const ok = r.status === 200;
      console.log(ok ? '✅' : '⚠️ ', url, '→', r.status, r.ct || '');
    }
  }
}

checkLive();

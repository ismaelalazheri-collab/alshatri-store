const https = require('https');

function fetchUrl(url) {
  return new Promise((resolve) => {
    const parsed = new URL(url);
    const options = {
      hostname: parsed.hostname,
      path: parsed.pathname,
      method: 'GET',
      headers: { 'User-Agent': 'Mozilla/5.0 (compatible; Googlebot/2.1)' }
    };
    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => resolve({ url, status: res.statusCode, length: data.length, ct: res.headers['content-type'], preview: data.slice(0, 200) }));
    });
    req.on('error', err => resolve({ url, error: err.message }));
    req.end();
  });
}

async function run() {
  const urls = [
    'https://shatiri-sa.web.app/sitemap.xml',
    'https://alshatiri-store-2026.firebaseapp.com/sitemap.xml',
    'https://shatiri-sa.web.app/robots.txt',
    'https://alshatiri-store-2026.firebaseapp.com/robots.txt',
  ];

  for (const u of urls) {
    const r = await fetchUrl(u);
    if (r.error) {
      console.log('URL:', r.url, '| ERROR:', r.error);
    } else {
      console.log('URL:', r.url);
      console.log('Status:', r.status, '| Length:', r.length, '| Content-Type:', r.ct);
      console.log('Preview:', r.preview);
    }
    console.log('---');
  }
}

run();

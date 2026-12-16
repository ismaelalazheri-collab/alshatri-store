const https = require('https');

function fetchUrl(url, userAgent = 'Mozilla/5.0') {
  return new Promise((resolve) => {
    https.get(url, { headers: { 'User-Agent': userAgent } }, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        const toolLinks = data.match(/href="\/tool\/([^"]+)"/g) || [];
        const h1Match = data.match(/<h1[^>]*>(.*?)<\/h1>/);
        const canonMatch = data.match(/<link[^>]*rel="canonical"[^>]*href="([^"]*)"/);
        resolve({
          url,
          status: res.statusCode,
          length: data.length,
          contentType: res.headers['content-type'],
          h1: h1Match ? h1Match[1] : '',
          canonical: canonMatch ? canonMatch[1] : '',
          toolLinksCount: toolLinks.length
        });
      });
    }).on('error', err => resolve({ url, error: err.message }));
  });
}

async function run() {
  console.log('=== TESTING LIVE DEPLOYED URLS ===\n');
  const tests = [
    { name: 'Products Page', url: 'https://alshatri.online/products/' },
    { name: 'Sample Category Page', url: 'https://alshatri.online/category/KhYxCezVISGRfcDeI3gs/' },
    { name: 'Sample Tool Page', url: 'https://alshatri.online/tool/0c5V5SXmp2xdS55PkynL/' },
    { name: 'Sitemap XML', url: 'https://alshatri.online/sitemap.xml' }
  ];

  for (const t of tests) {
    const res = await fetchUrl(t.url);
    console.log(`[${t.name}] -> HTTP ${res.status}`);
    console.log(`  URL: ${res.url}`);
    console.log(`  Content-Type: ${res.contentType}`);
    console.log(`  Length: ${res.length} bytes`);
    if (res.h1) console.log(`  H1: ${res.h1}`);
    if (res.canonical) console.log(`  Canonical: ${res.canonical}`);
    if (res.toolLinksCount) console.log(`  Internal Product Links: ${res.toolLinksCount}`);
    console.log('');
  }

  // Googlebot Test
  console.log('=== GOOGLEBOT USER-AGENT CRAWL TEST ===\n');
  const botRes = await fetchUrl('https://alshatri.online/products/', 'Mozilla/5.0 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)');
  console.log(`Googlebot HTTP Status: ${botRes.status}`);
  console.log(`Googlebot Extracted Raw Product Links: ${botRes.toolLinksCount} products found in initial HTML!`);
}

run();

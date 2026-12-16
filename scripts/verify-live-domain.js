const https = require('https');

function fetchUrl(url, userAgent) {
  return new Promise((resolve) => {
    const u = new URL(url);
    const headers = { 'User-Agent': userAgent || 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)' };
    const req = https.get(u, { headers }, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => resolve({
        status: res.statusCode,
        headers: res.headers,
        body: data
      }));
    });
    req.on('error', (err) => resolve({ status: 0, error: err.message, body: '' }));
  });
}

function extractAttr(html, regex) {
  const m = html.match(regex);
  return m ? m[1] : '';
}

async function run() {
  console.log('═══════════════════════════════════════════════════════════════');
  console.log(' LIVE VERIFICATION REPORT: https://alshatri.online');
  console.log('═══════════════════════════════════════════════════════════════\n');

  // 1. Sitemap
  console.log('▶ [1/7] Testing Sitemap: https://alshatri.online/sitemap.xml');
  const sm = await fetchUrl('https://alshatri.online/sitemap.xml');
  console.log('  HTTP Status:', sm.status);
  console.log('  Content-Type:', sm.headers['content-type']);
  const locs = (sm.body.match(/<loc>(.*?)<\/loc>/g) || []).map(s => s.replace(/<\/?loc>/g, ''));
  console.log('  Total URLs in sitemap:', locs.length);
  const oldDomainCount = locs.filter(u => u.includes('shatiri-sa') || u.includes('alshatiri-store-2026')).length;
  console.log('  Old domain URLs count:', oldDomainCount, oldDomainCount === 0 ? '✅ NONE' : '❌ FOUND');
  const newDomainCount = locs.filter(u => u.startsWith('https://alshatri.online')).length;
  console.log('  New domain URLs count:', newDomainCount + ' / ' + locs.length, newDomainCount === locs.length ? '✅ 100% MATCH' : '❌ MISMATCH');

  // 2. Robots.txt
  console.log('\n▶ [2/7] Testing Robots: https://alshatri.online/robots.txt');
  const rob = await fetchUrl('https://alshatri.online/robots.txt');
  console.log('  HTTP Status:', rob.status);
  const sitemapLines = rob.body.split('\n').filter(l => l.includes('Sitemap:')).map(l => l.trim());
  console.log('  Sitemap directive:', sitemapLines);

  // 3. Homepage
  console.log('\n▶ [3/7] Testing Homepage: https://alshatri.online/');
  const home = await fetchUrl('https://alshatri.online/');
  console.log('  HTTP Status:', home.status);
  const homeCanon = extractAttr(home.body, /<link[^>]*rel=["']canonical["'][^>]*href=["']([^"']*)["']/);
  console.log('  Canonical URL:', homeCanon, homeCanon === 'https://alshatri.online/' ? '✅ VALID' : '❌ INVALID');
  const homeOg = extractAttr(home.body, /<meta[^>]*property=["']og:url["'][^>]*content=["']([^"']*)["']/);
  console.log('  og:url:', homeOg);

  // 4. Products Directory
  console.log('\n▶ [4/7] Testing Products Directory: https://alshatri.online/products/');
  const prod = await fetchUrl('https://alshatri.online/products/');
  console.log('  HTTP Status:', prod.status);
  const prodCanon = extractAttr(prod.body, /<link[^>]*rel=["']canonical["'][^>]*href=["']([^"']*)["']/);
  console.log('  Canonical URL:', prodCanon, prodCanon === 'https://alshatri.online/products/' ? '✅ VALID' : '❌ INVALID');

  // 5. Sample Categories
  console.log('\n▶ [5/7] Testing Sample Categories');
  const catUrls = locs.filter(u => u.includes('/category/')).slice(0, 3);
  for (const cu of catUrls) {
    const cr = await fetchUrl(cu);
    const cCanon = extractAttr(cr.body, /<link[^>]*rel=["']canonical["'][^>]*href=["']([^"']*)["']/);
    console.log(' ', cu);
    console.log('    HTTP Status:', cr.status, '| Canonical:', cCanon);
  }

  // 6. Sample Products
  console.log('\n▶ [6/7] Testing Sample Products');
  const toolUrls = locs.filter(u => u.includes('/tool/'));
  const sampleIndices = [0, 50, 150, 350, toolUrls.length - 1];
  for (const idx of sampleIndices) {
    const tu = toolUrls[idx];
    if (!tu) continue;
    const tr = await fetchUrl(tu);
    const tCanon = extractAttr(tr.body, /<link[^>]*rel=["']canonical["'][^>]*href=["']([^"']*)["']/);
    const tOg = extractAttr(tr.body, /<meta[^>]*property=["']og:url["'][^>]*content=["']([^"']*)["']/);
    const tImg = extractAttr(tr.body, /<meta[^>]*property=["']og:image["'][^>]*content=["']([^"']*)["']/);
    console.log(' ', tu);
    console.log('    HTTP Status:', tr.status, '| Canonical:', tCanon);
    console.log('    og:url:', tOg, '| Image present:', !!tImg);
  }

  // 7. Batch Test 30 URLs from sitemap
  console.log('\n▶ [7/7] Batch HTTP 200 Test on 30 random sitemap URLs');
  const testBatch = [
    locs[0], // homepage
    locs[1], // products
    locs[2], // search
    ...catUrls,
    ...toolUrls.slice(20, 44)
  ];
  let allPass = true;
  let passCount = 0;
  for (const u of testBatch) {
    const res = await fetchUrl(u);
    if (res.status === 200) {
      passCount++;
    } else {
      console.log('    ❌ Non-200 for URL:', u, '-> Status:', res.status);
      allPass = false;
    }
  }
  console.log(`  Result: ${passCount} / ${testBatch.length} URLs returned HTTP 200 ${allPass ? '✅ ALL PASSED' : '❌ FAILED'}`);

  console.log('\n═══════════════════════════════════════════════════════════════');
  console.log(' VERIFICATION COMPLETE');
  console.log('═══════════════════════════════════════════════════════════════');
}

run();

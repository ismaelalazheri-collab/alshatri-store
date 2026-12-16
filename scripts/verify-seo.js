const fs = require('fs');
const path = require('path');

const toolsDir = path.join(__dirname, '..', 'public', 'tool');
const folders = fs.readdirSync(toolsDir).filter(f => {
  try {
    return fs.statSync(path.join(toolsDir, f)).isDirectory();
  } catch (e) {
    return false;
  }
});

console.log('Total tool directories found:', folders.length);

let genericCanonicalCount = 0;
let canonicalSet = new Set();
let checkedCount = 0;
let sampleChecks = [];

for (const folder of folders) {
  const filePath = path.join(toolsDir, folder, 'index.html');
  if (!fs.existsSync(filePath)) continue;
  checkedCount++;
  const html = fs.readFileSync(filePath, 'utf8');

  // Check canonical
  const match = html.match(/<link[^>]*rel="canonical"[^>]*href="([^"]*)"/);
  if (match) {
    const canonical = match[1];
    if (canonical.includes('/tool/') && !canonical.includes('alshatri.online')) {
      genericCanonicalCount++;
    }
    canonicalSet.add(canonical);
  }

  // Collect first 5 samples
  if (sampleChecks.length < 5) {
    const titleMatch = html.match(/<title[^>]*>(.*?)<\/title>/);
    const h1Match = html.match(/<h1[^>]*id="toolName"[^>]*>(.*?)<\/h1>/);
    const priceMatch = html.match(/<span[^>]*id="toolPrice"[^>]*>(.*?)<\/span>/);
    sampleChecks.push({
      id: folder,
      title: titleMatch ? titleMatch[1] : '',
      h1: h1Match ? h1Match[1] : '',
      price: priceMatch ? priceMatch[1] : '',
      canonical: match ? match[1] : ''
    });
  }
}

console.log('\n=== CANONICAL VALIDATION RESULTS ===');
console.log('Checked HTML files:', checkedCount);
console.log('Unique Canonicals count:', canonicalSet.size);
console.log('Generic /tool/ canonical count:', genericCanonicalCount);
console.log('Are all canonicals unique to each product?:', canonicalSet.size === checkedCount ? 'YES (100% Unique)' : 'NO');

// Validate Sitemap
const sitemapPath = path.join(__dirname, '..', 'public', 'sitemap.xml');
const sitemapContent = fs.readFileSync(sitemapPath, 'utf8');
const locMatches = sitemapContent.match(/<loc>(.*?)<\/loc>/g) || [];
console.log('\n=== SITEMAP VALIDATION ===');
console.log('Total URLs in sitemap:', locMatches.length);
console.log('Expected: 1 homepage + ' + checkedCount + ' products = ' + (checkedCount + 1));
console.log('Match exact count:', locMatches.length === (checkedCount + 1) ? 'PERFECT MATCH ✅' : 'MISMATCH ❌');

console.log('\n=== 5 SAMPLE PRODUCTS ===');
console.log(JSON.stringify(sampleChecks, null, 2));

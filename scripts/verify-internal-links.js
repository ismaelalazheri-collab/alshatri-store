const fs = require('fs');
const path = require('path');

const publicDir = path.join(__dirname, '..', 'public');
const productsFile = path.join(publicDir, 'products', 'index.html');
const sitemapFile = path.join(publicDir, 'sitemap.xml');
const categoriesDir = path.join(publicDir, 'category');
const toolsDir = path.join(publicDir, 'tool');

console.log('=== 1. VERIFYING /products/ PAGE ===');
if (!fs.existsSync(productsFile)) {
  console.error('❌ Error: public/products/index.html does not exist!');
  process.exit(1);
}
const productsHtml = fs.readFileSync(productsFile, 'utf8');
console.log('Products HTML size:', productsHtml.length, 'bytes');

// Check canonical
const prodCanonicalMatch = productsHtml.match(/<link[^>]*rel="canonical"[^>]*href="([^"]*)"/);
const prodCanonical = prodCanonicalMatch ? prodCanonicalMatch[1] : '';
console.log('Products Canonical:', prodCanonical, prodCanonical === 'https://alshatri.online/products/' ? '✅ Valid' : '❌ Invalid');

// Check H1
const prodH1Match = productsHtml.match(/<h1[^>]*>(.*?)<\/h1>/);
console.log('Products H1:', prodH1Match ? prodH1Match[1] : '');

// Check tool links in products page
const toolLinksInProducts = productsHtml.match(/href="\/tool\/([^"]+)"/g) || [];
console.log('Tool links in /products/ count:', toolLinksInProducts.length);

// Check sample link with anchor text
const sampleToolId = '0c5V5SXmp2xdS55PkynL';
const hasSampleTool = productsHtml.includes('/tool/' + sampleToolId);
console.log('Has sample tool ' + sampleToolId + ':', hasSampleTool ? '✅ YES' : '❌ NO');

console.log('\n=== 2. VERIFYING CATEGORY PAGES ===');
const catDirs = fs.readdirSync(categoriesDir).filter(f => fs.statSync(path.join(categoriesDir, f)).isDirectory());
console.log('Total Category folders:', catDirs.length);

let totalCatToolLinks = 0;
let validCatCanonicals = 0;
const sampleCats = [];

for (const cDir of catDirs) {
  const catIndex = path.join(categoriesDir, cDir, 'index.html');
  if (!fs.existsSync(catIndex)) continue;
  const catHtml = fs.readFileSync(catIndex, 'utf8');
  const catCanonMatch = catHtml.match(/<link[^>]*rel="canonical"[^>]*href="([^"]*)"/);
  const catCanon = catCanonMatch ? catCanonMatch[1] : '';
  if (catCanon === 'https://alshatri.online/category/' + encodeURIComponent(cDir) + '/') {
    validCatCanonicals++;
  }
  const toolLinks = catHtml.match(/href="\/tool\/([^"]+)"/g) || [];
  totalCatToolLinks += toolLinks.length;

  if (sampleCats.length < 3) {
    const titleMatch = catHtml.match(/<title>(.*?)<\/title>/);
    const h1Match = catHtml.match(/<h1>(.*?)<\/h1>/);
    sampleCats.push({
      id: cDir,
      title: titleMatch ? titleMatch[1] : '',
      h1: h1Match ? h1Match[1] : '',
      productLinksCount: toolLinks.length,
      canonical: catCanon
    });
  }
}

console.log('Valid category canonicals:', validCatCanonicals + ' / ' + catDirs.length);
console.log('Total product links in all category pages:', totalCatToolLinks);
console.log('Sample categories:', JSON.stringify(sampleCats, null, 2));

console.log('\n=== 3. VERIFYING TOOL PAGES ===');
const toolDirs = fs.readdirSync(toolsDir).filter(f => fs.statSync(path.join(toolsDir, f)).isDirectory());
console.log('Total Tool folders:', toolDirs.length);

const sampleToolFile = path.join(toolsDir, sampleToolId, 'index.html');
if (fs.existsSync(sampleToolFile)) {
  const toolHtml = fs.readFileSync(sampleToolFile, 'utf8');
  const toolTitleMatch = toolHtml.match(/<title id="pageTitle">(.*?)<\/title>/);
  const toolCanonMatch = toolHtml.match(/<link rel="canonical" id="canonicalUrl" href="([^"]*)"/);
  console.log('Sample tool file exists: ✅');
  console.log('Sample tool title:', toolTitleMatch ? toolTitleMatch[1] : '');
  console.log('Sample tool canonical:', toolCanonMatch ? toolCanonMatch[1] : '');
}

console.log('\n=== 4. VERIFYING SITEMAP.XML ===');
const sitemapContent = fs.readFileSync(sitemapFile, 'utf8');
const sitemapLocs = sitemapContent.match(/<loc>(.*?)<\/loc>/g) || [];
console.log('Total URLs in Sitemap:', sitemapLocs.length);
console.log('Expected: 1 (home) + 1 (products) + ' + catDirs.length + ' (categories) + ' + toolDirs.length + ' (tools) = ' + (1 + 1 + catDirs.length + toolDirs.length));
console.log('Sitemap Count Match:', sitemapLocs.length === (2 + catDirs.length + toolDirs.length) ? '✅ PERFECT MATCH' : '❌ MISMATCH');

console.log('\n=== 5. GOOGLEBOT RAW HTML EXTRACTION SAMPLE ===');
const rawLinkMatch = productsHtml.match(/<a[^>]*href="\/tool\/0c5V5SXmp2xdS55PkynL"[^>]*>[\s\S]*?<\/a>/);
console.log(rawLinkMatch ? rawLinkMatch[0].trim() : 'NOT FOUND');


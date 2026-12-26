const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..');
const categories = JSON.parse(fs.readFileSync(path.join(root, 'public/data/catalog.json'), 'utf8')).categories || [];
const catalog = JSON.parse(fs.readFileSync(path.join(root, 'public/data/catalog.json'), 'utf8'));
const descriptions = JSON.parse(fs.readFileSync(path.join(root, 'public/data/category-descriptions.json'), 'utf8'));
const failures = [];
const escapeHtml = value => String(value).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#039;');
const categoryById = new Map(categories.map(category => [category.id, category]));

for (const category of categories) {
  const page = path.join(root, 'public/category', category.id, 'index.html');
  if (!fs.existsSync(page)) {
    failures.push(`Missing category page: ${category.id} (${category.name})`);
    continue;
  }
  const html = fs.readFileSync(page, 'utf8');
  const canonical = `https://alshatri.online/category/${encodeURIComponent(category.id)}/`;
  if (!html.includes(`<link rel="canonical" href="${canonical}">`)) failures.push(`Incorrect canonical URL: ${category.id}`);
  if (!html.includes(`<meta property="og:url" content="${canonical}">`)) failures.push(`Incorrect og:url: ${category.id}`);
  if (!html.includes('<meta property="og:title" content="')) failures.push(`Missing og:title: ${category.id}`);
  if (!html.includes('<meta property="og:description" content="')) failures.push(`Missing og:description: ${category.id}`);
  if (!html.includes('<meta property="og:image" content="https://')) failures.push(`Missing absolute og:image: ${category.id}`);

  const directSubcategories = categories.filter(item => String(item.parentCategoryId || '') === String(category.id));
  const isMainWithSubcategories = !category.parentCategoryId && directSubcategories.length > 0;
  const expectedToolIds = new Set((isMainWithSubcategories ? [] : (catalog.tools || []).filter(tool => {
    let categoryId = tool.category && tool.category.id;
    let parentId = tool.category && tool.category.parentCategoryId;
    const visited = new Set();
    while (categoryId && !visited.has(categoryId)) {
      if (categoryId === category.id) return true;
      visited.add(categoryId);
      const categoryDoc = categoryById.get(categoryId);
      categoryId = categoryDoc ? categoryDoc.parentCategoryId : parentId;
      parentId = '';
    }
    return false;
  })).map(tool => tool.id));
  const renderedToolIds = new Set([...html.matchAll(/href="\/tool\/([^/]+)\//g)].map(match => decodeURIComponent(match[1])));
  for (const id of expectedToolIds) {
    if (!renderedToolIds.has(id)) failures.push(`Product ${id} missing from category ${category.id}`);
  }
  if (renderedToolIds.size !== expectedToolIds.size) failures.push(`Unexpected or duplicate product links in category ${category.id}`);
  if (isMainWithSubcategories) {
    if (!html.includes('id="main-category-subcategories"')) failures.push(`Main category is missing its subcategory grid: ${category.id}`);
    if (/class="product-item-card"/.test(html) || /class="products-grid-container"/.test(html)) failures.push(`Main category shows products before a subcategory is selected: ${category.id}`);
    const renderedSubcategoryIds = new Set([...html.matchAll(/href="\/category\/([^/]+)\/" class="sub-cat-card"/g)].map(match => decodeURIComponent(match[1])));
    if (renderedSubcategoryIds.size !== directSubcategories.length) failures.push(`Unexpected subcategory links in main category ${category.id}`);
    for (const subcategory of directSubcategories) {
      if (!renderedSubcategoryIds.has(subcategory.id)) {
        failures.push(`Subcategory link ${subcategory.id} missing from main category ${category.id}`);
      }
    }
  }
  if ((category.parentCategoryId || '') === '') {
    const description = descriptions[category.id];
    if (description && (!html.includes(`id="catDescText">${escapeHtml(description)}</p>`) || !html.includes('class="cat-desc-text clamped"') || !html.includes('عرض المزيد'))) {
      failures.push(`Missing or unclamped main-category description: ${category.id}`);
    }
  }
}

for (const id of ['e041f500-0608-11f1-9a09-5dfc81f96ac2', 'fa52e610-f2b3-11f0-a950-c7eb7afd1bea']) {
  if (!categoryById.has(id)) failures.push(`User-provided category ID missing from catalog: ${id}`);
  const htmlPath = path.join(root, 'public/category', id, 'index.html');
  if (fs.existsSync(htmlPath)) {
    const html = fs.readFileSync(htmlPath, 'utf8');
    if (!/class="product-item-card"/.test(html)) failures.push(`User-provided category page has no product cards: ${id}`);
  }
}

if (!fs.existsSync(path.join(root, 'public/category-not-found.html'))) failures.push('Missing unknown-category fallback page');
const homeHtml = fs.readFileSync(path.join(root, 'public/index.html'), 'utf8');
const appJs = fs.readFileSync(path.join(root, 'public/assets/js/app.js'), 'utf8');
if (!homeHtml.includes('id="homeCategoriesMoreBtn"')) failures.push('Missing homepage categories “show more” button');
if (!appJs.includes("document.getElementById('homeCategoriesMoreBtn')") || !appJs.includes("switchView('categories', true)")) failures.push('Homepage categories button does not open the categories view');
if (!appJs.includes("document.getElementById('mainCategoryProductsSection')") || !appJs.includes('getSubCategories(mainCat.id).length > 0 ? \'none\' : \'block\'')) failures.push('Opening a main category does not prioritize its subcategories over products');
if (!appJs.includes('href="/category/${encodeURIComponent(cat.id)}/"')) failures.push('Homepage main category cards are not real category links');
if (!appJs.includes('<a href="/company/${encodeURIComponent(comp.id || comp.name)}/" class="all-company-card"')) failures.push('All-companies cards are not real company links');
if (!appJs.includes('window.toggleCatDesc')) failures.push('Missing description expand/collapse handler');
const firebase = JSON.parse(fs.readFileSync(path.join(root, 'firebase.json'), 'utf8'));
for (const hosting of firebase.hosting || []) {
  if (!(hosting.rewrites || []).some(rule => rule.source === '/category/**' && rule.destination === '/category-not-found.html')) {
    failures.push(`Missing category fallback rewrite for Hosting site ${hosting.site}`);
  }
  if (!(hosting.headers || []).some(rule => rule.source === '/category/**' && (rule.headers || []).some(header => header.key === 'Cache-Control' && header.value.includes('no-store')))) {
    failures.push(`Category pages can be cached by Hosting site ${hosting.site}`);
  }
}

if (failures.length) {
  console.error(`FAIL: ${failures.length} category-page checks failed`);
  failures.forEach(failure => console.error(` - ${failure}`));
  process.exit(1);
}
console.log(`PASS: ${categories.length} category pages have canonical/OG metadata; main categories show subcategories before products; ${Object.keys(descriptions).length} descriptions verified; both shared subcategory links contain products.`);

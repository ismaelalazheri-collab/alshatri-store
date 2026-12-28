/**
 * Automatic Pre-rendering Script for Product Pages, Category Pages, All Products Directory, and Sitemap Generator
 * Fetches all products and categories from Firestore REST API and generates static, SEO-complete
 * HTML pages for each product under public/tool/{id}/index.html,
 * each category under public/category/{id}/index.html,
 * and the all-products directory under public/products/index.html.
 * 
 * Run with: node scripts/generate-product-pages.js
 */

const https = require('https');
const fs = require('fs');
const path = require('path');
const { POLICY_PATHS, generatePolicyPages } = require('./generate-policy-pages');

const PROJECT_ID = 'building-equipment';
const BASE_URL = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;
const DOMAIN = 'https://alshatri.online';
const PUBLIC_DIR = path.join(__dirname, '..', 'public');
const TOOLS_OUTPUT_DIR = path.join(PUBLIC_DIR, 'tool');
const CATEGORIES_OUTPUT_DIR = path.join(PUBLIC_DIR, 'category');
const PRODUCTS_OUTPUT_DIR = path.join(PUBLIC_DIR, 'products');
const SITEMAP_PATH = path.join(PUBLIC_DIR, 'sitemap.xml');
const CATEGORY_DESCRIPTIONS = JSON.parse(fs.readFileSync(path.join(PUBLIC_DIR, 'data', 'category-descriptions.json'), 'utf8'));
const COMPANY_DESCRIPTIONS_PATH = path.join(PUBLIC_DIR, 'data', 'company-descriptions.json');
let companyDescriptions = {};
try {
  companyDescriptions = JSON.parse(fs.readFileSync(COMPANY_DESCRIPTIONS_PATH, 'utf8'));
} catch (error) {
  console.warn(`Warning loading company descriptions: ${error.message}`);
}

function buildProductReturnUrl(tool, categories) {
  const category = tool && tool.category ? tool.category : {};
  categories = Array.isArray(categories) ? categories : [];

  let categoryDoc = categories.find(item => category.id && String(item.id) === String(category.id));
  if (!categoryDoc && category.name) {
    categoryDoc = categories.find(item => item.name === category.name);
  }

  let mainCat = null;
  let subCat = null;
  if (categoryDoc && categoryDoc.parentCategoryId) {
    subCat = categoryDoc;
    mainCat = categories.find(item => String(item.id) === String(categoryDoc.parentCategoryId)) || null;
  } else if (categoryDoc) {
    mainCat = categoryDoc;
  }

  if (!mainCat) {
    const mainName = category.mainCategoryName || category.mainCategory || '';
    mainCat = categories.find(item => !item.parentCategoryId && item.name === mainName) || null;
  }

  if (mainCat && !subCat) {
    const subName = category.subCategoryName || '';
    if (subName) {
      subCat = categories.find(item =>
        String(item.parentCategoryId) === String(mainCat.id) && item.name === subName
      ) || null;
    }
  }

  if (!mainCat) return '/categories';
  const params = new URLSearchParams({ mainCatId: mainCat.id });
  if (subCat) params.set('subCatId', subCat.id);
  return '/categories?' + params.toString();
}

// Helper to escape HTML characters
function escapeHtml(str) {
  if (!str) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

// Helper to parse Firestore REST API document format
function parseFirestoreField(field) {
  if (!field) return null;
  if ('stringValue' in field) return field.stringValue;
  if ('integerValue' in field) return parseInt(field.integerValue, 10);
  if ('doubleValue' in field) return parseFloat(field.doubleValue);
  if ('booleanValue' in field) return field.booleanValue;
  if ('timestampValue' in field) return field.timestampValue;
  if ('nullValue' in field) return null;
  if ('mapValue' in field) {
    const obj = {};
    const fields = field.mapValue.fields || {};
    for (const key in fields) {
      obj[key] = parseFirestoreField(fields[key]);
    }
    return obj;
  }
  if ('arrayValue' in field) {
    const values = field.arrayValue.values || [];
    return values.map(parseFirestoreField);
  }
  return null;
}

function parseDocument(doc) {
  if (!doc) return null;
  const data = {};
  const pathParts = doc.name ? doc.name.split('/') : [];
  data.id = pathParts[pathParts.length - 1] || '';
  data.createTime = doc.createTime || '';
  data.updateTime = doc.updateTime || '';
  if (doc.fields) {
    for (const key in doc.fields) {
      data[key] = parseFirestoreField(doc.fields[key]);
    }
  }
  return data;
}

// Fetch single page of documents from Firestore
function fetchDocumentsPage(collection, pageToken = '') {
  return new Promise((resolve, reject) => {
    let url = `${BASE_URL}/${collection}?pageSize=300` + (pageToken ? `&pageToken=${encodeURIComponent(pageToken)}` : '');
    https.get(url, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        try {
          if (res.statusCode >= 400) {
            reject(new Error(`HTTP ${res.statusCode}: ${data}`));
          } else {
            resolve(JSON.parse(data));
          }
        } catch (e) {
          reject(e);
        }
      });
    }).on('error', reject);
  });
}

// Fetch all tools with pagination
async function fetchAllTools() {
  console.log('📡 Fetching all products from Firestore REST API...');
  let allDocs = [];
  let pageToken = '';
  let batchNum = 1;

  do {
    const res = await fetchDocumentsPage('buildingTools', pageToken);
    const docs = res.documents || [];
    allDocs = allDocs.concat(docs);
    pageToken = res.nextPageToken || '';
    console.log(`   Batch ${batchNum++}: fetched ${docs.length} products (Total so far: ${allDocs.length})`);
  } while (pageToken);

  console.log(`✅ Total products fetched: ${allDocs.length}`);
  return allDocs.map(parseDocument).filter(t => t && t.id);
}

// Fetch all categories with pagination
async function fetchAllCategories() {
  console.log('📡 Fetching all categories from Firestore REST API...');
  let allDocs = [];
  let pageToken = '';
  let batchNum = 1;

  do {
    const res = await fetchDocumentsPage('categories', pageToken);
    const docs = res.documents || [];
    allDocs = allDocs.concat(docs);
    pageToken = res.nextPageToken || '';
    console.log(`   Batch ${batchNum++}: fetched ${docs.length} categories (Total so far: ${allDocs.length})`);
  } while (pageToken);

  console.log(`✅ Total categories fetched: ${allDocs.length}`);
  return allDocs.map(parseDocument).filter(c => c && c.id);
}

// Fetch any collection with pagination (companies, posts, services)
async function fetchAllCollection(collection) {
  let allDocs = [];
  let pageToken = '';
  do {
    try {
      const res = await fetchDocumentsPage(collection, pageToken);
      const docs = res.documents || [];
      allDocs = allDocs.concat(docs);
      pageToken = res.nextPageToken || '';
    } catch (e) {
      console.warn(`Warning fetching collection ${collection}:`, e.message);
      break;
    }
  } while (pageToken);
  return allDocs.map(parseDocument).filter(d => d && d.id);
}

const fetchAll = fetchAllCollection;

// Helper to escape XML characters for sitemap
function escapeXml(str) {
  if (!str) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');
}

function truncateMetaDescription(text, maxLength = 160) {
  const characters = Array.from(String(text || '').replace(/\s+/g, ' ').trim());
  if (characters.length <= maxLength) return characters.join('');
  const prefix = characters.slice(0, maxLength - 1).join('');
  const wordBoundary = prefix.lastIndexOf(' ');
  return `${(wordBoundary >= maxLength * 0.6 ? prefix.slice(0, wordBoundary) : prefix).trim()}…`;
}

function buildProductMetaDescription(name, sourceDescription, price, categoryName) {
  const normalizedDescription = String(sourceDescription || '').replace(/\s+/g, ' ').trim();
  const commaCount = (normalizedDescription.match(/[,،]/g) || []).length;
  const looksLikeKeywordList = normalizedDescription.length >= 80
    && commaCount >= 6
    && !/[.!?؟؛]/.test(normalizedDescription);
  const useSourceDescription = normalizedDescription.length >= 35 && !looksLikeKeywordList;
  const metaText = useSourceDescription
    ? `${name}: ${normalizedDescription} السعر ${price} ر.س.`
    : `${name} - السعر: ${price} ر.س. القسم: ${categoryName}. توريد جملة وتجزئة لمواد البناء بجدة والمملكة من شركة علي الشاطري التجارية.`;
  return truncateMetaDescription(metaText);
}

// Generate the complete, self-contained, pre-rendered HTML for a product
function generateProductHtml(tool, categories = []) {
  const toolId = tool.id;
  const rawName = (tool.name || 'أداة ومواد بناء').trim();
  const name = escapeHtml(rawName);
  const priceVal = parseFloat(tool.price || 0);
  const formattedPrice = priceVal.toFixed(2);
  
  const rawCatName = (tool.category && tool.category.name) ? tool.category.name.trim() : 'مواد بناء وعوازل';
  const catName = escapeHtml(rawCatName);
  const company = escapeHtml(tool.companyName ? tool.companyName.trim() : '');
  const location = escapeHtml(
    tool.location ? tool.location.trim() : 'جدة - شركة علي الشاطري التجارية'
  );

  // Description fallback
  const sourceDescription = typeof tool.description === 'string' ? tool.description.trim() : '';
  let rawDesc = sourceDescription
    ? sourceDescription
    : ((tool.location && tool.location.trim().length > 20)
        ? tool.location.trim()
        : `${rawName} - متوفر لدى شركة علي الشاطري التجارية لتوريد مواد البناء والتشييد والعوازل والسباكة والكهرباء بأفضل الأسعار بالجملة والتجزئة لكافة المشاريع.`);
  const description = escapeHtml(rawDesc);

  const canonicalUrl = `${DOMAIN}/tool/${encodeURIComponent(toolId)}/`;
  const productReturnUrl = buildProductReturnUrl(tool, categories);
  
  // Images
  const rawImages = (Array.isArray(tool.images) && tool.images.length > 0)
    ? tool.images
    : (tool.image ? [tool.image] : [`${DOMAIN}/assets/images/logo.png`]);
  const normalizedImages = rawImages.map(u => {
    const s = String(u || '').trim();
    if (!s) return `${DOMAIN}/assets/images/logo.png`;
    if (s.startsWith('http://') || s.startsWith('https://')) return s;
    return `${DOMAIN}${s.startsWith('/') ? '' : '/'}${s}`;
  });
  let mainImage = normalizedImages[0];
  // Meta image URL: escape only quotes so query tokens like &token= stay intact for scrapers
  const metaImageUrl = mainImage.replace(/"/g, '&quot;');
  const ogImageType = tool._ogImageType || '';

  // Only state stock availability when the catalog provides a numeric quantity.
  const quantityValue = Number(tool.quantity);
  const quantityIsKnown = tool.quantity !== undefined
    && tool.quantity !== null
    && String(tool.quantity).trim() !== ''
    && Number.isFinite(quantityValue);
  const availability = quantityIsKnown
    ? (quantityValue > 0 ? 'https://schema.org/InStock' : 'https://schema.org/OutOfStock')
    : '';
  const productBrand = typeof tool.brand === 'string' ? tool.brand.trim()
    : (typeof tool.manufacturer === 'string' ? tool.manufacturer.trim() : '');
  const productSku = typeof tool.sku === 'string' ? tool.sku.trim() : '';
  const productMpn = typeof tool.mpn === 'string' ? tool.mpn.trim() : '';

  const pageTitle = `${rawName} | سعر ${formattedPrice} ريال | الشاطري لمواد البناء`;
  const metaDesc = buildProductMetaDescription(rawName, sourceDescription, formattedPrice, rawCatName);

  // JSON-LD Schema
  const jsonLdObj = {
    "@context": "https://schema.org",
    "@graph": [
      {
        "@type": "Product",
        "name": rawName,
        "image": normalizedImages,
        "description": rawDesc,
        ...(productSku ? { "sku": productSku } : {}),
        ...(productMpn ? { "mpn": productMpn } : {}),
        "category": rawCatName,
        ...(productBrand ? { "brand": { "@type": "Brand", "name": productBrand } } : {}),
        "offers": {
          "@type": "Offer",
          "url": canonicalUrl,
          "priceCurrency": "SAR",
          "price": formattedPrice,
          ...(availability ? { "availability": availability } : {}),
          "seller": {
            "@type": "Organization",
            "name": "شركة علي الشاطري التجارية"
          }
        }
      },
      {
        "@type": "BreadcrumbList",
        "itemListElement": [
          { "@type": "ListItem", "position": 1, "name": "الرئيسية", "item": `${DOMAIN}/` },
          { "@type": "ListItem", "position": 2, "name": "الأقسام", "item": `${DOMAIN}/categories` },
          { "@type": "ListItem", "position": 3, "name": catName, "item": (tool.category && tool.category.id) ? `${DOMAIN}/category/${encodeURIComponent(tool.category.id)}/` : `${DOMAIN}/categories` },
          { "@type": "ListItem", "position": 4, "name": rawName, "item": canonicalUrl }
        ]
      }
    ]
  };

  const jsonLdString = JSON.stringify(jsonLdObj, null, 2);

  // Pre-rendered thumbnails HTML
  let thumbnailsHtml = '';
  if (rawImages.length > 1) {
    thumbnailsHtml = rawImages.map((imgSrc, idx) => `
      <div class="product-thumb-item${idx === 0 ? ' active' : ''}">
        <img src="${escapeHtml(imgSrc)}" alt="${name} ${idx + 1}" loading="lazy" onerror="this.src='/assets/images/logo.png'" />
      </div>
    `).join('\n');
  }

  // Pre-rendered WhatsApp link
  const waText = `مرحباً شركة علي الشاطري لمواد البناء، أود الاستفسار عن وطلب المنتج:\n• الاسم: ${rawName}\n• السعر: ${formattedPrice} ر.س\n• الرابط: ${canonicalUrl}`;
  const whatsappHref = `https://wa.me/966573166318?text=${encodeURIComponent(waText)}`;

  return `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <script>
    if (location.hostname === 'www.alshatri.online' || location.hostname === 'shatiri-sa.web.app' || location.hostname === 'alshatiri-store-2026.web.app' || location.hostname === 'alshatiri-store-2026.firebaseapp.com') {
      location.replace('https://alshatri.online' + location.pathname + location.search + location.hash);
    }
  </script>
  <base href="/">
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no, viewport-fit=cover">
  <title id="pageTitle">${escapeHtml(pageTitle)}</title>
  
  <meta name="description" id="metaDescription" content="${escapeHtml(metaDesc)}">
  <meta name="keywords" content="${name}, ${catName}, مواد بناء, عوازل, سباكة, كهرباء, شركة علي الشاطري التجارية, جدة, السعودية">
  <meta name="author" content="شركة علي الشاطري التجارية">
  <meta name="theme-color" content="#01417E">
  <link rel="canonical" id="canonicalUrl" href="${canonicalUrl}">

  <!-- Open Graph / Facebook / WhatsApp -->
  <meta property="og:type" content="website">
  <meta property="og:title" id="ogTitle" content="${escapeHtml(pageTitle)}">
  <meta property="og:description" id="ogDescription" content="${escapeHtml(metaDesc)}">
  <meta property="og:image" id="ogImage" content="${metaImageUrl}">
  <meta property="og:image:secure_url" content="${metaImageUrl}">${ogImageType ? `
  <meta property="og:image:type" content="${ogImageType}">` : ''}
  <meta property="og:image:alt" content="${name}">
  <meta property="og:url" id="ogUrl" content="${canonicalUrl}">
  <meta property="og:site_name" content="شركة علي الشاطري التجارية">
  <meta property="product:price:currency" content="SAR">
  <meta property="product:price:amount" id="ogPrice" content="${formattedPrice}">

  <!-- Itemprop image for WhatsApp, Telegram & Google -->
  <meta itemprop="name" content="${escapeHtml(pageTitle)}">
  <meta itemprop="description" content="${escapeHtml(metaDesc)}">
  <meta itemprop="image" content="${metaImageUrl}">
  <link rel="image_src" href="${metaImageUrl}">

  <!-- Twitter Card -->
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" id="twTitle" content="${escapeHtml(pageTitle)}">
  <meta name="twitter:description" id="twDescription" content="${escapeHtml(metaDesc)}">
  <meta name="twitter:image" id="twImage" content="${metaImageUrl}">

  <!-- Search Engine & Googlebot Crawling -->
  <meta name="robots" content="index, follow, max-image-preview:large, max-snippet:-1, max-video-preview:-1">
  <meta name="googlebot" content="index, follow, max-image-preview:large, max-snippet:-1, max-video-preview:-1">

  <!-- Mobile App Smart Banner & Deep Linking -->
  <meta name="apple-itunes-app" content="app-id=6758062056, app-argument=shatiri://tool/${encodeURIComponent(toolId)}">

  <!-- Favicon -->
  <link rel="icon" type="image/png" href="/assets/images/logo.png">
  <link rel="apple-touch-icon" href="/assets/images/logo.png">

  <!-- CSS Stylesheet -->
  <link rel="stylesheet" href="/assets/css/style.css">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">

  <style>
    body {
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      background: #f8fafc;
      color: #0f172a;
    }
    .app-top-bar {
      background: #fff;
      padding: 12px 16px;
      border-bottom: 1px solid #e2e8f0;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      position: sticky;
      top: 0;
      z-index: 100;
      box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04);
    }
    .app-bar-back, .app-bar-icon-btn {
      width: 40px;
      height: 40px;
      border-radius: 12px;
      border: 1px solid #e2e8f0;
      background: #f8fafc;
      color: #01417E;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      text-decoration: none;
      cursor: pointer;
      font-size: 16px;
      flex-shrink: 0;
      transition: all 0.15s ease;
    }
    .app-bar-back {
      width: auto;
      min-width: 76px;
      max-width: 124px;
      padding: 0 12px;
      gap: 8px;
      font-size: 13px;
      font-weight: 700;
      white-space: nowrap;
    }
    .app-bar-back-label {
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .app-bar-back:hover, .app-bar-icon-btn:hover {
      background: #eef4fb;
      border-color: #cbd5e1;
    }
    .app-bar-title {
      flex: 1;
      text-align: center;
      font-size: 16px;
      font-weight: 700;
      color: #0f172a;
      margin: 0;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .app-bar-actions {
      display: flex;
      align-items: center;
      gap: 8px;
      flex-shrink: 0;
    }
    .flutter-product-shell {
      max-width: 680px;
      margin: 16px auto 40px;
      padding: 0 16px;
      flex: 1;
      width: 100%;
    }
    .breadcrumbs {
      display: flex;
      align-items: center;
      gap: 8px;
      font-size: 12.5px;
      color: #64748b;
      margin-bottom: 14px;
      flex-wrap: wrap;
    }
    .breadcrumbs a {
      color: #01417E;
      text-decoration: none;
      font-weight: 600;
    }
    .flutter-hero-card {
      width: 100%;
      aspect-ratio: 16 / 12;
      max-height: 400px;
      border-radius: 16px;
      overflow: hidden;
      background: #fff;
      border: 1px solid #e2e8f0;
      box-shadow: 0 6px 20px rgba(15, 23, 42, 0.06);
      display: flex;
      align-items: center;
      justify-content: center;
    }
    .flutter-hero-card img {
      width: 100%;
      height: 100%;
      object-fit: contain;
      background: #fff;
    }
    .product-thumbs-row {
      display: flex;
      gap: 10px;
      overflow-x: auto;
      margin-top: 12px;
      padding-bottom: 4px;
      justify-content: center;
    }
    .product-thumb-item {
      width: 52px;
      height: 52px;
      border-radius: 12px;
      border: 2px solid transparent;
      background: #fff;
      cursor: pointer;
      overflow: hidden;
      flex-shrink: 0;
      box-shadow: 0 2px 6px rgba(0,0,0,0.06);
    }
    .product-thumb-item.active {
      border-color: #01417E;
    }
    .product-thumb-item img {
      width: 100%;
      height: 100%;
      object-fit: cover;
    }
    .flutter-actions-row {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 14px;
      margin-top: 18px;
    }
    .flutter-primary-btn {
      background: #01417E;
      color: #fff;
      border: none;
      border-radius: 12px;
      padding: 14px 16px;
      font-size: 16px;
      font-weight: 700;
      font-family: inherit;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 8px;
      text-decoration: none;
      cursor: pointer;
      box-shadow: 0 4px 12px rgba(1, 65, 126, 0.2);
      transition: transform 0.15s ease, opacity 0.15s ease;
    }
    .flutter-primary-btn:hover {
      opacity: 0.94;
      transform: translateY(-1px);
    }
    .flutter-section-heading {
      font-size: 17px;
      font-weight: 800;
      color: #0f172a;
      margin: 24px 0 6px;
    }
    .flutter-description-text {
      font-size: 14px;
      line-height: 1.75;
      color: #475569;
      margin-bottom: 16px;
      white-space: pre-line;
    }
    .flutter-variant-group {
      margin: 16px 0 4px;
    }
    .flutter-variant-label {
      font-size: 13.5px;
      font-weight: 700;
      color: #01417E;
      margin-bottom: 8px;
      display: block;
    }
    .flutter-variant-chips {
      display: flex;
      flex-wrap: wrap;
      gap: 8px;
    }
    .flutter-chip {
      padding: 7px 14px;
      border-radius: 10px;
      border: 1px solid #cbd5e1;
      background: #fff;
      color: #0f172a;
      font-size: 13px;
      font-weight: 600;
      cursor: pointer;
      font-family: inherit;
    }
    .flutter-chip.active {
      background: #01417E;
      color: #fff;
      border-color: #01417E;
    }
    .flutter-info-card {
      background: #fff;
      border: 1px solid #e2e8f0;
      border-radius: 12px;
      padding: 10px 12px;
      margin-bottom: 12px;
      display: flex;
      align-items: center;
      gap: 14px;
      box-shadow: 0 2px 6px rgba(15, 23, 42, 0.03);
    }
    .flutter-info-thumb {
      width: 60px;
      height: 60px;
      border-radius: 12px;
      border: 1px solid #e2e8f0;
      background: #f8fafc;
      overflow: hidden;
      flex-shrink: 0;
      display: flex;
      align-items: center;
      justify-content: center;
    }
    .flutter-info-thumb img {
      width: 100%;
      height: 100%;
      object-fit: cover;
    }
    .flutter-info-thumb.is-icon img {
      padding: 6px;
      object-fit: contain;
    }
    .flutter-info-body {
      flex: 1;
      min-width: 0;
    }
    .flutter-info-title {
      font-size: 15px;
      font-weight: 700;
      color: #0f172a;
      margin: 0 0 4px;
      line-height: 1.4;
    }
    .flutter-info-sub {
      font-size: 13px;
      color: #64748b;
      display: flex;
      align-items: center;
      gap: 8px;
      flex-wrap: wrap;
    }
    .flutter-price-text {
      font-size: 16px;
      font-weight: 800;
      color: #01417E;
    }
    .badge-pill {
      display: inline-flex;
      align-items: center;
      gap: 4px;
      padding: 3px 10px;
      border-radius: 50px;
      font-size: 11.5px;
      font-weight: 600;
    }
    .badge-stock-in { background: #dcfce7; color: #15803d; }
    .badge-stock-out { background: #fee2e2; color: #b91c1c; }
    .badge-brand { background: #f1f5f9; color: #475569; }
    .app-download-banner {
      background: linear-gradient(135deg, #01417E, #012b55);
      color: #fff;
      border-radius: 14px;
      padding: 18px 20px;
      margin-top: 24px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 16px;
      flex-wrap: wrap;
    }
    .app-download-text h3 { font-size: 16px; font-weight: 700; margin: 0 0 4px 0; }
    .app-download-text p { font-size: 12.5px; opacity: 0.85; margin: 0; }
    .app-download-btns { display: flex; gap: 8px; flex-wrap: wrap; }
    .app-badge-link {
      background: rgba(255,255,255,0.15);
      color: #fff;
      padding: 7px 14px;
      border-radius: 8px;
      text-decoration: none;
      font-size: 12.5px;
      font-weight: 600;
      border: 1px solid rgba(255,255,255,0.3);
      display: inline-flex;
      align-items: center;
      gap: 6px;
    }
  </style>

  <!-- Structured Data JSON-LD -->
  <script type="application/ld+json">
${jsonLdString}
  </script>
  </head>
  <body>

  <!-- App-Style Top Bar (Exact Match to Flutter ToolDetailsView AppBar) -->
  <header class="app-top-bar">
    <a href="${escapeHtml(productReturnUrl)}" class="app-bar-back" title="رجوع" aria-label="رجوع">
      <i class="fa-solid fa-arrow-right"></i>
      <span class="app-bar-back-label">رجوع</span>
    </a>
    <h1 class="app-bar-title">${name}</h1>
    <div class="app-bar-actions">
      <button type="button" id="shareProductBtn" class="app-bar-icon-btn" title="مشاركة">
        <i class="fa-solid fa-share-nodes"></i>
      </button>
    </div>
  </header>

  <script>
    (function () {
      var productReturnUrl = ${JSON.stringify(productReturnUrl)};
      // Internal navigation is recorded in sessionStorage, not in a crawlable URL parameter.
      var shouldUseHistoryBack = false;
      var navigationKey = 'shatiriInternalProductNavigation';
      try {
        var pendingNavigation = JSON.parse(sessionStorage.getItem(navigationKey) || 'null');
        sessionStorage.removeItem(navigationKey);
        if (pendingNavigation && typeof pendingNavigation.path === 'string') {
          var pendingPath = pendingNavigation.path;
          var currentPath = window.location.pathname;
          if (pendingPath.slice(-1) === '/') pendingPath = pendingPath.slice(0, -1);
          if (currentPath.slice(-1) === '/') currentPath = currentPath.slice(0, -1);
          var navigationAge = Date.now() - Number(pendingNavigation.at);
          shouldUseHistoryBack = pendingPath === currentPath && navigationAge >= 0 && navigationAge <= 30000;
        }
      } catch (e) {
        try { sessionStorage.removeItem(navigationKey); } catch (ignored) {}
      }

      var backLink = document.querySelector('.app-bar-back');
      if (backLink && shouldUseHistoryBack) {
        backLink.addEventListener('click', function (event) {
          event.preventDefault();
          if (window.history.length > 1) window.history.back();
          else window.location.href = productReturnUrl;
        });
      }

      if (!shouldUseHistoryBack) {
        try {
          // Keep a distinct category URL in native history for Android system Back.
          // Same-URL pushState entries may be ignored by some WhatsApp in-app browsers.
          var productPageUrl = window.location.href;
          history.replaceState({ ...(history.state || {}), shatiriProductBackTarget: true }, '', productReturnUrl);
          history.pushState({ shatiriProductBackGuard: true }, '', productPageUrl);
          window.addEventListener('popstate', function (event) {
            if (event.state && event.state.shatiriProductBackTarget) {
              window.location.replace(productReturnUrl);
            }
          });
        } catch (e) {}
      }
    })();
  </script>

  <!-- Product Detail Container (Exact Match to Flutter ToolDetailsView) -->
  <main class="flutter-product-shell">

    <!-- 1. Main Hero Image + Thumbnails -->
    <div class="flutter-hero-card">
      <img id="mainProductImg" src="${escapeHtml(mainImage)}" alt="${name}" onerror="this.onerror=null;this.src='/assets/images/logo.png'" />
    </div>
    ${thumbnailsHtml ? `<div class="product-thumbs-row">${thumbnailsHtml}</div>` : ''}

    <!-- 2. Side-by-side Primary Action Buttons (Add to Cart + Contact) -->
    <div class="flutter-actions-row">
      <button type="button" class="flutter-primary-btn" id="addToCartBtn">
        <span>أضف للسلة</span>
        <i class="fa-solid fa-cart-shopping"></i>
      </button>
      <a href="${whatsappHref}" target="_blank" class="flutter-primary-btn" id="whatsappOrderBtn">
        <span>تواصل</span>
        <i class="fa-solid fa-angles-left"></i>
      </a>
    </div>

    <!-- Optional SubTools & Colors Selectors -->
    <div class="flutter-variant-group" id="subToolsGroup" style="display: none;">
      <span class="flutter-variant-label">اختر النوع / المقاس:</span>
      <div class="flutter-variant-chips" id="subToolsChips"></div>
    </div>
    <div class="flutter-variant-group" id="colorsGroup" style="display: none;">
      <span class="flutter-variant-label">الألوان المتاحة:</span>
      <div class="flutter-variant-chips" id="colorsChips"></div>
    </div>

    <!-- 3. Section: تفاصيل الأداة -->
    <h2 class="flutter-section-heading">تفاصيل الأداة</h2>
    <p class="flutter-description-text" id="toolDesc">${description}</p>

    <!-- 4. Three Info Cards (Exact Match to Flutter ContainerToolDetail) -->
    <div>
      <!-- Card 1: Product Thumb + Name -->
      <div class="flutter-info-card">
        <div class="flutter-info-thumb">
          <img src="${escapeHtml(mainImage)}" alt="${name}" onerror="this.onerror=null;this.src='/assets/images/logo.png'" />
        </div>
        <div class="flutter-info-body">
          <h2 class="flutter-info-title" id="toolName">${name}</h2>
        </div>
      </div>

      <!-- Card 2: Category Icon + Category Name + Price -->
      <div class="flutter-info-card">
        <div class="flutter-info-thumb is-icon">
          <img src="${escapeHtml((tool.category && tool.category.image) ? tool.category.image : '/assets/images/logo.png')}" alt="${catName}" onerror="this.onerror=null;this.src='/assets/images/logo.png'" />
        </div>
        <div class="flutter-info-body">
          <div class="flutter-info-title">${catName}</div>
          <div class="flutter-info-sub">
            <span class="flutter-price-text"><span id="toolPrice">${formattedPrice}</span> ريال سعودي</span>
          </div>
        </div>
      </div>

      <!-- Card 3: Owner / Store Info -->
      <div class="flutter-info-card">
        <div class="flutter-info-thumb is-icon">
          <img src="/assets/images/logo.png" alt="شركة علي الشاطري التجارية" />
        </div>
        <div class="flutter-info-body">
          <div class="flutter-info-title">شركة علي الشاطري التجارية</div>
          <div class="flutter-info-sub">📍 ${location}</div>
        </div>
      </div>
    </div>

  </main>

  <span id="toolStock" style="display:none;"></span>

  <script src="/assets/js/firebase-config.js?v=9.9"></script>
  <script src="/assets/js/cart.js?v=9.9"></script>
  <nav class="mobile-bottom-nav product-bottom-nav" aria-label="التنقل الرئيسي">
    <a class="bottom-nav-tab" data-view="home" href="/" aria-label="الرئيسية">
      <span class="tab-icon"><i class="fa-solid fa-house"></i></span>
      <span>الرئيسية</span>
    </a>
    <a class="bottom-nav-tab" data-view="categories" href="/categories" aria-label="الأقسام">
      <span class="tab-icon"><i class="fa-solid fa-layer-group"></i></span>
      <span>الأقسام</span>
    </a>
    <a class="bottom-nav-tab" data-view="cart" href="/#view=cart" aria-label="السلة">
      <span class="tab-icon"><i class="fa-solid fa-cart-shopping"></i></span>
      <span class="bottom-nav-badge" style="display: none;">0</span>
      <span>السلة</span>
    </a>
    <a class="bottom-nav-tab" data-view="orders" href="/#view=orders" aria-label="طلباتي">
      <span class="tab-icon"><i class="fa-solid fa-receipt"></i></span>
      <span>طلباتي</span>
    </a>
  </nav>
  <script>
    (function () {
      function updateProductCartBadge() {
        var count = window.ShatiriCart && typeof window.ShatiriCart.getCount === 'function'
          ? window.ShatiriCart.getCount()
          : 0;
        document.querySelectorAll('.product-bottom-nav .bottom-nav-badge').forEach(function (badge) {
          badge.textContent = count > 99 ? '99+' : String(count);
          badge.style.display = count > 0 ? 'flex' : 'none';
        });
      }
      updateProductCartBadge();
      window.addEventListener('shatiri:cart-updated', updateProductCartBadge);
    })();
  </script>
  <script src="/assets/js/tool-hydrate.js?v=9.9"></script>
  <script>
    (function () {
      var currentTool = ${JSON.stringify(tool)};
      var selectedSubTool = null;
      var selectedColor = null;
      var thumbs = document.querySelectorAll('.product-thumb-item');
      var mainImg = document.getElementById('mainProductImg');
      thumbs.forEach(function (thumb) {
        thumb.addEventListener('click', function () {
          thumbs.forEach(function (t) { t.classList.remove('active'); });
          thumb.classList.add('active');
          var img = thumb.querySelector('img');
          if (img && mainImg) mainImg.src = img.src;
        });
      });

      if (Array.isArray(currentTool.subTools) && currentTool.subTools.length > 0) {
        var stGroup = document.getElementById('subToolsGroup');
        var stChips = document.getElementById('subToolsChips');
        if (stGroup && stChips) {
          stGroup.style.display = 'block';
          currentTool.subTools.forEach(function (st) {
            var btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'flutter-chip';
            btn.textContent = (st.name || '') + (st.price ? (' — ' + parseFloat(st.price).toFixed(2) + ' ر.س') : '');
            btn.addEventListener('click', function () {
              stChips.querySelectorAll('.flutter-chip').forEach(function (c) { c.classList.remove('active'); });
              btn.classList.add('active');
              selectedSubTool = st;
              if (st.price) {
                var pEl = document.getElementById('toolPrice');
                if (pEl) pEl.textContent = parseFloat(st.price).toFixed(2);
              }
            });
            stChips.appendChild(btn);
          });
        }
      }

      if (Array.isArray(currentTool.colors) && currentTool.colors.length > 0) {
        var colGroup = document.getElementById('colorsGroup');
        var colChips = document.getElementById('colorsChips');
        if (colGroup && colChips) {
          colGroup.style.display = 'block';
          currentTool.colors.forEach(function (col) {
            var btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'flutter-chip';
            btn.textContent = col;
            btn.addEventListener('click', function () {
              colChips.querySelectorAll('.flutter-chip').forEach(function (c) { c.classList.remove('active'); });
              btn.classList.add('active');
              selectedColor = col;
            });
            colChips.appendChild(btn);
          });
        }
      }

      var addBtn = document.getElementById('addToCartBtn');
      if (addBtn) {
        addBtn.addEventListener('click', function () {
          if (window.ShatiriCart) {
            window.ShatiriCart.addItem(currentTool, 1, { subTool: selectedSubTool, color: selectedColor });
            addBtn.innerHTML = '<span>✅ تمت الإضافة</span>';
            addBtn.style.background = '#10b981';
            setTimeout(function () {
              addBtn.innerHTML = '<span>أضف للسلة</span><i class="fa-solid fa-cart-shopping"></i>';
              addBtn.style.background = '';
            }, 2000);
          }
        });
      }

      var shareBtn = document.getElementById('shareProductBtn');
      if (shareBtn) {
        shareBtn.addEventListener('click', function () {
          var toolId = currentTool.id || '';
          var shareUrl = (window.ShatiriShare && typeof window.ShatiriShare.getToolShareUrl === 'function')
            ? window.ShatiriShare.getToolShareUrl(toolId)
            : '${canonicalUrl}';
          var shareText = (currentTool.name || '') + ' - السعر: ${formattedPrice} ر.س\\nشركة علي الشاطري التجارية';
          if (navigator.share) {
            navigator.share({ title: '${escapeHtml(pageTitle).replace(/'/g, "\\'")}', text: shareText, url: shareUrl }).catch(function () {});
          } else if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(shareUrl).then(function () {
              shareBtn.innerHTML = '<i class="fa-solid fa-check"></i>';
              setTimeout(function () { shareBtn.innerHTML = '<i class="fa-solid fa-share-nodes"></i>'; }, 2200);
            });
          } else {
            window.open('https://wa.me/?text=' + encodeURIComponent(shareText + '\\n' + shareUrl), '_blank');
          }
        });
      }
    })();
  </script>
  <script src="/assets/js/catalog-hydrate.js"></script>
  ${generateLongPressShareRuntime()}
</body>
</html>`;
}

function generatePageShareControls() {
  // Sharing is intentionally available only through long-press on the card/section.
  return '';
}

function generateLongPressShareRuntime() {
  return `<script>(function(){
    function share(url,title){
      if(navigator.share){navigator.share({title:title,text:'رابط '+title,url:url}).catch(function(e){if(e&&e.name==='AbortError')return;});}
      else{try{navigator.clipboard.writeText(url);}catch(e){window.prompt('انسخ الرابط:',url);}}
    }
    document.querySelectorAll('.category-subcategory-card-wrap,.empty-category-child-wrap,.category-hero,.empty-category-hero').forEach(function(card){
      var source=card.querySelector('[data-subcategory-share],[data-share-url]');
      var url=(source&&source.getAttribute('data-share-url'))||location.href;
      var title=(source&&source.getAttribute('data-share-title'))||document.title;
      var timer=null, handled=false;
      card.addEventListener('pointerdown',function(e){if(e.pointerType==='mouse')return;handled=false;clearTimeout(timer);timer=setTimeout(function(){handled=true;share(url,title);},600);},{passive:false});
      ['pointerup','pointercancel','pointerleave'].forEach(function(t){card.addEventListener(t,function(){clearTimeout(timer);},{passive:true});});
      card.addEventListener('click',function(e){if(handled){e.preventDefault();e.stopPropagation();handled=false;}},true);
      card.addEventListener('contextmenu',function(e){e.preventDefault();});
    });
  })();</script>`;
}

function generateCategoryHtml(category, categoryTools, allActiveCategories, allCategories = allActiveCategories) {
  const catId = category.id;
  const rawCatName = (category.name || 'قسم مواد البناء').trim();
  const catName = escapeHtml(rawCatName);
  const canonicalUrl = `${DOMAIN}/category/${encodeURIComponent(catId)}/`;
  const pageTitle = `${rawCatName} | مواد بناء وعوازل بجدة | الشاطري`;
  const categoryDescription = category.description || CATEGORY_DESCRIPTIONS[catId] || '';
  const rawMetaDesc = categoryDescription || `صفحة قسم ${rawCatName} من شركة علي الشاطري التجارية. تصفح المنتجات المسجلة وتفاصيلها.`;
  const metaDesc = rawMetaDesc.length > 160 ? `${rawMetaDesc.slice(0, 157).trim()}…` : rawMetaDesc;
  const rawCatImage = category.image || `${DOMAIN}/assets/images/logo.png`;
  const catImage = /^https?:\/\//i.test(rawCatImage) ? rawCatImage : `${DOMAIN}/${String(rawCatImage).replace(/^\/+/, '')}`;
  const subcategories = (Array.isArray(allCategories) ? allCategories : [])
    .filter(item => String(item.parentCategoryId || '') === String(catId) && String(item.id) !== String(catId));
  const showSubcategoriesOnly = !category.parentCategoryId && subcategories.length > 0;
  const subcategoriesHtml = subcategories.map(sub => {
    const image = sub.image || category.image || '/assets/images/logo.png';
    return `<a href="/category/${encodeURIComponent(sub.id)}/" class="sub-cat-card" data-subcategory-share data-share-url="${DOMAIN}/category/${encodeURIComponent(sub.id)}/" data-share-title="${escapeHtml(sub.name)}" style="text-decoration:none;color:inherit;">
      <img src="${escapeHtml(image)}" class="sub-cat-img" alt="${escapeHtml(sub.name)}" loading="lazy" onerror="this.src='/assets/images/logo.png'" />
      <div class="sub-cat-title">${escapeHtml(sub.name)}</div>
    </a>`;
  }).join('\n');

  // JSON-LD ItemList Schema
  const itemListElements = showSubcategoriesOnly
    ? subcategories.map((sub, idx) => ({
        "@type": "ListItem",
        "position": idx + 1,
        "url": `${DOMAIN}/category/${encodeURIComponent(sub.id)}/`,
        "name": sub.name || 'قسم فرعي'
      }))
    : categoryTools.map((t, idx) => ({
        "@type": "ListItem",
        "position": idx + 1,
        "url": `${DOMAIN}/tool/${encodeURIComponent(t.id)}/`,
        "name": t.name || 'منتج'
      }));

  const jsonLdObj = {
    "@context": "https://schema.org",
    "@graph": [
      {
        "@type": "CollectionPage",
        "name": rawCatName,
        "description": metaDesc,
        "url": canonicalUrl,
        "mainEntity": {
          "@type": "ItemList",
          "numberOfItems": showSubcategoriesOnly ? subcategories.length : categoryTools.length,
          "itemListElement": itemListElements
        }
      },
      {
        "@type": "BreadcrumbList",
        "itemListElement": [
          { "@type": "ListItem", "position": 1, "name": "الرئيسية", "item": `${DOMAIN}/` },
          { "@type": "ListItem", "position": 2, "name": "الأقسام", "item": `${DOMAIN}/categories` },
          { "@type": "ListItem", "position": 3, "name": rawCatName, "item": canonicalUrl }
        ]
      }
    ]
  };

  // Generate Product Cards HTML
  const productsGridHtml = (showSubcategoriesOnly ? [] : categoryTools).map(t => {
    const tId = t.id;
    const tName = escapeHtml((t.name || 'منتج').trim());
    const tPrice = parseFloat(t.price || 0).toFixed(2);
    const tImg = (Array.isArray(t.images) && t.images.length > 0) ? t.images[0] : (t.image || '/assets/images/logo.png');
    return `
      <div class="product-item-card" data-name="${tName}">
        <a href="/tool/${encodeURIComponent(tId)}/" class="product-card-link" onclick="if(event.button===0&&!event.metaKey&&!event.ctrlKey&&!event.shiftKey&&!event.altKey){try{sessionStorage.setItem('shatiriInternalProductNavigation',JSON.stringify({path:this.pathname,at:Date.now()}))}catch(e){}}">
          <div class="product-card-img-wrap">
            <img src="${escapeHtml(tImg)}" alt="${tName}" loading="lazy" onerror="this.src='/assets/images/logo.png'" />
          </div>
          <div class="product-card-body">
            <span class="product-card-cat">${catName}</span>
            <h3 class="product-card-title">${tName}</h3>
            <div class="product-card-bottom">
              <span class="product-card-price">${tPrice} <small>ر.س</small></span>
              <span class="product-card-btn">عرض التفاصيل ❯</span>
            </div>
          </div>
        </a>
      </div>`;
  }).join('\n');

  // Category navigation chips
  const otherCatsHtml = allActiveCategories.map(c => {
    const isActive = c.id === catId;
    return `<a href="/category/${encodeURIComponent(c.id)}/" class="category-chip${isActive ? ' active' : ''}">${escapeHtml(c.name)}</a>`;
  }).join('\n');

  return `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <script>
    if (location.hostname === 'www.alshatri.online' || location.hostname === 'shatiri-sa.web.app' || location.hostname === 'alshatiri-store-2026.web.app' || location.hostname === 'alshatiri-store-2026.firebaseapp.com') {
      location.replace('https://alshatri.online' + location.pathname + location.search + location.hash);
    }
  </script>
  <base href="/">
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no, viewport-fit=cover">
  <title>${escapeHtml(pageTitle)}</title>
  
  <meta name="description" content="${escapeHtml(metaDesc)}">
  <meta name="keywords" content="${catName}, مواد بناء, عوازل, شركة علي الشاطري التجارية, جدة, السعودية, توريد مشاريع">
  <meta name="author" content="شركة علي الشاطري التجارية">
  <meta name="theme-color" content="#01417E">
  <link rel="canonical" href="${canonicalUrl}">

  <!-- Open Graph -->
  <meta property="og:type" content="website">
  <meta property="og:title" content="${escapeHtml(pageTitle)}">
  <meta property="og:description" content="${escapeHtml(metaDesc)}">
  <meta property="og:image" content="${escapeHtml(catImage)}">
  <meta property="og:image:secure_url" content="${escapeHtml(catImage)}">
  <meta property="og:image:width" content="512">
  <meta property="og:image:height" content="512">
  <meta property="og:url" content="${canonicalUrl}">
  <meta property="og:site_name" content="شركة علي الشاطري التجارية">
  <meta name="twitter:card" content="summary">
  <meta name="twitter:title" content="${escapeHtml(pageTitle)}">
  <meta name="twitter:description" content="${escapeHtml(metaDesc)}">
  <meta name="twitter:image" content="${escapeHtml(catImage)}">

  <!-- Favicon -->
  <link rel="icon" type="image/png" href="/assets/images/logo.png">
  <link rel="apple-touch-icon" href="/assets/images/logo.png">

  <!-- CSS Stylesheet -->
  <link rel="stylesheet" href="/assets/css/style.css">

  <style>
    body {
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      background: #f8fafc;
    }
    .deep-header {
      background: #fff;
      padding: 14px 20px;
      border-bottom: 1px solid var(--border-color);
      display: flex;
      align-items: center;
      justify-content: space-between;
      position: sticky;
      top: 0;
      z-index: 100;
      box-shadow: 0 1px 3px rgba(0,0,0,0.05);
    }
    .deep-header-brand {
      display: flex;
      align-items: center;
      gap: 12px;
      text-decoration: none;
      color: var(--text-main);
    }
    .deep-header-logo {
      width: 42px;
      height: 42px;
      border-radius: 50%;
      object-fit: cover;
      border: 1px solid var(--border-color);
    }
    .deep-header-title {
      font-size: 16px;
      font-weight: 700;
      color: var(--primary);
      margin: 0;
    }
    .deep-header-sub {
      font-size: 11px;
      color: var(--text-muted);
      margin: 0;
    }
    .deep-header-actions {
      display: flex;
      align-items: center;
      gap: 10px;
    }
    .deep-header-btn {
      padding: 8px 14px;
      border-radius: 8px;
      font-size: 13px;
      font-weight: 600;
      text-decoration: none;
      transition: all 0.2s ease;
      display: inline-flex;
      align-items: center;
      gap: 6px;
    }
    .deep-header-btn-home {
      background: var(--primary-subtle);
      color: var(--primary);
    }
    .deep-header-btn-home:hover {
      background: var(--primary);
      color: #fff;
    }

    .category-page-container {
      max-width: 1200px;
      margin: 20px auto 50px;
      padding: 0 16px;
      width: 100%;
      flex: 1;
    }
    .breadcrumbs {
      display: flex;
      align-items: center;
      gap: 8px;
      font-size: 13px;
      color: var(--text-muted);
      margin-bottom: 16px;
      flex-wrap: wrap;
    }
    .breadcrumbs a {
      color: var(--primary);
      text-decoration: none;
    }
    .breadcrumbs a:hover {
      text-decoration: underline;
    }

    .category-hero {
      background: linear-gradient(135deg, #01417E, #012b55);
      color: #fff;
      border-radius: 16px;
      padding: 28px 24px;
      margin-bottom: 24px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 20px;
      flex-wrap: wrap;
    }
    .category-hero-text h1 {
      font-size: 26px;
      font-weight: 800;
      margin: 0 0 8px 0;
    }
    .category-hero-text p {
      font-size: 14px;
      opacity: 0.9;
      margin: 0;
      max-width: 600px;
      line-height: 1.6;
    }
    .category-badge-count {
      background: rgba(255,255,255,0.2);
      padding: 6px 14px;
      border-radius: 20px;
      font-size: 13px;
      font-weight: 600;
      border: 1px solid rgba(255,255,255,0.3);
      white-space: nowrap;
    }
    .cat-desc-box{margin-top:14px;background:#f4f9ff;border:1px solid #dbeafe;border-radius:12px;padding:12px 14px}
    .cat-desc-text{font-size:14px;line-height:1.85;color:#33465a}
    .cat-desc-text.clamped{display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
    .cat-desc-more{margin-top:6px;background:none;border:none;color:#0b5cad;font-size:13px;font-weight:800;cursor:pointer;padding:2px 0}

    .categories-chips-wrap {
      display: flex;
      gap: 8px;
      overflow-x: auto;
      padding-bottom: 12px;
      margin-bottom: 24px;
    }
    .category-chip {
      background: #fff;
      color: var(--text-main);
      border: 1px solid var(--border-color);
      padding: 8px 16px;
      border-radius: 20px;
      font-size: 13px;
      font-weight: 600;
      text-decoration: none;
      white-space: nowrap;
      transition: all 0.2s ease;
    }
    .category-chip:hover {
      border-color: var(--primary);
      color: var(--primary);
    }
    .category-chip.active {
      background: var(--primary);
      color: #fff;
      border-color: var(--primary);
    }

    .products-grid-container {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(210px, 1fr));
      gap: 16px;
    }
    @media (max-width: 540px) {
      .products-grid-container {
        grid-template-columns: repeat(2, 1fr);
        gap: 10px;
      }
    }

    .product-item-card {
      background: #fff;
      border-radius: 14px;
      border: 1px solid var(--border-color);
      overflow: hidden;
      transition: all 0.2s ease;
      display: flex;
      flex-direction: column;
    }
    .product-item-card:hover {
      transform: translateY(-3px);
      box-shadow: 0 8px 20px rgba(0,0,0,0.06);
      border-color: #c8e1fb;
    }
    .product-card-link {
      text-decoration: none;
      color: inherit;
      display: flex;
      flex-direction: column;
      height: 100%;
    }
    .product-card-img-wrap {
      width: 100%;
      height: 170px;
      background: #f8fafc;
      overflow: hidden;
      display: flex;
      align-items: center;
      justify-content: center;
      border-bottom: 1px solid var(--border-color);
    }
    @media (max-width: 540px) {
      .product-card-img-wrap {
        height: 130px;
      }
    }
    .product-card-img-wrap img {
      max-width: 90%;
      max-height: 90%;
      object-fit: contain;
      transition: transform 0.3s ease;
    }
    .product-item-card:hover .product-card-img-wrap img {
      transform: scale(1.05);
    }
    .product-card-body {
      padding: 12px;
      display: flex;
      flex-direction: column;
      flex: 1;
    }
    .product-card-cat {
      font-size: 11px;
      color: var(--primary);
      font-weight: 600;
      margin-bottom: 4px;
      display: block;
    }
    .product-card-title {
      font-size: 14px;
      font-weight: 700;
      color: var(--text-main);
      margin: 0 0 10px 0;
      line-height: 1.4;
      display: -webkit-box;
      -webkit-line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow: hidden;
      min-height: 38px;
    }
    @media (max-width: 540px) {
      .product-card-title {
        font-size: 13px;
        min-height: 34px;
      }
    }
    .product-card-bottom {
      margin-top: auto;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 6px;
      padding-top: 8px;
      border-top: 1px solid #f1f5f9;
    }
    .product-card-price {
      font-size: 16px;
      font-weight: 800;
      color: var(--primary);
    }
    .product-card-btn {
      font-size: 11px;
      font-weight: 600;
      color: var(--accent);
      white-space: nowrap;
    }
  </style>

  <!-- Structured Data JSON-LD -->
  <script type="application/ld+json">
${JSON.stringify(jsonLdObj, null, 2)}
  </script>
</head>
<body>

  <!-- Branded Header -->
  <header class="deep-header">
    <a href="/" class="deep-header-brand">
      <img src="/assets/images/logo.png" alt="الشاطري لمواد البناء" class="deep-header-logo" onerror="this.src='/assets/images/profile.png'" />
      <div>
        <span class="deep-header-title">الشاطري لمواد البناء</span>
        <p class="deep-header-sub">شركة علي الشاطري التجارية — جدة</p>
      </div>
    </a>
    <div class="deep-header-actions">
      <a href="/products/" class="deep-header-btn deep-header-btn-home">
        <span>📦 جميع المنتجات</span>
      </a>
      <a href="/" class="deep-header-btn deep-header-btn-home">
        <span>🏠 الرئيسية</span>
      </a>
    </div>
  </header>

  <!-- Main Container -->
  <main class="category-page-container">
    
    <!-- Breadcrumbs -->
    <nav class="breadcrumbs" aria-label="مسار التصفح">
      <a href="/">الرئيسية</a>
      <span>❯</span>
      <a href="/products/">جميع المنتجات</a>
      <span>❯</span>
      <span style="color: var(--text-main); font-weight: 600;">${catName}</span>
    </nav>

    <!-- Category Hero -->
    <div class="category-hero">
      <div class="category-hero-text">
        <h1>قسم ${catName}</h1>
        <p>${showSubcategoriesOnly ? `اختر أحد الأقسام الفرعية في قسم ${catName} لاستعراض مواده ومنتجاته.` : `استعرض صفحة قسم ${catName}، وتعرّف على الفئات والمنتجات المسجلة وتفاصيلها.`}</p>
      </div>
      <div class="category-badge-count">
        ${showSubcategoriesOnly ? `${subcategories.length} قسم فرعي` : `${categoryTools.length} منتج متوفر`}
      </div>
    </div>

    ${categoryDescription ? `<div class="cat-desc-box"><p class="cat-desc-text clamped" id="catDescText">${escapeHtml(categoryDescription)}</p><button type="button" class="cat-desc-more" onclick="toggleCatDesc()">عرض المزيد ▾</button></div>` : ''}

    ${showSubcategoriesOnly ? `
    <section id="main-category-subcategories" aria-labelledby="main-category-subcategories-title">
      <h2 id="main-category-subcategories-title" style="font-size:17px;font-weight:800;color:#0f172a;margin:24px 0 6px;">الأقسام الفرعية</h2>
      <div class="sub-categories-grid">${subcategoriesHtml}</div>
    </section>
    ` : `
    <!-- Category Chips -->
    <div class="categories-chips-wrap">
      <a href="/products/" class="category-chip">🏪 كافة الأقسام والمنتجات</a>
      ${otherCatsHtml}
    </div>

    <!-- Products Grid -->
    <div class="products-grid-container">
      ${productsGridHtml || '<p style="grid-column:1/-1;text-align:center;color:#64748b;padding:28px;">لا توجد منتجات مسجلة في هذا القسم حالياً.</p>'}
    </div>
    `}

  </main>

  <!-- Site Footer -->
  <footer class="site-footer" style="margin-top: auto;">
    <div class="footer-bottom">
      <div class="container footer-bottom-inner" style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px;">
        <div>
          <span>© 2026 شركة علي الشاطري التجارية. جميع الحقوق محفوظة.</span>
        </div>
        <div style="display: flex; gap: 16px;">
          <a href="/products/" style="color: rgba(255,255,255,0.85); text-decoration: none; font-size: 13px;">جميع المنتجات</a>
          <a href="/" style="color: rgba(255,255,255,0.85); text-decoration: none; font-size: 13px;">الرئيسية</a>
          <a href="https://wa.me/966573166318" target="_blank" style="color: #25D366; text-decoration: none; font-size: 13px;">خدمة العملاء واتساب</a>
        </div>
      </div>
    </div>
  </footer>

  <script>
    function toggleCatDesc(){
      var t=document.getElementById('catDescText');
      var b=document.querySelector('.cat-desc-more');
      if(!t||!b) return;
      var clamped=t.classList.toggle('clamped');
      b.textContent=clamped?'عرض المزيد ▾':'عرض أقل ▴';
    }
  </script>
  <script src="/assets/js/catalog-hydrate.js"></script>
${generateLongPressShareRuntime()}</body>
</html>`;
}



function generateEmptyCategoryHtml(category, childCategories, parentCategory = null) {
  const rawCatName = String(category.name || 'قسم مواد البناء').trim();
  const catName = escapeHtml(rawCatName);
  const canonicalUrl = `${DOMAIN}/category/${encodeURIComponent(category.id)}/`;
  const categoryBrowsePath = parentCategory
    ? `/categories?mainCatId=${encodeURIComponent(parentCategory.id)}&subCatId=${encodeURIComponent(category.id)}`
    : `/categories?mainCatId=${encodeURIComponent(category.id)}`;
  const catImage = absoluteAssetUrl(category.image || category.imageUrl || '');
  const children = Array.isArray(childCategories) ? childCategories : [];
  const pageTitle = children.length
    ? `${rawCatName} | الأقسام الفرعية | الشاطري`
    : `${rawCatName} | الشاطري`;
  const metaDesc = children.length
    ? `اختر قسمًا فرعيًا من أقسام ${rawCatName} لعرض المنتجات المتوفرة لدى شركة علي الشاطري التجارية.`
    : `لا توجد منتجات منشورة حاليًا في قسم ${rawCatName} لدى شركة علي الشاطري التجارية.`;
  const categoryRedirect = parentCategory ? categoryAppRedirectScript(categoryBrowsePath) : '';
  const shareControls = generatePageShareControls(canonicalUrl, rawCatName);
  const childCards = children.map(child => {
    const childName = escapeHtml(child.name || child.categoryName || 'قسم فرعي');
    const childUrl = `/category/${encodeURIComponent(child.id)}/`;
    const childCanonicalUrl = `${DOMAIN}${childUrl}`;
    const childImage = absoluteAssetUrl(child.image || child.imageUrl || '');
    return `<div class="empty-category-child-wrap"><a class="empty-category-child-card" data-subcategory-share data-share-url="${escapeHtml(childCanonicalUrl)}" data-share-title="${childName}" href="${childUrl}">
      <img src="${escapeHtml(childImage)}" alt="${childName}" loading="lazy">
      <span class="empty-category-child-copy"><strong>${childName}</strong></span>
    </a></div>`;
  }).join('\n');
  const parentCanonical = parentCategory ? `${DOMAIN}/category/${encodeURIComponent(parentCategory.id)}/` : '';
  const parentCrumb = parentCategory
    ? `<span class="search-breadcrumb-sep">❮</span><a class="search-breadcrumb-link" href="/category/${encodeURIComponent(parentCategory.id)}/">${escapeHtml(parentCategory.name || 'القسم الرئيسي')}</a>`
    : '';
  const breadcrumbItems = [
    { '@type': 'ListItem', position: 1, name: 'الرئيسية', item: `${DOMAIN}/` },
    { '@type': 'ListItem', position: 2, name: 'الأقسام', item: `${DOMAIN}/category/` },
    ...(parentCategory ? [{ '@type': 'ListItem', position: 3, name: parentCategory.name || 'القسم الرئيسي', item: parentCanonical }] : []),
    { '@type': 'ListItem', position: parentCategory ? 4 : 3, name: rawCatName, item: canonicalUrl }
  ];
  const schema = {
    '@context': 'https://schema.org',
    '@graph': [
      {
        '@type': 'CollectionPage',
        name: rawCatName,
        description: metaDesc,
        url: canonicalUrl,
        image: catImage,
        mainEntity: {
          '@type': 'ItemList',
          numberOfItems: children.length,
          itemListElement: children.map((child, index) => ({
            '@type': 'ListItem',
            position: index + 1,
            name: child.name || child.categoryName || 'قسم فرعي',
            url: `${DOMAIN}/category/${encodeURIComponent(child.id)}/`
          }))
        }
      },
      { '@type': 'BreadcrumbList', itemListElement: breadcrumbItems }
    ]
  };
  const childrenContent = children.length
    ? `<h2 class="empty-category-section-title">الأقسام الفرعية</h2><div class="empty-category-child-grid">${childCards}</div>`
    : `<section class="empty-category-empty-state"><h2>لا توجد منتجات منشورة في هذا القسم حاليًا</h2><p>يمكنك الرجوع إلى القسم الرئيسي واختيار قسم فرعي آخر.</p>${parentCategory ? `<a href="/category/${encodeURIComponent(parentCategory.id)}/">العودة إلى ${escapeHtml(parentCategory.name || 'القسم الرئيسي')}</a>` : ''}</section>`;

  return `<!doctype html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${escapeHtml(pageTitle)}</title><meta name="description" content="${escapeHtml(metaDesc)}"><meta name="robots" content="noindex,follow,max-image-preview:large"><link rel="canonical" href="${canonicalUrl}"><meta property="og:type" content="website"><meta property="og:title" content="${escapeHtml(pageTitle)}"><meta property="og:description" content="${escapeHtml(metaDesc)}"><meta property="og:url" content="${canonicalUrl}"><meta property="og:image" content="${escapeHtml(catImage)}"><meta property="og:image:secure_url" content="${escapeHtml(catImage)}"><meta property="og:image:alt" content="${catName}"><meta property="og:site_name" content="شركة علي الشاطري التجارية"><meta name="twitter:card" content="summary_large_image"><meta name="twitter:title" content="${escapeHtml(pageTitle)}"><meta name="twitter:description" content="${escapeHtml(metaDesc)}"><meta name="twitter:image" content="${escapeHtml(catImage)}">${categoryRedirect}<link rel="stylesheet" href="/assets/css/style.css"><script type="application/ld+json">${JSON.stringify(schema)}</script><style>body{padding:0;background:#f8fafc}.empty-category-page{max-width:1100px;margin:22px auto;padding:0 16px 44px}.empty-category-breadcrumb{display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin:0 0 16px;font-size:13px}.empty-category-breadcrumb a{color:#01417e;text-decoration:none}.empty-category-hero{display:flex;align-items:center;gap:10px;flex-wrap:wrap;background:#fff;border:1px solid #dbeafe;border-radius:14px;padding:10px 12px;box-shadow:0 3px 10px rgba(1,65,126,.05)}.empty-category-hero-image{width:58px;height:58px;flex:0 0 58px;object-fit:contain;border:1px solid #e2e8f0;border-radius:10px;background:#fff;padding:5px}.empty-category-summary{flex:1;min-width:150px}.empty-category-summary h1{margin:0 0 3px;color:#01417e;font-size:18px;font-weight:800}.empty-category-summary p{margin:0;color:#475569;line-height:1.45;font-size:12px;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}.empty-category-summary-count{display:inline-block;margin-top:4px;padding:3px 8px;border-radius:999px;background:#eff6ff;color:#01417e;font-size:11px;font-weight:700}.empty-category-share{flex:0 0 auto}.empty-category-share .page-share-controls{gap:5px!important}.empty-category-share .page-share-button,.empty-category-share .page-copy-button{padding:5px 8px!important;font-size:11px!important}.empty-category-section-title{margin:16px 0 10px;color:#01417e;font-size:17px}.empty-category-child-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px;max-width:680px}.empty-category-child-wrap{min-width:0;display:flex;flex-direction:column;gap:7px}.empty-category-child-card{display:flex;min-width:0;flex-direction:column;align-items:stretch;gap:7px;aspect-ratio:4/5;padding:7px;overflow:hidden;border:1px solid #e2e8f0;border-radius:12px;background:#fff;color:#172033;text-decoration:none;box-shadow:0 2px 7px rgba(15,23,42,.04)}.empty-category-child-card:hover{border-color:#93c5fd;box-shadow:0 5px 14px rgba(1,65,126,.09)}.empty-category-child-card img{width:100%;height:76%;object-fit:cover;border-radius:8px;background:#f8fafc}.empty-category-child-copy{display:flex;min-height:0;flex-direction:column;align-items:center;justify-content:center;overflow:hidden;text-align:center;padding:0 3px}.empty-category-child-copy strong{font-size:14px;line-height:1.35;color:#01417e;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}.category-subcategory-share{min-height:34px;padding:5px 8px;border:1px solid #bfdbfe;border-radius:999px;background:#eff6ff;color:#01417e;font:inherit;font-size:12px;font-weight:700;cursor:pointer}.category-subcategory-feedback,.empty-category-child-feedback{min-height:15px;color:#065f46;font-size:11px;text-align:center}.empty-category-empty-state{margin-top:20px;padding:22px;border:1px solid #e2e8f0;border-radius:14px;background:#fff;text-align:center}.empty-category-empty-state h2{margin:0;color:#01417e;font-size:17px}.empty-category-empty-state p{color:#64748b}.empty-category-empty-state a{display:inline-block;margin-top:8px;color:#01417e;font-weight:700;text-decoration:none}@media(max-width:540px){.empty-category-page{margin-top:14px}.empty-category-hero{gap:8px;padding:9px 10px}.empty-category-hero-image{width:52px;height:52px;flex-basis:52px}.empty-category-summary{min-width:0}.empty-category-summary h1{font-size:16px}.empty-category-summary p{font-size:11px;-webkit-line-clamp:1}.empty-category-share{flex-basis:100%;margin-top:1px}.empty-category-child-grid{grid-template-columns:repeat(2,minmax(0,1fr))}}.direct-main-category-page .deep-header{display:none}.direct-main-category-page .empty-category-breadcrumb{display:none}.direct-main-category-page .empty-category-page{margin-top:14px}.direct-main-category-page .empty-category-hero{margin-top:0;padding:9px 10px}.direct-main-category-page .empty-category-summary p,.direct-main-category-page .empty-category-share{display:none}.direct-main-category-page .empty-category-hero-image{width:56px;height:56px;flex-basis:56px}.direct-main-category-page .empty-category-section-title{margin-top:14px}.direct-main-category-page .category-subcategory-share,.direct-main-category-page .empty-category-child-feedback{display:none}.direct-main-category-page .empty-category-child-grid{margin-top:0}</style></head><body class="${parentCategory ? '' : 'direct-main-category-page'}"><header class="deep-header"><a href="/" class="deep-header-brand"><img src="/assets/images/logo.png" alt="الشاطري" class="deep-header-logo"><span class="deep-header-title">شركة علي الشاطري التجارية</span></a><a href="/category/" class="deep-header-btn deep-header-btn-home">الأقسام</a></header><main class="empty-category-page"><nav class="empty-category-breadcrumb"><a href="/">الرئيسية</a><span>❮</span><a href="/category/">الأقسام</a>${parentCrumb}<span>❮</span><span>${catName}</span></nav><section class="empty-category-hero"><img class="empty-category-hero-image" src="${escapeHtml(catImage)}" alt="صورة ${catName}" onerror="this.onerror=null;this.src='/assets/images/logo.png'"><div class="empty-category-summary"><h1>${catName}</h1><p>${escapeHtml(metaDesc)}</p><span class="empty-category-summary-count">${children.length} قسم فرعي</span></div><div class="empty-category-share">${shareControls}</div></section>${childrenContent}</main><footer class="site-footer"><div class="footer-bottom"><div class="container footer-bottom-inner"><span>© 2026 شركة علي الشاطري التجارية. جميع الحقوق محفوظة.</span></div></div></footer>${generateLongPressShareRuntime()}</body></html>`;
}

// Generate the complete HTML page for all products under /products/index.html
function generateAllProductsHtml(tools, activeCategories) {
  const canonicalUrl = `${DOMAIN}/products/`;
  const pageTitle = `جميع منتجات ومواد البناء والتشييد | شركة علي الشاطري لمواد البناء`;
  const metaDesc = `دليل شامل لجميع منتجات ومواد البناء والعوازل والسباكة والكهرباء والجبس بورد والإيبوكسي (${tools.length} منتج متوفر) من شركة علي الشاطري التجارية بجدة. أسعار جملة وتجزئة.`;

  // JSON-LD ItemList Schema
  const itemListElements = tools.slice(0, 100).map((t, idx) => ({
    "@type": "ListItem",
    "position": idx + 1,
    "url": `${DOMAIN}/tool/${encodeURIComponent(t.id)}/`,
    "name": t.name || 'منتج'
  }));

  const jsonLdObj = {
    "@context": "https://schema.org",
    "@type": "CollectionPage",
    "name": "جميع منتجات ومواد البناء والتشييد",
    "description": metaDesc,
    "url": canonicalUrl,
    "mainEntity": {
      "@type": "ItemList",
      "numberOfItems": tools.length,
      "itemListElement": itemListElements
    }
  };

  // Generate Category navigation chips
  const categoriesChipsHtml = activeCategories.map(c => `
    <a href="/category/${encodeURIComponent(c.id)}/" class="category-chip" data-cat-id="${escapeHtml(c.id)}">
      ${escapeHtml(c.name)} <span class="chip-count">(${c.count})</span>
    </a>
  `).join('\n');

  // Generate Product Cards HTML for ALL products
  const productsGridHtml = tools.map(t => {
    const tId = t.id;
    const tName = escapeHtml((t.name || 'منتج ومواد بناء').trim());
    const tPrice = parseFloat(t.price || 0).toFixed(2);
    const catName = escapeHtml((t.category && t.category.name) ? t.category.name.trim() : 'مواد بناء');
    const catId = (t.category && t.category.id) ? t.category.id : '';
    const tImg = (Array.isArray(t.images) && t.images.length > 0) ? t.images[0] : (t.image || '/assets/images/logo.png');

    return `
      <div class="product-item-card" data-name="${tName}" data-cat="${escapeHtml(catId)}">
        <a href="/tool/${encodeURIComponent(tId)}/" class="product-card-link" onclick="if(event.button===0&&!event.metaKey&&!event.ctrlKey&&!event.shiftKey&&!event.altKey){try{sessionStorage.setItem('shatiriInternalProductNavigation',JSON.stringify({path:new URL(this.href,location.href).pathname,at:Date.now()}))}catch(e){}}">
          <div class="product-card-img-wrap">
            <img src="${escapeHtml(tImg)}" alt="${tName}" loading="lazy" onerror="this.src='/assets/images/logo.png'" />
          </div>
          <div class="product-card-body">
            <span class="product-card-cat">${catName}</span>
            <h3 class="product-card-title">${tName}</h3>
            <div class="product-card-bottom">
              <span class="product-card-price">${tPrice} <small>ر.س</small></span>
              <span class="product-card-btn">عرض التفاصيل ❯</span>
            </div>
          </div>
        </a>
      </div>`;
  }).join('\n');

  return `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <script>
    if (location.hostname === 'www.alshatri.online' || location.hostname === 'shatiri-sa.web.app' || location.hostname === 'alshatiri-store-2026.web.app' || location.hostname === 'alshatiri-store-2026.firebaseapp.com') {
      location.replace('https://alshatri.online' + location.pathname + location.search + location.hash);
    }
  </script>
  <base href="/">
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no, viewport-fit=cover">
  <title>${escapeHtml(pageTitle)}</title>
  
  <meta name="description" content="${escapeHtml(metaDesc)}">
  <meta name="keywords" content="جميع منتجات مواد البناء, عوازل مائية, عوازل حرارية, سباكة, كهرباء, جبس بورد, إيبوكسي, شركة علي الشاطري التجارية, جدة, السعودية">
  <meta name="author" content="شركة علي الشاطري التجارية">
  <meta name="theme-color" content="#01417E">
  <link rel="canonical" href="${canonicalUrl}">

  <!-- Open Graph -->
  <meta property="og:type" content="website">
  <meta property="og:title" content="${escapeHtml(pageTitle)}">
  <meta property="og:description" content="${escapeHtml(metaDesc)}">
  <meta property="og:image" content="${DOMAIN}/assets/images/logo.png">
  <meta property="og:image:secure_url" content="${DOMAIN}/assets/images/logo.png">
  <meta property="og:image:type" content="image/png">
  <meta property="og:image:width" content="512">
  <meta property="og:image:height" content="512">
  <meta property="og:url" content="${canonicalUrl}">
  <meta property="og:site_name" content="شركة علي الشاطري التجارية">
  <meta name="twitter:card" content="summary">
  <meta name="twitter:title" content="${escapeHtml(pageTitle)}">
  <meta name="twitter:description" content="${escapeHtml(metaDesc)}">
  <meta name="twitter:image" content="${DOMAIN}/assets/images/logo.png">

  <!-- Favicon -->
  <link rel="icon" type="image/png" href="/assets/images/logo.png">
  <link rel="apple-touch-icon" href="/assets/images/logo.png">

  <!-- CSS Stylesheet -->
  <link rel="stylesheet" href="/assets/css/style.css">

  <style>
    body {
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      background: #f8fafc;
    }
    .deep-header {
      background: #fff;
      padding: 14px 20px;
      border-bottom: 1px solid var(--border-color);
      display: flex;
      align-items: center;
      justify-content: space-between;
      position: sticky;
      top: 0;
      z-index: 100;
      box-shadow: 0 1px 3px rgba(0,0,0,0.05);
    }
    .deep-header-brand {
      display: flex;
      align-items: center;
      gap: 12px;
      text-decoration: none;
      color: var(--text-main);
    }
    .deep-header-logo {
      width: 42px;
      height: 42px;
      border-radius: 50%;
      object-fit: cover;
      border: 1px solid var(--border-color);
    }
    .deep-header-title {
      font-size: 16px;
      font-weight: 700;
      color: var(--primary);
      margin: 0;
    }
    .deep-header-sub {
      font-size: 11px;
      color: var(--text-muted);
      margin: 0;
    }
    .deep-header-actions {
      display: flex;
      align-items: center;
      gap: 10px;
    }
    .deep-header-btn {
      padding: 8px 14px;
      border-radius: 8px;
      font-size: 13px;
      font-weight: 600;
      text-decoration: none;
      transition: all 0.2s ease;
      display: inline-flex;
      align-items: center;
      gap: 6px;
    }
    .deep-header-btn-home {
      background: var(--primary-subtle);
      color: var(--primary);
    }
    .deep-header-btn-home:hover {
      background: var(--primary);
      color: #fff;
    }

    .products-page-container {
      max-width: 1320px;
      margin: 20px auto 60px;
      padding: 0 16px;
      width: 100%;
      flex: 1;
    }
    .breadcrumbs {
      display: flex;
      align-items: center;
      gap: 8px;
      font-size: 13px;
      color: var(--text-muted);
      margin-bottom: 16px;
      flex-wrap: wrap;
    }
    .breadcrumbs a {
      color: var(--primary);
      text-decoration: none;
    }
    .breadcrumbs a:hover {
      text-decoration: underline;
    }

    .products-hero {
      background: linear-gradient(135deg, #01417E, #012b55);
      color: #fff;
      border-radius: 16px;
      padding: 28px 24px;
      margin-bottom: 24px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 20px;
      flex-wrap: wrap;
    }
    .products-hero h1 {
      font-size: 26px;
      font-weight: 800;
      margin: 0 0 8px 0;
    }
    .products-hero p {
      font-size: 14px;
      opacity: 0.9;
      margin: 0;
      max-width: 650px;
      line-height: 1.6;
    }
    .products-badge-count {
      background: rgba(255,255,255,0.2);
      padding: 8px 18px;
      border-radius: 20px;
      font-size: 14px;
      font-weight: 700;
      border: 1px solid rgba(255,255,255,0.3);
      white-space: nowrap;
    }

    .search-filter-panel {
      background: #fff;
      border: 1px solid var(--border-color);
      border-radius: 14px;
      padding: 16px;
      margin-bottom: 24px;
      box-shadow: 0 2px 8px rgba(0,0,0,0.03);
    }
    .search-input-box {
      position: relative;
      margin-bottom: 14px;
    }
    .search-input-box input {
      width: 100%;
      padding: 12px 42px 12px 16px;
      border: 1.5px solid var(--border-color);
      border-radius: 10px;
      font-size: 14px;
      font-family: inherit;
      outline: none;
      transition: border-color 0.2s;
    }
    .search-input-box input:focus {
      border-color: var(--primary);
    }
    .search-icon {
      position: absolute;
      right: 14px;
      top: 50%;
      transform: translateY(-50%);
      font-size: 16px;
      color: var(--text-muted);
    }

    .categories-chips-wrap {
      display: flex;
      gap: 8px;
      overflow-x: auto;
      padding-bottom: 6px;
    }
    .category-chip {
      background: #f8fafc;
      color: var(--text-main);
      border: 1px solid var(--border-color);
      padding: 7px 14px;
      border-radius: 20px;
      font-size: 12.5px;
      font-weight: 600;
      text-decoration: none;
      white-space: nowrap;
      transition: all 0.2s ease;
      display: inline-flex;
      align-items: center;
      gap: 4px;
    }
    .category-chip:hover {
      border-color: var(--primary);
      color: var(--primary);
      background: #fff;
    }
    .chip-count {
      font-size: 11px;
      opacity: 0.7;
    }

    .products-grid-container {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(210px, 1fr));
      gap: 16px;
    }
    @media (max-width: 540px) {
      .products-grid-container {
        grid-template-columns: repeat(2, 1fr);
        gap: 10px;
      }
    }

    .product-item-card {
      background: #fff;
      border-radius: 14px;
      border: 1px solid var(--border-color);
      overflow: hidden;
      transition: all 0.2s ease;
      display: flex;
      flex-direction: column;
    }
    .product-item-card:hover {
      transform: translateY(-3px);
      box-shadow: 0 8px 20px rgba(0,0,0,0.06);
      border-color: #c8e1fb;
    }
    .product-card-link {
      text-decoration: none;
      color: inherit;
      display: flex;
      flex-direction: column;
      height: 100%;
    }
    .product-card-img-wrap {
      width: 100%;
      height: 170px;
      background: #f8fafc;
      overflow: hidden;
      display: flex;
      align-items: center;
      justify-content: center;
      border-bottom: 1px solid var(--border-color);
    }
    @media (max-width: 540px) {
      .product-card-img-wrap {
        height: 130px;
      }
    }
    .product-card-img-wrap img {
      max-width: 90%;
      max-height: 90%;
      object-fit: contain;
      transition: transform 0.3s ease;
    }
    .product-item-card:hover .product-card-img-wrap img {
      transform: scale(1.05);
    }
    .product-card-body {
      padding: 12px;
      display: flex;
      flex-direction: column;
      flex: 1;
    }
    .product-card-cat {
      font-size: 11px;
      color: var(--primary);
      font-weight: 600;
      margin-bottom: 4px;
      display: block;
    }
    .product-card-title {
      font-size: 14px;
      font-weight: 700;
      color: var(--text-main);
      margin: 0 0 10px 0;
      line-height: 1.4;
      display: -webkit-box;
      -webkit-line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow: hidden;
      min-height: 38px;
    }
    @media (max-width: 540px) {
      .product-card-title {
        font-size: 13px;
        min-height: 34px;
      }
    }
    .product-card-bottom {
      margin-top: auto;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 6px;
      padding-top: 8px;
      border-top: 1px solid #f1f5f9;
    }
    .product-card-price {
      font-size: 16px;
      font-weight: 800;
      color: var(--primary);
    }
    .product-card-btn {
      font-size: 11px;
      font-weight: 600;
      color: var(--accent);
      white-space: nowrap;
    }
  </style>

  <!-- Structured Data JSON-LD -->
  <script type="application/ld+json">
${JSON.stringify(jsonLdObj, null, 2)}
  </script>
</head>
<body>

  <!-- Branded Header -->
  <header class="deep-header">
    <a href="/" class="deep-header-brand">
      <img src="/assets/images/logo.png" alt="الشاطري لمواد البناء" class="deep-header-logo" onerror="this.src='/assets/images/profile.png'" />
      <div>
        <span class="deep-header-title">الشاطري لمواد البناء</span>
        <p class="deep-header-sub">شركة علي الشاطري التجارية — جدة</p>
      </div>
    </a>
    <div class="deep-header-actions">
      <a href="/" class="deep-header-btn deep-header-btn-home">
        <span>🏠 الرئيسية</span>
      </a>
      <a href="https://wa.me/966573166318" target="_blank" class="deep-header-btn deep-header-btn-home" style="color: #25D366;">
        <span>💬 واتساب</span>
      </a>
    </div>
  </header>

  <!-- Main Container -->
  <main class="products-page-container">
    
    <!-- Breadcrumbs -->
    <nav class="breadcrumbs" aria-label="مسار التصفح">
      <a href="/">الرئيسية</a>
      <span>❯</span>
      <span style="color: var(--text-main); font-weight: 600;">جميع المنتجات</span>
    </nav>

    <!-- Hero -->
    <div class="products-hero">
      <div>
        <h1>جميع منتجات الشاطري لمواد البناء</h1>
        <p>تصفح الدليل الكامل لكافة مواد البناء والتشييد، العوازل المائية والحرارية، مستلزمات السباكة والكهرباء، الجبس بورد والإيبوكسيات بجدة والمملكة.</p>
      </div>
      <div class="products-badge-count">
        ${tools.length} منتج متوفر
      </div>
    </div>

    <!-- Search & Filters Panel -->
    <div class="search-filter-panel">
      <div class="search-input-box">
        <span class="search-icon">🔍</span>
        <input type="text" id="liveSearchInput" placeholder="ابحث مباشرة عن أي منتج أو أداة أو مادة..." />
      </div>
      <div class="categories-chips-wrap">
        <span style="font-size: 12px; color: var(--text-muted); align-self: center; white-space: nowrap; margin-left: 6px;">الأقسام:</span>
        ${categoriesChipsHtml}
      </div>
    </div>

    <!-- Products Grid -->
    <div class="products-grid-container" id="productsGrid">
      ${productsGridHtml}
    </div>

  </main>

  <!-- Site Footer -->
  <footer class="site-footer" style="margin-top: auto;">
    <div class="footer-bottom">
      <div class="container footer-bottom-inner" style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px;">
        <div>
          <span>© 2026 شركة علي الشاطري التجارية. جميع الحقوق محفوظة.</span>
        </div>
        <div style="display: flex; gap: 16px;">
          <a href="/products/" style="color: rgba(255,255,255,0.85); text-decoration: none; font-size: 13px;">جميع المنتجات</a>
          <a href="/" style="color: rgba(255,255,255,0.85); text-decoration: none; font-size: 13px;">الرئيسية</a>
          <a href="https://wa.me/966573166318" target="_blank" style="color: #25D366; text-decoration: none; font-size: 13px;">خدمة العملاء واتساب</a>
        </div>
      </div>
    </div>
  </footer>

  <script>
    (function () {
      var searchInput = document.getElementById('liveSearchInput');
      var cards = document.querySelectorAll('.product-item-card');
      if (searchInput) {
        searchInput.addEventListener('input', function () {
          var query = this.value.toLowerCase().trim();
          cards.forEach(function (card) {
            var name = (card.getAttribute('data-name') || '').toLowerCase();
            if (!query || name.indexOf(query) !== -1) {
              card.style.display = '';
            } else {
              card.style.display = 'none';
            }
          });
        });
      }
    })();
  </script>
  <script src="/assets/js/catalog-hydrate.js"></script>
</body>
</html>`;
}

function normalizeCompanyName(value) {
  return String(value || '').toLowerCase().replace(/[\u064B-\u065F\u0670]/g, '')
    .replace(/[أإآٱ]/g, 'ا').replace(/ة/g, 'ه').replace(/ى/g, 'ي')
    .replace(/[-_]/g, ' ').replace(/\s+/g, ' ').trim();
}

function absoluteAssetUrl(value) {
  const image = String(value || '').trim();
  if (!image) return `${DOMAIN}/assets/images/logo.png`;
  return /^https?:\/\//i.test(image) ? image : `${DOMAIN}${image.startsWith('/') ? '' : '/'}${image}`;
}

function categoryAppRedirectScript(path) {
  const target = JSON.stringify(path);
  return `<script>(function(){var ua=navigator.userAgent||'';if(/(?:bot|crawler|spider|facebookexternalhit|whatsapp|telegram|twitter|linkedin|pinterest|slack|discord|preview|google|bing|yandex)/i.test(ua))return;window.location.replace(${target});})();</script>`;
}

function isToolForCompany(tool, company) {
  if (tool.companyId && company.id && String(tool.companyId) === String(company.id)) return true;
  const toolName = normalizeCompanyName(tool.companyName);
  const companyName = normalizeCompanyName(company.name || company.companyName);
  return Boolean(toolName && companyName && (toolName === companyName || toolName.includes(companyName) || companyName.includes(toolName)));
}

function generateDirectoryHtml(type, items) {
  const isCompany = type === 'company';
  const title = isCompany ? 'الشركات والعلامات التجارية' : 'أقسام مواد البناء';
  const pathPrefix = isCompany ? '/company/' : '/category/';
  const description = isCompany
    ? 'تصفح صفحات الشركات والعلامات التجارية ومنتجاتها لدى شركة علي الشاطري التجارية.'
    : 'تصفح الأقسام المتخصصة لمواد البناء والعوازل والسباكة والكهرباء.';
  const itemPath = item => {
    if (isCompany) return `${pathPrefix}${encodeURIComponent(item.id)}/`;
    return `${pathPrefix}${encodeURIComponent(item.id)}/`;
  };
  const cards = items.map(item => {
    const label = escapeHtml(item.name || item.companyName || 'قسم');
    const image = absoluteAssetUrl(isCompany ? (item.image || item.imageUrl || item.logo || item.logoUrl || item.photoUrl) : item.image);
    return `<a class="directory-card" href="${escapeHtml(itemPath(item))}"><img src="${escapeHtml(image)}" alt="${label}" loading="lazy"><span><strong>${label}</strong><small class="${isCompany ? 'company-product-count' : ''}">${isCompany ? `${item.productCount || 0} منتج` : `${item.count || 0} منتج`}</small></span></a>`;
  }).join('\n');
  const canonical = `${DOMAIN}${pathPrefix}`;
  const schema = { '@context': 'https://schema.org', '@type': 'CollectionPage', name: title, description, url: canonical, mainEntity: { '@type': 'ItemList', numberOfItems: items.length, itemListElement: items.map((item, i) => ({ '@type': 'ListItem', position: i + 1, name: item.name || item.companyName, url: `${DOMAIN}${itemPath(item)}` })) } };
  const directoryStyles = isCompany
    ? 'body{padding:0}.company-directory-page .deep-header{display:none!important;height:0!important;min-height:0!important;overflow:hidden!important}.company-directory-page .directory{padding-top:0!important}.directory{max-width:1200px;margin:14px auto;padding:0 16px}.directory-summary-card{display:flex;align-items:center;justify-content:space-between;gap:10px;max-width:720px;margin:0 auto 16px;padding:10px 13px;border:1px solid #dbeafe;border-radius:14px;background:#fff;box-shadow:0 3px 10px rgba(1,65,126,.05)}.directory-summary-title{color:#01417e;font-size:17px;font-weight:800}.directory-summary-count{color:#059669;font-size:12px;font-weight:700;white-space:nowrap}.directory-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px;margin:0 auto;max-width:720px}.directory-card{display:flex;min-width:0;flex-direction:column;align-items:center;gap:8px;aspect-ratio:4/5;padding:8px;border:1px solid #e2e8f0;border-radius:12px;background:#fff;color:#172033;text-decoration:none;overflow:hidden;box-shadow:0 2px 7px rgba(15,23,42,.04)}.directory-card img{width:100%;height:76%;object-fit:cover;border-radius:8px;background:#f8fafc}.directory-card span{display:flex;min-height:0;flex-direction:column;gap:4px;align-items:center;justify-content:center;overflow:hidden;text-align:center}.directory-card strong{font-size:14px;line-height:1.35;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}.directory-card .company-product-count{color:#059669;font-size:12px;font-weight:700}@media(max-width:540px){.directory-summary-card{padding:9px 10px}.directory-summary-title{font-size:16px}.directory-summary-count{font-size:11px}}'
    : 'body{padding:0}.directory{max-width:1200px;margin:28px auto;padding:0 16px}.directory h1{color:#01417e}.directory-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(190px,1fr));gap:14px;margin-top:22px}.directory-card{display:flex;align-items:center;gap:12px;padding:12px;border:1px solid #e2e8f0;border-radius:14px;background:#fff;color:#172033}.directory-card img{width:58px;height:58px;object-fit:contain;border-radius:10px;background:#f8fafc}.directory-card span{display:flex;flex-direction:column;gap:4px}.directory-card small{color:#64748b}';
  return `<!doctype html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${escapeHtml(title)} | الشاطري</title><meta name="description" content="${escapeHtml(description)}"><meta name="robots" content="index,follow,max-image-preview:large"><link rel="canonical" href="${canonical}"><meta property="og:type" content="website"><meta property="og:title" content="${escapeHtml(title)} | الشاطري"><meta property="og:description" content="${escapeHtml(description)}"><meta property="og:url" content="${canonical}"><meta property="og:image" content="${DOMAIN}/assets/images/logo.png"><meta name="twitter:card" content="summary_large_image"><meta name="twitter:title" content="${escapeHtml(title)}"><meta name="twitter:description" content="${escapeHtml(description)}"><meta name="twitter:image" content="${DOMAIN}/assets/images/logo.png"><link rel="stylesheet" href="/assets/css/style.css"><style>${directoryStyles}</style><script type="application/ld+json">${JSON.stringify(schema)}</script></head><body class="${isCompany ? 'company-directory-page' : ''}"><header class="deep-header"><a href="/" class="deep-header-brand"><img src="/assets/images/logo.png" alt="الشاطري" class="deep-header-logo"><span class="deep-header-title">شركة علي الشاطري التجارية</span></a></header><main class="directory">${isCompany ? `<div class="directory-summary-card"><strong class="directory-summary-title">الشركات والعلامات التجارية</strong><span class="directory-summary-count">${items.length} شركة وعلامة تجارية</span></div>` : `<h1>${escapeHtml(title)}</h1><p>${escapeHtml(description)}</p>`}<div class="directory-grid">${cards}</div></main></body></html>`;
}

function generateCompanyHtml(company, companyTools) {
  const rawName = String(company.name || company.companyName || 'شركة').trim();
  const name = escapeHtml(rawName);
  const canonical = `${DOMAIN}/company/${encodeURIComponent(company.id)}/`;
  const image = absoluteAssetUrl(company.image || company.imageUrl || company.logo || company.logoUrl || company.photoUrl);
  const productDescription = `تصفح ${companyTools.length} من منتجات ${rawName} المتوفرة لدى شركة علي الشاطري التجارية.`;
  const profile = companyDescriptions[rawName] || {};
  const highlight = String(profile.highlight || productDescription).trim();
  const description = truncateMetaDescription(highlight);
  const highlightHtml = highlight.split('\n').filter(Boolean).map(line => escapeHtml(line)).join('<br>');
  const detailsHtml = profile.details
    ? `<details class="company-about-details"><summary>نبذة عن الشركة</summary><div class="company-about-body">${escapeHtml(String(profile.details)).replace(/\n/g, '<br>')}</div></details>`
    : '';
  const cards = generatePageShareControls(canonical, rawName, true) + companyTools.map((tool, index) => {
    const toolId = String(tool.id || '');
    const productUrl = `/tool/${encodeURIComponent(toolId)}/`;
    const toolName = escapeHtml(tool.name || 'منتج');
    const toolImage = absoluteAssetUrl((Array.isArray(tool.images) && tool.images[0]) || tool.image || '/assets/images/logo.png');
    const parsedPrice = parseFloat(tool.price || 0);
    const price = (Number.isFinite(parsedPrice) ? parsedPrice : 0).toFixed(2);
    const location = escapeHtml(tool.location || tool.companyName || 'جدة - شركة الشاطري');
    const loading = index < 8 ? 'loading="eager" fetchpriority="high"' : 'loading="lazy" decoding="async"';
    const dataId = escapeHtml(toolId);
    return `<div class="flutter-product-card-wrap" data-id="${dataId}">
      <a href="${productUrl}" class="tool-card-link" data-id="${dataId}" style="text-decoration:none;color:inherit;display:block;" onclick="if(event.button===0&&!event.metaKey&&!event.ctrlKey&&!event.shiftKey&&!event.altKey){try{sessionStorage.setItem('shatiriInternalProductNavigation',JSON.stringify({path:new URL(this.href,location.href).pathname,at:Date.now()}))}catch(e){}}">
        <div class="tool-img-container">
          <span class="tool-price-badge-pill">${price} ر.س</span>
          <img src="${escapeHtml(toolImage)}" ${loading} alt="${toolName}" class="tool-card-img" onerror="this.onerror=null;this.src='/assets/images/logo.png'">
        </div>
        <div class="tool-name-text" title="${toolName}">${toolName}</div>
      </a>
      <div class="tool-location-text">📍 ${location}</div>
      <a class="tool-add-cart-btn" href="${productUrl}" aria-label="عرض ${toolName}" style="text-decoration:none;"><span>🛒</span><span>عرض المنتج</span></a>
    </div>`;
  }).join('\n');
  const schema = { '@context': 'https://schema.org', '@graph': [
    { '@type': 'Brand', name: rawName, url: canonical, logo: image, image },
    { '@type': 'CollectionPage', name: rawName, description, url: canonical, mainEntity: { '@type': 'ItemList', numberOfItems: companyTools.length, itemListElement: companyTools.map((t, i) => ({ '@type': 'ListItem', position: i + 1, name: t.name || 'منتج', url: `${DOMAIN}/tool/${encodeURIComponent(t.id)}/` })) } },
    { '@type': 'BreadcrumbList', itemListElement: [{ '@type': 'ListItem', position: 1, name: 'الرئيسية', item: `${DOMAIN}/` }, { '@type': 'ListItem', position: 2, name: 'الشركات', item: `${DOMAIN}/company/` }, { '@type': 'ListItem', position: 3, name: rawName, item: canonical }] }
  ] };
  return `<!doctype html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${name} | منتجات ${name} لدى الشاطري</title><meta name="description" content="${escapeHtml(description)}"><meta name="robots" content="index,follow,max-image-preview:large"><link rel="canonical" href="${canonical}"><meta property="og:type" content="website"><meta property="og:title" content="${name} | منتجات ${name} لدى الشاطري"><meta property="og:description" content="${escapeHtml(description)}"><meta property="og:url" content="${canonical}"><meta property="og:image" content="${escapeHtml(image)}"><meta property="og:image:secure_url" content="${escapeHtml(image)}"><meta property="og:image:alt" content="${name}"><meta name="twitter:card" content="summary_large_image"><meta name="twitter:title" content="${name} | الشاطري"><meta name="twitter:description" content="${escapeHtml(description)}"><meta name="twitter:image" content="${escapeHtml(image)}"><link rel="stylesheet" href="/assets/css/style.css"><style>body{padding:0}.company-page-main{padding-bottom:20px}.company-highlight{display:block;margin:8px 0 10px;color:#2563a6;font-size:13px;line-height:1.7;font-weight:600;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}.company-about-details{margin:0 0 10px;border:1px solid #dbeafe;border-radius:10px;background:#f8fbff;overflow:hidden}.company-about-details summary{padding:8px 11px;color:#01417e;font-size:13px;font-weight:800;cursor:pointer;list-style:none}.company-about-details summary::-webkit-details-marker{display:none}.company-about-details summary::after{content:'＋';float:left;font-size:16px;line-height:1}.company-about-details[open] summary::after{content:'−'}.company-about-body{padding:0 11px 11px;color:#475569;font-size:12.5px;line-height:1.8}.company-about-body br+br{display:block;content:'';margin-top:5px}</style><script type="application/ld+json">${JSON.stringify(schema)}</script></head><body><header class="main-header"><div class="container"><div class="header-content"><a href="/" class="logo-wrapper"><img src="/assets/images/logo.png" alt="الشاطري" class="logo-img"><div class="logo-text"><h1>شركة علي الشاطري التجارية</h1><p>المتجر المعتمد لمواد البناء والعوازل</p></div></a><a href="/company/" style="background:#01417e;color:#fff;padding:8px 14px;border-radius:10px;font-size:13px;font-weight:700;white-space:nowrap">كل الشركات</a></div></div></header><main class="company-page-main"><div class="container" style="padding-top:16px"><div class="company-page-header-card"><nav class="search-page-breadcrumb"><a href="/" class="search-breadcrumb-link">الرئيسية</a><span class="search-breadcrumb-sep">❮</span><a href="/company/" class="search-breadcrumb-link">الشركات والعلامات التجارية</a><span class="search-breadcrumb-sep">❮</span><span class="search-breadcrumb-current">${name}</span></nav><div class="company-profile-banner"><div class="company-profile-logo-wrap"><img src="${escapeHtml(image)}" alt="شعار ${name}" onerror="this.onerror=null;this.src='/assets/images/logo.png'"></div><div class="company-profile-details"><div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap"><h1 class="company-page-title">${name}</h1><span class="company-badge-verified">علامة تجارية معتمدة</span></div><div class="company-highlight">${highlightHtml}</div>${detailsHtml}<div class="company-meta-tags"><span class="company-badge-count">${companyTools.length} منتج متاح</span><span class="company-badge-shipping">متوفر للتوريد والتوصيل</span></div></div></div></div><section class="products-grid" id="companyProductsGrid" style="margin-bottom:50px">${cards || '<div class="search-state-box" style="grid-column:1/-1"><h3>لا توجد منتجات منشورة لهذه الشركة حاليًا.</h3></div>'}</section></div></main></body></html>`;
}

// Generate sitemap.xml strictly for existing valid tools, categories, companies and products page
function generateSitemapXml(tools, activeCategories, companies = []) {
  const today = new Date().toISOString().split('T')[0];

  let xml = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"
        xmlns:image="http://www.google.com/schemas/sitemap-image/1.1">
  <!-- Homepage -->
  <url>
    <loc>${DOMAIN}/</loc>
    <lastmod>${today}</lastmod>
    <changefreq>daily</changefreq>
    <priority>1.0</priority>
  </url>
  <!-- All Products Directory -->
  <url>
    <loc>${DOMAIN}/products/</loc>
    <lastmod>${today}</lastmod>
    <changefreq>daily</changefreq>
    <priority>0.9</priority>
  </url>
  <url><loc>${DOMAIN}/category/</loc><lastmod>${today}</lastmod><changefreq>weekly</changefreq><priority>0.8</priority></url>
  <url><loc>${DOMAIN}/company/</loc><lastmod>${today}</lastmod><changefreq>weekly</changefreq><priority>0.8</priority></url>
  <!-- Customer Policies -->
  <url><loc>${DOMAIN}${POLICY_PATHS.return}</loc><lastmod>${today}</lastmod><changefreq>monthly</changefreq><priority>0.5</priority></url>
  <url><loc>${DOMAIN}${POLICY_PATHS.shipping}</loc><lastmod>${today}</lastmod><changefreq>monthly</changefreq><priority>0.5</priority></url>`;

  // Category pages
  for (const cat of activeCategories) {
    let lastmod = today;
    if (cat.updateTime) {
      lastmod = cat.updateTime.split('T')[0];
    }
    const catImg = cat.image && (cat.image.startsWith('http://') || cat.image.startsWith('https://')) ? cat.image : '';
    xml += `
  <url>
    <loc>${DOMAIN}/category/${encodeURIComponent(cat.id)}/</loc>
    <lastmod>${lastmod}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.8</priority>${catImg ? `
    <image:image>
      <image:loc>${escapeXml(catImg)}</image:loc>
      <image:title>${escapeXml(cat.name || 'قسم مواد بناء')}</image:title>
    </image:image>` : ''}
  </url>`;
  }

  // Company pages (detail pages and share-card images)
  for (const company of companies) {
    const companyName = company.name || company.companyName;
    if (!company.id || !companyName) continue;
    const image = absoluteAssetUrl(company.image || company.imageUrl || company.logo || company.logoUrl || company.photoUrl);
    xml += `\n  <url>\n    <loc>${DOMAIN}/company/${encodeURIComponent(company.id)}/</loc>\n    <lastmod>${today}</lastmod>\n    <changefreq>weekly</changefreq>\n    <priority>0.7</priority>\n    <image:image>\n      <image:loc>${escapeXml(image)}</image:loc>\n      <image:title>${escapeXml(companyName)}</image:title>\n    </image:image>\n  </url>`;
  }

  // Product pages with images for Google Images
  for (const tool of tools) {
    let lastmod = today;
    if (tool.updateTime) {
      lastmod = tool.updateTime.split('T')[0];
    } else if (tool.timestamp) {
      lastmod = String(tool.timestamp).split('T')[0];
    }
    const rawImgs = Array.isArray(tool.images) && tool.images.length > 0 ? tool.images : (tool.image ? [tool.image] : []);
    const toolImg = rawImgs[0] && (rawImgs[0].startsWith('http://') || rawImgs[0].startsWith('https://')) ? rawImgs[0] : '';

    xml += `
  <url>
    <loc>${DOMAIN}/tool/${encodeURIComponent(tool.id)}/</loc>
    <lastmod>${lastmod}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.8</priority>${toolImg ? `
    <image:image>
      <image:loc>${escapeXml(toolImg)}</image:loc>
      <image:title>${escapeXml(tool.name || 'أداة ومواد بناء')}</image:title>
    </image:image>` : ''}
  </url>`;
  }

  xml += `\n</urlset>\n`;
  return xml;
}

// Main execution function
async function main() {
  const startTime = Date.now();
  console.log('🚀 Starting Pre-rendering process for Al-Shatiri products, categories, and sitemap...');

  // Ensure output directories exist
  if (!fs.existsSync(TOOLS_OUTPUT_DIR)) {
    fs.mkdirSync(TOOLS_OUTPUT_DIR, { recursive: true });
  }
  if (!fs.existsSync(CATEGORIES_OUTPUT_DIR)) {
    fs.mkdirSync(CATEGORIES_OUTPUT_DIR, { recursive: true });
  }
  if (!fs.existsSync(PRODUCTS_OUTPUT_DIR)) {
    fs.mkdirSync(PRODUCTS_OUTPUT_DIR, { recursive: true });
  }
  const companiesOutputDir = path.join(PUBLIC_DIR, 'company');
  if (!fs.existsSync(companiesOutputDir)) fs.mkdirSync(companiesOutputDir, { recursive: true });

  const [tools, categories, companies, posts, services] = await Promise.all([
    fetchAllTools(),
    fetchAllCategories(),
    fetchAllCollection('companies').catch(() => []),
    fetchAllCollection('posts').catch(() => []),
    fetchAllCollection('services').catch(() => [])
  ]);

  if (tools.length === 0) {
    console.error('❌ Error: No tools found in Firestore. Aborting.');
    process.exit(1);
  }

  // Group tools by category ID
  const categoryMap = new Map();
  categories.forEach(c => {
    categoryMap.set(c.id, {
      ...c,
      tools: []
    });
  });

  tools.forEach(t => {
    const catId = t.category && t.category.id ? t.category.id : null;
    if (catId && categoryMap.has(catId)) {
      categoryMap.get(catId).tools.push(t);
      const visited = new Set([catId]);
      let ancestorId = categoryMap.get(catId).parentCategoryId;
      while (ancestorId && categoryMap.has(ancestorId) && !visited.has(ancestorId)) {
        visited.add(ancestorId);
        const ancestor = categoryMap.get(ancestorId);
        if (!ancestor.tools.some(existing => existing.id === t.id)) ancestor.tools.push(t);
        ancestorId = ancestor.parentCategoryId;
      }
    } else if (catId) {
      // Category referenced in tool but not in categories collection
      const catName = t.category.name || 'قسم مواد بناء';
      categoryMap.set(catId, {
        ...t.category,
        id: catId,
        name: catName,
        image: t.category.image || '',
        tools: [t]
      });
    }
  });

  // Keep every category page and attach the descriptions restored from the previous task.
  const categoryPages = Array.from(categoryMap.values())
    .map(c => ({
      id: c.id,
      name: c.name,
      image: c.image || '',
      parentCategoryId: c.parentCategoryId || '',
      description: CATEGORY_DESCRIPTIONS[c.id] || '',
      count: (c.tools || []).length,
      updateTime: c.updateTime || '',
      tools: c.tools || []
    }));

  // Filter only active categories (with >= 1 product)
  const activeCategories = Array.from(categoryMap.values())
    .filter(c => c.tools && c.tools.length > 0)
    .map(c => ({
      id: c.id,
      name: c.name,
      image: c.image || '',
      parentCategoryId: c.parentCategoryId || '',
      count: c.tools.length,
      updateTime: c.updateTime || '',
      tools: c.tools
    }))
    .sort((a, b) => b.count - a.count);

  console.log(`📊 Found ${activeCategories.length} active categories with products.`);

  // Probe actual Content-Type of product main images for accurate og:image:type
  console.log(`🖼️ Probing image Content-Types for ${tools.length} products...`);
  const probeBatch = 40;
  for (let i = 0; i < tools.length; i += probeBatch) {
    const slice = tools.slice(i, i + probeBatch);
    await Promise.all(slice.map(async (t) => {
      const imgUrl = (Array.isArray(t.images) && t.images[0]) || t.image || '';
      if (!imgUrl || !/^https?:\/\//i.test(imgUrl)) return;
      try {
        const ctrl = new AbortController();
        const timer = setTimeout(() => ctrl.abort(), 4000);
        const res = await fetch(imgUrl, { method: 'HEAD', signal: ctrl.signal });
        clearTimeout(timer);
        if (res.ok) {
          const ct = (res.headers.get('content-type') || '').split(';')[0].trim().toLowerCase();
          if (ct.startsWith('image/')) t._ogImageType = ct;
        }
      } catch (_) {}
      if (!t._ogImageType) {
        const clean = imgUrl.split('?')[0].toLowerCase();
        if (clean.endsWith('.png')) t._ogImageType = 'image/png';
        else if (clean.endsWith('.webp')) t._ogImageType = 'image/webp';
        else if (clean.endsWith('.jpg') || clean.endsWith('.jpeg')) t._ogImageType = 'image/jpeg';
      }
    }));
  }

  // 1. Generate Product Pages
  console.log(`🔨 Generating static HTML pages for ${tools.length} products...`);
  let toolCount = 0;
  for (const tool of tools) {
    const toolFolder = path.join(TOOLS_OUTPUT_DIR, tool.id);
    if (!fs.existsSync(toolFolder)) {
      fs.mkdirSync(toolFolder, { recursive: true });
    }

    const htmlContent = generateProductHtml(tool, categories);
    const targetFile = path.join(toolFolder, 'index.html');
    fs.writeFileSync(targetFile, htmlContent, 'utf8');
    toolCount++;

    if (toolCount % 200 === 0 || toolCount === tools.length) {
      console.log(`   Generated ${toolCount} / ${tools.length} product pages...`);
    }
  }

  // Clean up stale deleted tool directories so no outdated canonicals remain
  const activeToolIds = new Set(tools.map(t => t.id));
  if (fs.existsSync(TOOLS_OUTPUT_DIR)) {
    for (const entry of fs.readdirSync(TOOLS_OUTPUT_DIR, { withFileTypes: true })) {
      if (entry.isDirectory() && !activeToolIds.has(entry.name)) {
        fs.rmSync(path.join(TOOLS_OUTPUT_DIR, entry.name), { recursive: true, force: true });
      }
    }
  }

  // 2. Generate all category pages with the previous task's descriptions and subcategory-first layout.
  console.log(`🔨 Generating static HTML pages for ${categoryPages.length} categories...`);
  let catCount = 0;
  for (const cat of categoryPages) {
    const catFolder = path.join(CATEGORIES_OUTPUT_DIR, cat.id);
    if (!fs.existsSync(catFolder)) fs.mkdirSync(catFolder, { recursive: true });
    const catHtml = generateCategoryHtml(cat, cat.tools, activeCategories, categoryPages);
    fs.writeFileSync(path.join(catFolder, 'index.html'), catHtml, 'utf8');
    catCount++;
  }
  const activeCatIds = new Set(categoryPages.map(c => c.id));
  if (fs.existsSync(CATEGORIES_OUTPUT_DIR)) {
    for (const entry of fs.readdirSync(CATEGORIES_OUTPUT_DIR, { withFileTypes: true })) {
      if (entry.isDirectory() && !activeCatIds.has(entry.name)) fs.rmSync(path.join(CATEGORIES_OUTPUT_DIR, entry.name), { recursive: true, force: true });
    }
  }
  console.log(`✅ Generated ${catCount} category pages under public/category/{id}/index.html.`);

  // Generate crawlable category directory and static company pages/directories.
  fs.writeFileSync(path.join(CATEGORIES_OUTPUT_DIR, 'index.html'), generateDirectoryHtml('category', activeCategories), 'utf8');
  const companiesWithCounts = companies
    .filter(company => company && company.id && (company.name || company.companyName))
    .map(company => {
      const matchingTools = tools.filter(tool => isToolForCompany(tool, company));
      return { ...company, productCount: matchingTools.length, _tools: matchingTools };
    });
  const indexableCompanies = companiesWithCounts.filter(company => company.productCount > 0);
  fs.writeFileSync(path.join(companiesOutputDir, 'index.html'), generateDirectoryHtml('company', indexableCompanies), 'utf8');
  for (const company of companiesWithCounts) {
    const folder = path.join(companiesOutputDir, company.id);
    fs.mkdirSync(folder, { recursive: true });
    const companyHtml = generateCompanyHtml(company, company._tools);
    const crawlableHtml = company.productCount > 0
      ? companyHtml
      : companyHtml.replace('content="index,follow,max-image-preview:large"', 'content="noindex,follow,max-image-preview:large"');
    fs.writeFileSync(path.join(folder, 'index.html'), crawlableHtml, 'utf8');
  }
  console.log(`✅ Generated ${companiesWithCounts.length} company pages (${indexableCompanies.length} indexable) and company/category directories.`);

  // 3. Generate All Products Directory Page
  console.log(`🔨 Generating All Products Directory under public/products/index.html...`);
  const productsHtml = generateAllProductsHtml(tools, activeCategories);
  const productsTargetFile = path.join(PRODUCTS_OUTPUT_DIR, 'index.html');
  fs.writeFileSync(productsTargetFile, productsHtml, 'utf8');
  console.log(`✅ Generated public/products/index.html with all ${tools.length} products!`);

  // 4. Generate crawlable customer policy pages
  console.log('📄 Generating independent return and shipping policy pages...');
  generatePolicyPages();
  console.log(`✅ Generated ${POLICY_PATHS.return} and ${POLICY_PATHS.shipping}`);

  // 5. Generate Updated Sitemap
  console.log(`📄 Generating updated sitemap.xml with Google Image extensions...`);
  const sitemapXml = generateSitemapXml(tools, activeCategories, indexableCompanies);
  fs.writeFileSync(SITEMAP_PATH, sitemapXml, 'utf8');

  // 5. Generate Fast Static Catalog Cache (public/data/catalog.json)
  console.log(`⚡ Generating static catalog cache under public/data/catalog.json...`);
  const catalogData = {
    lastUpdated: new Date().toISOString(),
    categories,
    tools,
    companies,
    posts,
    services
  };
  const dataDir = path.join(PUBLIC_DIR, 'data');
  if (!fs.existsSync(dataDir)) fs.mkdirSync(dataDir, { recursive: true });
  fs.writeFileSync(path.join(dataDir, 'catalog.json'), JSON.stringify(catalogData), 'utf8');
  console.log(`✅ Generated public/data/catalog.json with all ${tools.length} products for instant store loading!`);

  const totalSitemapUrls = 6 + activeCategories.length + indexableCompanies.length + tools.length;
  const elapsed = ((Date.now() - startTime) / 1000).toFixed(2);
  console.log(`\n🎉 Full Pre-rendering completed successfully in ${elapsed}s!`);
  console.log(`   • Products pre-rendered: ${toolCount}`);
  console.log(`   • Category pages pre-rendered: ${catCount}`);
  console.log(`   • Company pages pre-rendered: ${companiesWithCounts.length}`);
  console.log(`   • Indexable company pages: ${indexableCompanies.length}`);
  console.log(`   • Products directory: ${productsTargetFile}`);
  console.log(`   • Sitemap: ${SITEMAP_PATH} (${totalSitemapUrls} URLs total)`);
  console.log(`   • Catalog Cache: ${path.join(dataDir, 'catalog.json')}`);
}

main().catch(err => {
  console.error('Fatal error during pre-rendering:', err);
  process.exit(1);
});

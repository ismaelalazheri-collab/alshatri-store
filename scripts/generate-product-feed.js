/**
 * Google Merchant Center Product Feed Generator
 * Generates public/google-product-feed.xml from Firestore buildingTools collection
 *
 * Run: node scripts/generate-product-feed.js
 * Or:  npm run build:feed
 */

const https = require('https');
const fs = require('fs');
const path = require('path');

// ─── Config ─────────────────────────────────────────────────────────────────
const PROJECT_ID = 'building-equipment';
const FIRESTORE_BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;
const DOMAIN = 'https://alshatri.online';
const STORE_NAME = 'الشاطري لمواد البناء';
const STORE_DESCRIPTION = 'شركة علي الشاطري التجارية — مواد بناء وعوازل وسباكة وكهرباء بجدة والمملكة العربية السعودية';
const CURRENCY = 'SAR';
const FALLBACK_BRAND = 'شركة علي الشاطري التجارية';
const PUBLIC_DIR = path.join(__dirname, '..', 'public');
const FEED_OUTPUT_PATH = path.join(PUBLIC_DIR, 'google-product-feed.xml');

// ─── Helpers ────────────────────────────────────────────────────────────────

/** Escape XML special characters */
function xmlEscape(str) {
  if (!str && str !== 0) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');
}

/** Strip HTML tags and clean text for Merchant Center */
function cleanText(str) {
  if (!str) return '';
  return String(str)
    .replace(/<[^>]*>/g, ' ')       // remove HTML tags
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&nbsp;/g, ' ')
    .replace(/\s+/g, ' ')           // normalize whitespace
    .trim();
}

/** Parse a Firestore REST API field value recursively */
function parseField(field) {
  if (!field) return null;
  if ('stringValue' in field) return field.stringValue;
  if ('integerValue' in field) return parseInt(field.integerValue, 10);
  if ('doubleValue' in field) return parseFloat(field.doubleValue);
  if ('booleanValue' in field) return field.booleanValue;
  if ('timestampValue' in field) return field.timestampValue;
  if ('nullValue' in field) return null;
  if ('mapValue' in field) {
    const obj = {};
    for (const k in field.mapValue.fields || {}) {
      obj[k] = parseField(field.mapValue.fields[k]);
    }
    return obj;
  }
  if ('arrayValue' in field) {
    return (field.arrayValue.values || []).map(parseField);
  }
  return null;
}

/** Parse a Firestore REST document to a plain object */
function parseDocument(doc) {
  if (!doc) return null;
  const parts = (doc.name || '').split('/');
  const data = { id: parts[parts.length - 1] };
  for (const k in doc.fields || {}) {
    data[k] = parseField(doc.fields[k]);
  }
  return data;
}

/** Fetch one page of documents */
function fetchPage(collection, pageToken = '') {
  return new Promise((resolve, reject) => {
    const url =
      `${FIRESTORE_BASE}/${collection}?pageSize=300` +
      (pageToken ? `&pageToken=${encodeURIComponent(pageToken)}` : '');
    https.get(url, (res) => {
      let body = '';
      res.on('data', chunk => (body += chunk));
      res.on('end', () => {
        try {
          if (res.statusCode >= 400) reject(new Error(`HTTP ${res.statusCode}`));
          else resolve(JSON.parse(body));
        } catch (e) {
          reject(e);
        }
      });
    }).on('error', reject);
  });
}

/** Fetch all documents with pagination */
async function fetchAll(collection) {
  const all = [];
  let token = '';
  let batch = 1;
  do {
    const res = await fetchPage(collection, token);
    const docs = res.documents || [];
    all.push(...docs.map(parseDocument).filter(Boolean));
    token = res.nextPageToken || '';
    console.log(`  [Firestore] Batch ${batch++}: ${docs.length} docs (total so far: ${all.length})`);
  } while (token);
  return all;
}

// ─── Product → Feed Item Conversion ────────────────────────────────────────

/**
 * Convert a Firestore product to a Merchant Center feed <item>.
 * Returns { xml, skipped, skipReason } 
 */
function buildFeedItem(tool) {
  const id = tool.id;

  // ── Required: title ──────────────────────────────────────────────────────
  const rawName = typeof tool.name === 'string' ? tool.name.trim() : '';
  if (!rawName) {
    return { xml: null, skipped: true, skipReason: `[${id}] Missing name` };
  }
  const title = cleanText(rawName).slice(0, 150); // Merchant Center max 150 chars

  // ── Required: price ──────────────────────────────────────────────────────
  const priceNum = parseFloat(tool.price);
  if (isNaN(priceNum) || priceNum <= 0) {
    return { xml: null, skipped: true, skipReason: `[${id}] Missing or zero price (value: ${tool.price})` };
  }
  const priceFormatted = priceNum.toFixed(2) + ' ' + CURRENCY;

  // ── Required: image_link ─────────────────────────────────────────────────
  let images = [];
  if (Array.isArray(tool.images) && tool.images.length > 0) {
    images = tool.images.filter(img => typeof img === 'string' && img.startsWith('http'));
  } else if (typeof tool.image === 'string' && tool.image.startsWith('http')) {
    images = [tool.image];
  }
  if (images.length === 0) {
    return { xml: null, skipped: true, skipReason: `[${id}] No valid image URL` };
  }
  const mainImage = images[0];
  const additionalImages = images.slice(1);

  // ── Description ──────────────────────────────────────────────────────────
  // Priority: description field → location field (used as description in this store) → fallback to title
  let rawDesc = '';
  if (typeof tool.description === 'string' && tool.description.trim().length > 5) {
    rawDesc = tool.description.trim();
  } else if (typeof tool.location === 'string' && tool.location.trim().length > 5) {
    rawDesc = tool.location.trim();
  }
  let description = cleanText(rawDesc).slice(0, 5000);
  if (!description || description.length < 5) {
    // Build a minimal description from available data
    const catName = tool.category && tool.category.name ? tool.category.name : '';
    description = `${title}${catName ? ' - ' + catName : ''} - متوفر لدى شركة علي الشاطري التجارية بجدة.`;
  }

  // ── Brand ─────────────────────────────────────────────────────────────────
  // companyName is the actual brand/supplier
  const brand =
    (typeof tool.companyName === 'string' && tool.companyName.trim())
      ? cleanText(tool.companyName.trim()).slice(0, 70)
      : FALLBACK_BRAND;

  // ── Availability ─────────────────────────────────────────────────────────
  let availability = 'in_stock'; // default: assume in stock unless quantity explicitly 0
  if (tool.quantity !== undefined && tool.quantity !== null) {
    const qty = parseInt(tool.quantity, 10);
    if (!isNaN(qty) && qty <= 0) availability = 'out_of_stock';
  }

  // ── Link ─────────────────────────────────────────────────────────────────
  const productLink = `${DOMAIN}/tool/${encodeURIComponent(id)}/`;

  // ── Category (optional but helpful) ──────────────────────────────────────
  const catName =
    tool.category && typeof tool.category.name === 'string'
      ? cleanText(tool.category.name)
      : '';

  // ── Build XML item ────────────────────────────────────────────────────────
  let xml = `
    <item>
      <g:id>${xmlEscape(id)}</g:id>
      <g:title>${xmlEscape(title)}</g:title>
      <g:description>${xmlEscape(description)}</g:description>
      <link>${xmlEscape(productLink)}</link>
      <g:image_link>${xmlEscape(mainImage)}</g:image_link>
      <g:price>${xmlEscape(priceFormatted)}</g:price>
      <g:availability>${availability}</g:availability>
      <g:condition>new</g:condition>
      <g:brand>${xmlEscape(brand)}</g:brand>`;

  if (catName) {
    xml += `\n      <g:product_type>${xmlEscape(catName)}</g:product_type>`;
    xml += `\n      <g:google_product_category>Hardware</g:google_product_category>`;
  }

  additionalImages.forEach(imgUrl => {
    xml += `\n      <g:additional_image_link>${xmlEscape(imgUrl)}</g:additional_image_link>`;
  });

  // Identifier exists: false if no MPN / GTIN available (common for local store products)
  xml += `\n      <g:identifier_exists>false</g:identifier_exists>`;

  xml += `\n    </item>`;

  return { xml, skipped: false, skipReason: null };
}

// ─── Main ─────────────────────────────────────────────────────────────────────

async function main() {
  const startTime = Date.now();
  console.log('');
  console.log('═══════════════════════════════════════════════════════');
  console.log(' Google Merchant Center Product Feed Generator');
  console.log(' شركة علي الشاطري التجارية');
  console.log('═══════════════════════════════════════════════════════');
  console.log('');

  console.log('📡 Fetching all products from Firestore...');
  const allTools = await fetchAll('buildingTools');
  console.log(`\n✅ Total products fetched from Firestore: ${allTools.length}`);
  console.log('');

  // Process each product
  const feedItems = [];
  const skipped = [];

  console.log('⚙️  Converting products to feed items...');
  for (const tool of allTools) {
    const result = buildFeedItem(tool);
    if (result.skipped) {
      skipped.push(result.skipReason);
    } else {
      feedItems.push(result.xml);
    }
  }

  console.log(`✅ Products included in feed: ${feedItems.length}`);
  console.log(`⚠️  Products skipped: ${skipped.length}`);
  if (skipped.length > 0) {
    console.log('\n--- Skipped products ---');
    skipped.forEach(r => console.log(' •', r));
    console.log('');
  }

  // Build the XML document
  const now = new Date();
  const lastBuildDate = now.toUTCString();

  const xmlDoc = `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0"
     xmlns:g="http://base.google.com/ns/1.0">
  <channel>
    <title>${xmlEscape(STORE_NAME)}</title>
    <link>${xmlEscape(DOMAIN)}</link>
    <description>${xmlEscape(STORE_DESCRIPTION)}</description>
    <lastBuildDate>${lastBuildDate}</lastBuildDate>
${feedItems.join('\n')}
  </channel>
</rss>
`;

  // Write the XML file
  if (!fs.existsSync(PUBLIC_DIR)) {
    fs.mkdirSync(PUBLIC_DIR, { recursive: true });
  }
  fs.writeFileSync(FEED_OUTPUT_PATH, xmlDoc, 'utf8');

  const feedSizeKb = (fs.statSync(FEED_OUTPUT_PATH).size / 1024).toFixed(1);
  const elapsed = ((Date.now() - startTime) / 1000).toFixed(2);

  console.log('');
  console.log('═══════════════════════════════════════════════════════');
  console.log(`🎉 Feed generated successfully in ${elapsed}s`);
  console.log(`   Output file : ${FEED_OUTPUT_PATH}`);
  console.log(`   File size   : ${feedSizeKb} KB`);
  console.log(`   Products    : ${feedItems.length} / ${allTools.length}`);
  console.log(`   Skipped     : ${skipped.length}`);
  console.log(`   Feed URL    : ${DOMAIN}/google-product-feed.xml`);
  console.log('═══════════════════════════════════════════════════════');
  console.log('');
  console.log('Next step: Submit this URL to Google Merchant Center:');
  console.log(`  ${DOMAIN}/google-product-feed.xml`);
  console.log('');
}

main().catch(err => {
  console.error('❌ Fatal error:', err);
  process.exit(1);
});

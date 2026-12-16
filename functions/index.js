/**
 * Cloud Functions for Firebase - Al-Shatiri Dynamic Product & Share SSR Fallback
 * Serves real-time Open Graph, Twitter Cards, Product JSON-LD, and full product UI
 * directly from Firestore on https://alshatri.online/tool/{id}/ for newly added products
 * before the next static pre-render build.
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

const SITE_ORIGIN = 'https://alshatri.online';
const FIRESTORE_BASE = 'https://firestore.googleapis.com/v1/projects/building-equipment/databases/(default)/documents';
const FALLBACK_LOGO = `${SITE_ORIGIN}/assets/images/logo.png`;

function escapeHtml(str) {
  if (str === null || str === undefined) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

function escapeAttrUrl(url) {
  if (!url) return '';
  return String(url).trim().replace(/"/g, '&quot;');
}

function normalizeImageUrl(rawUrl) {
  if (!rawUrl || typeof rawUrl !== 'string') return FALLBACK_LOGO;
  const trimmed = rawUrl.trim();
  if (!trimmed) return FALLBACK_LOGO;
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) return trimmed;
  return `${SITE_ORIGIN}${trimmed.startsWith('/') ? '' : '/'}${trimmed}`;
}

function detectImageType(url) {
  if (!url) return '';
  const clean = url.split('?')[0].toLowerCase();
  if (clean.endsWith('.png')) return 'image/png';
  if (clean.endsWith('.webp')) return 'image/webp';
  if (clean.endsWith('.gif')) return 'image/gif';
  if (clean.endsWith('.jpg') || clean.endsWith('.jpeg')) return 'image/jpeg';
  return '';
}

async function resolveImageType(url) {
  const byExt = detectImageType(url);
  if (byExt) return byExt;
  if (!url || !/^https?:\/\//i.test(url)) return '';
  try {
    const ctrl = new AbortController();
    const timer = setTimeout(() => ctrl.abort(), 1500);
    const r = await fetch(url, { method: 'HEAD', signal: ctrl.signal });
    clearTimeout(timer);
    if (r.ok) {
      const ct = (r.headers.get('content-type') || '').split(';')[0].trim().toLowerCase();
      if (ct.startsWith('image/')) return ct;
    }
  } catch (_) {}
  return '';
}

function parseFsField(f) {
  if (!f) return null;
  if ('stringValue' in f) return f.stringValue;
  if ('integerValue' in f) return parseInt(f.integerValue, 10);
  if ('doubleValue' in f) return parseFloat(f.doubleValue);
  if ('booleanValue' in f) return f.booleanValue;
  if ('arrayValue' in f) return (f.arrayValue.values || []).map(parseFsField);
  if ('mapValue' in f) {
    const o = {};
    const flds = f.mapValue.fields || {};
    for (const k of Object.keys(flds)) o[k] = parseFsField(flds[k]);
    return o;
  }
  return null;
}

async function fetchFsDoc(col, docId) {
  const r = await fetch(`${FIRESTORE_BASE}/${encodeURIComponent(col)}/${encodeURIComponent(docId)}`);
  if (!r.ok) return null;
  const j = await r.json();
  if (!j || !j.fields) return null;
  const out = {};
  for (const k of Object.keys(j.fields)) out[k] = parseFsField(j.fields[k]);
  return out;
}

exports.shareProxy = functions.https.onRequest(async (req, res) => {
  try {
    const reqPath = req.path || '/';
    const isPost = reqPath.startsWith('/post/');
    const type = isPost ? 'post' : 'tool';

    const segRegex = new RegExp(`/${type}/([^/?#]+)`, 'g');
    const matches = reqPath.match(segRegex);
    const isNested = !!(matches && matches.length > 1);
    const id = matches && matches.length > 0
      ? decodeURIComponent(matches[matches.length - 1].replace(new RegExp(`^/${type}/`), '')).replace(/\/+$/, '')
      : (req.query.id ? String(req.query.id).trim() : '');

    if (!id) {
      return res.redirect(302, `${SITE_ORIGIN}/`);
    }

    const targetUrl = `${SITE_ORIGIN}/${type}/${encodeURIComponent(id)}/`;

    let title = 'الشاطري لمواد البناء والعوازل | شركة علي الشاطري التجارية';
    let name = 'منتج من الشاطري لمواد البناء';
    let description = 'تسوق كافة مواد البناء والعوازل والسباكة والكهرباء بأفضل الأسعار بالجملة والتجزئة من شركة علي الشاطري التجارية بجدة والمملكة.';
    let imageUrl = FALLBACK_LOGO;
    let price = '';
    let catName = 'مواد بناء وعوازل';
    let company = '';
    let priceMetaHtml = '';
    let jsonLd = '';
    let found = false;

    if (type === 'tool') {
      const data = await fetchFsDoc('buildingTools', id);
      if (data) {
        found = true;
        name = (data.name || 'منتج من الشاطري لمواد البناء').trim();
        const priceNum = parseFloat(data.price || 0);
        price = isNaN(priceNum) ? '0.00' : priceNum.toFixed(2);
        catName = (data.category && data.category.name) ? String(data.category.name).trim() : 'مواد بناء وعوازل';
        company = (data.companyName && String(data.companyName).trim()) || '';
        const rawImage = (Array.isArray(data.images) && data.images.length > 0) ? data.images[0] : (data.image || '');

        imageUrl = normalizeImageUrl(rawImage);
        title = `${name} | سعر ${price} ريال | الشاطري لمواد البناء`;
        description = (data.description && String(data.description).trim())
          ? String(data.description).trim()
          : `${name} - السعر: ${price} ر.س. القسم: ${catName}. متوفر لدى شركة علي الشاطري التجارية بجدة والمملكة.`;

        priceMetaHtml = `
  <meta property="product:price:currency" content="SAR">
  <meta property="product:price:amount" content="${escapeHtml(price)}">`;

        const inStock = (data.quantity === undefined || data.quantity === null || parseInt(data.quantity, 10) > 0);
        jsonLd = `<script type="application/ld+json">${JSON.stringify({
          '@context': 'https://schema.org',
          '@type': 'Product',
          name,
          image: [imageUrl],
          description,
          sku: id,
          category: catName,
          brand: {
            '@type': 'Brand',
            name: company || 'شركة علي الشاطري التجارية'
          },
          offers: {
            '@type': 'Offer',
            url: targetUrl,
            priceCurrency: 'SAR',
            price,
            availability: inStock ? 'https://schema.org/InStock' : 'https://schema.org/OutOfStock'
          }
        }).replace(/</g, '\\u003c')}</script>`;
      }
    } else {
      const data = await fetchFsDoc('posts', id);
      if (data) {
        found = true;
        const text = (data.description || data.title || 'عروض وخصومات الشاطري لمواد البناء').trim();
        name = text;
        title = `${text.length > 70 ? text.slice(0, 67) + '...' : text} | شركة علي الشاطري التجارية`;
        description = text;
        const rawImage = data.image || (Array.isArray(data.images) && data.images[0]) || '';
        imageUrl = normalizeImageUrl(rawImage);
      }
    }

    // Safely redirect malformed nested URLs (/tool/OLD/tool/ID) to the single official canonical URL once ID is confirmed
    if (isNested && found) {
      return res.redirect(301, targetUrl);
    }

    const imageType = await resolveImageType(imageUrl);
    const imageTypeMeta = imageType ? `\n  <meta property="og:image:type" content="${imageType}">` : '';
    const safeTitle = escapeHtml(title);
    const safeName = escapeHtml(name);
    const safeDesc = escapeHtml(description);
    const safeImgAttr = escapeAttrUrl(imageUrl);
    const waText = `مرحباً شركة علي الشاطري لمواد البناء، أود الاستفسار عن وطلب المنتج:\n• الاسم: ${name}\n${price ? `• السعر: ${price} ر.س\n` : ''}• الرابط: ${targetUrl}`;
    const waHref = `https://wa.me/966573166318?text=${encodeURIComponent(waText)}`;

    const html = `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <base href="/">
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${safeTitle}</title>
  <meta name="description" content="${safeDesc}">
  <link rel="canonical" href="${escapeAttrUrl(targetUrl)}">

  <!-- Open Graph / WhatsApp / Facebook -->
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="شركة علي الشاطري التجارية">
  <meta property="og:title" content="${safeTitle}">
  <meta property="og:description" content="${safeDesc}">
  <meta property="og:image" content="${safeImgAttr}">
  <meta property="og:image:secure_url" content="${safeImgAttr}">${imageTypeMeta}
  <meta property="og:image:alt" content="${safeName}">
  <meta property="og:url" content="${escapeAttrUrl(targetUrl)}">${priceMetaHtml}

  <!-- Microdata -->
  <meta itemprop="name" content="${safeTitle}">
  <meta itemprop="description" content="${safeDesc}">
  <meta itemprop="image" content="${safeImgAttr}">
  <link rel="image_src" href="${safeImgAttr}">

  <!-- Twitter Card -->
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="${safeTitle}">
  <meta name="twitter:description" content="${safeDesc}">
  <meta name="twitter:image" content="${safeImgAttr}">

  <link rel="icon" type="image/png" href="/assets/images/logo.png">
  <link rel="stylesheet" href="/assets/css/style.css">
  ${jsonLd}
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; background: #f8fafc; color: #0f172a; margin: 0; padding: 20px; }
    .product-shell { max-width: 640px; margin: 20px auto; background: #fff; border-radius: 16px; border: 1px solid #e2e8f0; box-shadow: 0 10px 28px rgba(15,23,42,0.06); overflow: hidden; }
    .product-hero { background: #fff; padding: 20px; text-align: center; border-bottom: 1px solid #f1f5f9; }
    .product-hero img { max-width: 100%; max-height: 360px; object-fit: contain; border-radius: 12px; }
    .product-body { padding: 20px; }
    .badge { display: inline-block; background: #eef4fb; color: #01417E; padding: 4px 10px; border-radius: 999px; font-size: 12px; font-weight: 700; margin-bottom: 8px; }
    h1 { font-size: 20px; margin: 6px 0 10px; color: #0f172a; line-height: 1.4; }
    .price { font-size: 24px; font-weight: 800; color: #01417E; margin: 8px 0 14px; }
    .desc { font-size: 14px; color: #475569; line-height: 1.7; margin-bottom: 20px; }
    .actions { display: flex; flex-direction: column; gap: 10px; }
    .btn { display: block; text-align: center; padding: 13px; border-radius: 12px; text-decoration: none; font-weight: 700; font-size: 15px; }
    .btn-wa { background: #16a34a; color: #fff; }
    .btn-store { background: #01417E; color: #fff; }
  </style>
</head>
<body>
  <div class="product-shell">
    <div class="product-hero">
      <img src="${safeImgAttr}" alt="${safeName}" onerror="this.onerror=null;this.src='/assets/images/logo.png'">
    </div>
    <div class="product-body">
      <span class="badge">${escapeHtml(catName)}${company ? ' • ' + escapeHtml(company) : ''}</span>
      <h1>${safeName}</h1>
      ${price ? `<div class="price">${escapeHtml(price)} ر.س</div>` : ''}
      <p class="desc">${safeDesc}</p>
      <div class="actions">
        <a href="${escapeAttrUrl(waHref)}" target="_blank" class="btn btn-wa">💬 طلب فوري عبر واتساب</a>
        <a href="${SITE_ORIGIN}/" class="btn btn-store">🏪 تصفح جميع منتجات الشاطري</a>
      </div>
    </div>
  </div>
</body>
</html>`;

    res.setHeader('Content-Type', 'text/html; charset=utf-8');
    res.setHeader('Cache-Control', 'public, max-age=60, s-maxage=60, stale-while-revalidate=300');
    return res.status(found ? 200 : 404).send(html);
  } catch (err) {
    console.error('Functions shareProxy error:', err);
    return res.redirect(302, `${SITE_ORIGIN}/`);
  }
});

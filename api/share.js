/**
 * Dynamic Open Graph & Social Share Proxy for Al-Shatiri Building Materials
 * Ensures newly added products & posts IMMEDIATELY show their real image,
 * title, price, and description on WhatsApp, Facebook, Telegram, X, and iMessage.
 */

const PROJECT_ID = 'building-equipment';
const FIRESTORE_BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;
const SITE_ORIGIN = 'https://alshatri.online';
const FALLBACK_LOGO = `${SITE_ORIGIN}/assets/images/logo.png`;

const BOT_UA_REGEX = /WhatsApp|facebookexternalhit|Facebot|Twitterbot|TelegramBot|Slackbot|LinkedInBot|Discordbot|Pinterest|Googlebot|bingbot|Applebot|Embedly|vkShare|SkypeUriPreview|Snapchat|Line|Viber|okhttp|curl|Wget/i;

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
    for (const key of Object.keys(fields)) {
      obj[key] = parseFirestoreField(fields[key]);
    }
    return obj;
  }
  if ('arrayValue' in field) {
    return (field.arrayValue.values || []).map(parseFirestoreField);
  }
  return null;
}

function parseDocument(doc) {
  if (!doc || !doc.fields) return null;
  const data = {};
  const parts = doc.name ? doc.name.split('/') : [];
  data.id = parts[parts.length - 1] || '';
  for (const key of Object.keys(doc.fields)) {
    data[key] = parseFirestoreField(doc.fields[key]);
  }
  return data;
}

function normalizeImageUrl(rawUrl) {
  if (!rawUrl || typeof rawUrl !== 'string') return FALLBACK_LOGO;
  const trimmed = rawUrl.trim();
  if (!trimmed) return FALLBACK_LOGO;
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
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

async function fetchFirestoreDoc(collection, id) {
  const url = `${FIRESTORE_BASE}/${encodeURIComponent(collection)}/${encodeURIComponent(id)}`;
  const res = await fetch(url, {
    headers: { 'Cache-Control': 'no-cache' }
  });
  if (!res.ok) return null;
  const json = await res.json();
  return parseDocument(json);
}

module.exports = async function handler(req, res) {
  try {
    const type = (req.query.type === 'post') ? 'post' : 'tool';
    const rawId = Array.isArray(req.query.id) ? req.query.id[0] : (req.query.id || '');
    const id = decodeURIComponent(String(rawId)).replace(/\/+$/, '').trim();

    if (!id) {
      res.writeHead(302, { Location: `${SITE_ORIGIN}/` });
      return res.end();
    }

    const ua = req.headers['user-agent'] || '';
    const isBot = BOT_UA_REGEX.test(ua);
    const host = req.headers['x-forwarded-host'] || req.headers.host || 'alshatri.online';
    const proto = req.headers['x-forwarded-proto'] || 'https';
    const proxyUrl = `${proto}://${host}/${type}/${encodeURIComponent(id)}${type === 'tool' ? '/' : ''}`;
    const targetUrl = `${SITE_ORIGIN}/${type}/${encodeURIComponent(id)}${type === 'tool' ? '/' : ''}`;

    let title = 'الشاطري لمواد البناء والعوازل | شركة علي الشاطري التجارية';
    let description = 'تسوق كافة مواد البناء والعوازل والسباكة والكهرباء بأفضل الأسعار بالجملة والتجزئة من شركة علي الشاطري التجارية بجدة والمملكة.';
    let imageUrl = FALLBACK_LOGO;
    let priceHtml = '';
    let priceMetaHtml = '';
    let jsonLd = '';

    if (type === 'tool') {
      const tool = await fetchFirestoreDoc('buildingTools', id);
      if (tool) {
        const name = (tool.name || 'منتج من الشاطري لمواد البناء').trim();
        const priceNum = parseFloat(tool.price || 0);
        const price = isNaN(priceNum) ? '0.00' : priceNum.toFixed(2);
        const catName = (tool.category && tool.category.name) ? String(tool.category.name).trim() : 'مواد بناء وعوازل';
        const rawImage = (Array.isArray(tool.images) && tool.images.length > 0)
          ? tool.images[0]
          : (tool.image || '');

        imageUrl = normalizeImageUrl(rawImage);
        title = `${name} | سعر ${price} ريال | الشاطري لمواد البناء`;
        description = (tool.description && String(tool.description).trim())
          ? String(tool.description).trim()
          : `${name} - السعر: ${price} ر.س. القسم: ${catName}. متوفر لدى شركة علي الشاطري التجارية لتوريد مواد البناء والعوازل.`;

        priceHtml = `<div class="price">${escapeHtml(price)} ر.س</div>`;
        priceMetaHtml = `
  <meta property="product:price:currency" content="SAR">
  <meta property="product:price:amount" content="${escapeHtml(price)}">`;

        const inStock = (tool.quantity === undefined || tool.quantity === null || parseInt(tool.quantity, 10) > 0);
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
            name: (tool.companyName && String(tool.companyName).trim()) || 'شركة علي الشاطري التجارية'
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
      const post = await fetchFirestoreDoc('posts', id);
      if (post) {
        const text = (post.description || post.title || 'عروض وخصومات الشاطري لمواد البناء').trim();
        const shortTitle = text.length > 70 ? text.slice(0, 67) + '...' : text;
        title = `${shortTitle} | شركة علي الشاطري التجارية`;
        description = text;
        const rawImage = post.image || (Array.isArray(post.images) && post.images[0]) || '';
        imageUrl = normalizeImageUrl(rawImage);
      }
    }

    const imageType = await resolveImageType(imageUrl);
    const imageTypeMeta = imageType ? `\n  <meta property="og:image:type" content="${imageType}">` : '';
    const safeTitle = escapeHtml(title);
    const safeDesc = escapeHtml(description);
    const safeImgAttr = escapeAttrUrl(imageUrl);
    const redirectScript = isBot
      ? ''
      : `\n  <script>window.location.replace(${JSON.stringify(targetUrl)});</script>`;

    const html = `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${safeTitle}</title>
  <meta name="description" content="${safeDesc}">
  <link rel="canonical" href="${escapeAttrUrl(targetUrl)}">

  <!-- Open Graph / WhatsApp / Facebook -->
  <meta property="og:type" content="product">
  <meta property="og:site_name" content="شركة علي الشاطري التجارية">
  <meta property="og:title" content="${safeTitle}">
  <meta property="og:description" content="${safeDesc}">
  <meta property="og:image" content="${safeImgAttr}">
  <meta property="og:image:secure_url" content="${safeImgAttr}">${imageTypeMeta}
  <meta property="og:image:alt" content="${safeTitle}">
  <meta property="og:url" content="${escapeAttrUrl(proxyUrl)}">${priceMetaHtml}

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

  ${jsonLd}${redirectScript}
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; background: #f8fafc; color: #0f172a; margin: 0; padding: 24px; display: flex; align-items: center; justify-content: center; min-height: 100vh; }
    .card { max-width: 440px; width: 100%; background: #fff; border-radius: 16px; box-shadow: 0 10px 30px rgba(0,0,0,0.08); padding: 20px; text-align: center; }
    .card img { width: 100%; max-height: 280px; object-fit: contain; border-radius: 12px; background: #f1f5f9; margin-bottom: 14px; }
    .card h1 { font-size: 18px; margin: 0 0 8px; color: #01417E; }
    .price { font-size: 20px; font-weight: 800; color: #059669; margin-bottom: 10px; }
    .card p { font-size: 13.5px; color: #475569; line-height: 1.6; margin: 0 0 18px; }
    .btn { display: inline-block; background: #01417E; color: #fff; text-decoration: none; padding: 12px 24px; border-radius: 10px; font-weight: 700; font-size: 14px; }
  </style>
</head>
<body>
  <div class="card">
    <img src="${safeImgAttr}" alt="${safeTitle}">
    <h1>${safeTitle}</h1>
    ${priceHtml}
    <p>${safeDesc}</p>
    <a class="btn" href="${escapeAttrUrl(targetUrl)}">فتح المنتج في المتجر</a>
  </div>
</body>
</html>`;

    res.setHeader('Content-Type', 'text/html; charset=utf-8');
    res.setHeader('Cache-Control', 'private, no-cache, no-store, must-revalidate');
    res.setHeader('Vary', 'User-Agent');
    return res.status(200).send(html);
  } catch (err) {
    console.error('Share proxy error:', err);
    res.writeHead(302, { Location: `${SITE_ORIGIN}/` });
    return res.end();
  }
};

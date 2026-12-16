/**
 * Cloudflare Worker: Instant Dynamic Open Graph & SEO Injector for alshatri.online
 * Free Tier: 100,000 requests/day forever.
 *
 * How it works:
 * 1. Fetches the response from Firebase Hosting (origin).
 * 2. For /tool/{id}/ or /post/{id}/, if the page is already pre-rendered on Firebase,
 *    returns it directly as-is.
 * 3. If it's a brand-new product/post not yet pre-rendered (origin served the generic
 *    fallback /tool/index.html or /post/index.html), fetches live data from Firestore
 *    in ~50ms and injects the real product image, title, description, canonical, and JSON-LD
 *    so WhatsApp, Facebook, Telegram, and Googlebot see the real product immediately.
 *
 * Route in Cloudflare:
 *   alshatri.online/tool/*
 *   alshatri.online/post/*
 */

const PROJECT_ID = 'building-equipment';
const FIRESTORE_BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;
const SITE_ORIGIN = 'https://alshatri.online';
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

function parseField(f) {
  if (!f) return null;
  if ('stringValue' in f) return f.stringValue;
  if ('integerValue' in f) return parseInt(f.integerValue, 10);
  if ('doubleValue' in f) return parseFloat(f.doubleValue);
  if ('booleanValue' in f) return f.booleanValue;
  if ('timestampValue' in f) return f.timestampValue;
  if ('nullValue' in f) return null;
  if ('mapValue' in f) {
    const o = {};
    const fields = f.mapValue.fields || {};
    for (const k of Object.keys(fields)) o[k] = parseField(fields[k]);
    return o;
  }
  if ('arrayValue' in f) return (f.arrayValue.values || []).map(parseField);
  return null;
}

async function fetchFirestoreDoc(collection, id) {
  const url = `${FIRESTORE_BASE}/${encodeURIComponent(collection)}/${encodeURIComponent(id)}`;
  const res = await fetch(url, { cf: { cacheTtl: 30, cacheEverything: false } });
  if (!res.ok) return null;
  const doc = await res.json();
  if (!doc || !doc.fields) return null;
  const data = { id };
  for (const k of Object.keys(doc.fields)) {
    data[k] = parseField(doc.fields[k]);
  }
  return data;
}

function normalizeImageUrl(raw) {
  if (!raw || typeof raw !== 'string') return FALLBACK_LOGO;
  const trimmed = raw.trim();
  if (!trimmed) return FALLBACK_LOGO;
  if (/^https?:\/\//i.test(trimmed)) return trimmed;
  return `${SITE_ORIGIN}/${trimmed.replace(/^\/+/, '')}`;
}

async function detectImageType(url) {
  const clean = (url || '').split('?')[0].toLowerCase();
  if (clean.endsWith('.png')) return 'image/png';
  if (clean.endsWith('.webp')) return 'image/webp';
  if (clean.endsWith('.jpg') || clean.endsWith('.jpeg')) return 'image/jpeg';
  try {
    const r = await fetch(url, { method: 'HEAD' });
    if (r.ok) {
      const ct = (r.headers.get('content-type') || '').split(';')[0].trim().toLowerCase();
      if (ct.startsWith('image/')) return ct;
    }
  } catch (_) {}
  return '';
}

function extractLastSegmentId(pathname, prefix) {
  const regex = new RegExp(`/${prefix}/([^/?#]+)`, 'g');
  const matches = pathname.match(regex);
  if (!matches || matches.length === 0) return '';
  return decodeURIComponent(matches[matches.length - 1].replace(new RegExp(`^/${prefix}/`), '')).replace(/\/+$/, '');
}

export default {
  async fetch(request) {
    const url = new URL(request.url);
    const pathname = url.pathname || '/';

    const isTool = pathname.startsWith('/tool/');
    const isPost = pathname.startsWith('/post/');
    if (!isTool && !isPost) {
      return fetch(request);
    }

    const type = isTool ? 'tool' : 'post';
    const id = extractLastSegmentId(pathname, type);

    // Fetch origin page from Firebase Hosting
    const originRes = await fetch(request);
    const contentType = originRes.headers.get('content-type') || '';
    if (!id || !contentType.includes('text/html')) {
      return originRes;
    }

    const html = await originRes.text();

    // If Firebase already served a pre-rendered page for this exact ID, return as-is
    const expectedCanonical = `${SITE_ORIGIN}/${type}/${encodeURIComponent(id)}/`;
    if (html.includes(`href="${expectedCanonical}"`) || html.includes(`href="${SITE_ORIGIN}/${type}/${encodeURIComponent(id)}"`)) {
      return new Response(html, {
        status: originRes.status,
        headers: originRes.headers
      });
    }

    // Otherwise, origin served the generic fallback (/tool/index.html or /post/index.html)
    // Inject live Firestore metadata so bots/WhatsApp see the real product image immediately
    let title = 'الشاطري لمواد البناء والعوازل | شركة علي الشاطري التجارية';
    let description = 'تسوق كافة مواد البناء والعوازل والسباكة والكهرباء بأفضل الأسعار من شركة علي الشاطري التجارية.';
    let imageUrl = FALLBACK_LOGO;
    let price = '';
    let jsonLdScript = '';

    if (type === 'tool') {
      const tool = await fetchFirestoreDoc('buildingTools', id);
      if (!tool) {
        return new Response(html, { status: originRes.status, headers: originRes.headers });
      }
      const name = (tool.name || 'منتج من الشاطري').trim();
      const priceNum = parseFloat(tool.price || 0);
      price = isNaN(priceNum) ? '0.00' : priceNum.toFixed(2);
      const catName = (tool.category && tool.category.name) ? String(tool.category.name).trim() : 'مواد بناء وعوازل';
      const rawImg = (Array.isArray(tool.images) && tool.images.length > 0 && tool.images[0]) ? tool.images[0] : (tool.image || '');
      imageUrl = normalizeImageUrl(rawImg);
      title = `${name} | سعر ${price} ريال | الشاطري لمواد البناء`;
      description = (tool.description && String(tool.description).trim())
        ? String(tool.description).trim()
        : `${name} - السعر: ${price} ر.س. القسم: ${catName}. متوفر لدى شركة علي الشاطري التجارية بجدة والمملكة.`;

      const inStock = (tool.quantity === undefined || tool.quantity === null || parseInt(tool.quantity, 10) > 0);
      jsonLdScript = `<script type="application/ld+json">${JSON.stringify({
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
          url: expectedCanonical,
          priceCurrency: 'SAR',
          price,
          availability: inStock ? 'https://schema.org/InStock' : 'https://schema.org/OutOfStock'
        }
      }).replace(/</g, '\\u003c')}</script>`;
    } else {
      const post = await fetchFirestoreDoc('posts', id);
      if (!post) {
        return new Response(html, { status: originRes.status, headers: originRes.headers });
      }
      const text = (post.description || post.title || 'عروض الشاطري لمواد البناء').trim();
      title = `${text.length > 70 ? text.slice(0, 67) + '...' : text} | شركة علي الشاطري التجارية`;
      description = text;
      const rawImg = post.image || (Array.isArray(post.images) && post.images[0]) || '';
      imageUrl = normalizeImageUrl(rawImg);
    }

    const imgType = await detectImageType(imageUrl);
    const safeTitle = escapeHtml(title);
    const safeDesc = escapeHtml(description);
    const safeImg = imageUrl.replace(/"/g, '&quot;');
    const safeCanon = expectedCanonical.replace(/"/g, '&quot;');

    const dynamicMetaBlock = `
  <title id="pageTitle">${safeTitle}</title>
  <meta name="description" id="metaDescription" content="${safeDesc}">
  <link rel="canonical" id="canonicalUrl" href="${safeCanon}">
  <meta property="og:type" content="website">
  <meta property="og:title" id="ogTitle" content="${safeTitle}">
  <meta property="og:description" id="ogDescription" content="${safeDesc}">
  <meta property="og:image" id="ogImage" content="${safeImg}">
  <meta property="og:image:secure_url" content="${safeImg}">${imgType ? `\n  <meta property="og:image:type" content="${imgType}">` : ''}
  <meta property="og:url" id="ogUrl" content="${safeCanon}">
  <meta property="og:site_name" content="شركة علي الشاطري التجارية">${price ? `\n  <meta property="product:price:currency" content="SAR">\n  <meta property="product:price:amount" id="ogPrice" content="${escapeHtml(price)}">` : ''}
  <meta itemprop="image" id="itempropImage" content="${safeImg}">
  <link rel="image_src" id="linkImageSrc" href="${safeImg}">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" id="twTitle" content="${safeTitle}">
  <meta name="twitter:description" id="twDescription" content="${safeDesc}">
  <meta name="twitter:image" id="twImage" content="${safeImg}">
  ${jsonLdScript}`;

    // Strip generic fallback meta tags and inject the live product meta tags
    let patched = html
      .replace(/<title[^>]*>[\s\S]*?<\/title>/i, '')
      .replace(/<meta[^>]*name=["']description["'][^>]*>/gi, '')
      .replace(/<link[^>]*rel=["']canonical["'][^>]*>/gi, '')
      .replace(/<meta[^>]*property=["']og:[^"']+["'][^>]*>/gi, '')
      .replace(/<meta[^>]*property=["']product:price:[^"']+["'][^>]*>/gi, '')
      .replace(/<meta[^>]*itemprop=["']image["'][^>]*>/gi, '')
      .replace(/<link[^>]*rel=["']image_src["'][^>]*>/gi, '')
      .replace(/<meta[^>]*name=["']twitter:[^"']+["'][^>]*>/gi, '')
      .replace(/<meta charset="UTF-8">/i, `<meta charset="UTF-8">${dynamicMetaBlock}`);

    const headers = new Headers(originRes.headers);
    headers.set('Content-Type', 'text/html; charset=utf-8');
    headers.set('Cache-Control', 'no-cache, no-store, must-revalidate');

    return new Response(patched, { status: 200, headers });
  }
};

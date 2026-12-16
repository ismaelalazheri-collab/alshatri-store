/**
 * Shatiri Catalog & Category Pages Live Hydration Script
 * Ensures all product cards in /products/ and /category/[id]/
 * display the live price and data from Firestore & local overrides.
 */
(function() {
  function getOverrides() {
    var overrides = {};
    try {
      var s1 = localStorage.getItem('shatiri_tool_overrides_v1');
      if (s1) Object.assign(overrides, JSON.parse(s1));
    } catch (e) {}
    try {
      var s2 = localStorage.getItem('shatiri_local_overrides');
      if (s2) Object.assign(overrides, JSON.parse(s2));
    } catch (e) {}
    try {
      var s3 = localStorage.getItem('shatiri_live_prices');
      if (s3) {
        var lp = JSON.parse(s3);
        for (var k in lp) {
          if (!overrides[k]) overrides[k] = { id: k, price: lp[k] };
          else if (overrides[k].price === undefined) overrides[k].price = lp[k];
        }
      }
    } catch (e) {}
    return overrides;
  }

  function applyPricesToDom(priceMap) {
    if (!priceMap || Object.keys(priceMap).length === 0) return;
    var cards = document.querySelectorAll('.product-item-card, .flutter-product-card-wrap');
    cards.forEach(function(card) {
      var toolId = card.getAttribute('data-id');
      if (!toolId) {
        var link = card.querySelector('a[href*="/tool/"]');
        if (link) {
          var m = (link.getAttribute('href') || '').match(/\/tool\/([^/?#]+)/);
          if (m) toolId = m[1];
        }
      }
      if (!toolId) return;

      var toolData = priceMap[toolId];
      if (!toolData) return;

      var newPrice = (typeof toolData === 'number') ? toolData : (toolData.price !== undefined ? parseFloat(toolData.price) : null);
      if (newPrice != null && !isNaN(newPrice)) {
        var priceEl = card.querySelector('.product-card-price, .tool-price-badge-pill');
        if (priceEl) {
          if (priceEl.classList.contains('product-card-price')) {
            priceEl.innerHTML = newPrice.toFixed(2) + ' <small>ر.س</small>';
          } else {
            priceEl.textContent = newPrice.toFixed(2) + ' ر.س';
          }
        }
      }

      if (toolData.name) {
        var titleEl = card.querySelector('.product-card-title, .tool-name-text');
        if (titleEl && toolData.name !== titleEl.textContent) {
          titleEl.textContent = toolData.name;
        }
      }
    });
  }

  // Phase 1: Instant local pass (0ms)
  var initialOverrides = getOverrides();
  applyPricesToDom(initialOverrides);

  // Phase 2: Live Firestore batch fetch with pagination
  var BASE_URL = 'https://firestore.googleapis.com/v1/projects/building-equipment/databases/(default)/documents/buildingTools';
  var livePriceMap = {};
  try {
    var cachedLive = localStorage.getItem('shatiri_live_prices');
    if (cachedLive) livePriceMap = JSON.parse(cachedLive) || {};
  } catch (e) {}

  function parseField(f) {
    if (!f) return null;
    if ('stringValue' in f) return f.stringValue;
    if ('integerValue' in f) return parseInt(f.integerValue, 10);
    if ('doubleValue' in f) return parseFloat(f.doubleValue);
    if ('booleanValue' in f) return f.booleanValue;
    return null;
  }

  function fetchPage(pageToken) {
    var url = BASE_URL + '?pageSize=300' + (pageToken ? '&pageToken=' + encodeURIComponent(pageToken) : '');
    fetch(url, {
      cache: 'no-store',
      headers: { 'Cache-Control': 'no-cache, no-store' }
    })
    .then(function(res) {
      if (!res.ok) return null;
      return res.json();
    })
    .then(function(json) {
      if (!json || !json.documents) return;
      var batchMap = {};
      json.documents.forEach(function(doc) {
        var pathParts = doc.name ? doc.name.split('/') : [];
        var id = pathParts[pathParts.length - 1];
        if (id && doc.fields) {
          var pVal = parseField(doc.fields.price);
          var nVal = parseField(doc.fields.name);
          if (pVal != null) {
            batchMap[id] = { id: id, price: pVal, name: nVal };
            livePriceMap[id] = pVal;
          }
        }
      });
      // Apply batch immediately to visible DOM
      applyPricesToDom(batchMap);

      if (json.nextPageToken) {
        fetchPage(json.nextPageToken);
      } else {
        // Cache all live prices in localStorage for instant 0ms access on future page loads
        try {
          localStorage.setItem('shatiri_live_prices', JSON.stringify(livePriceMap));
        } catch (e) {}
      }
    })
    .catch(function(err) {
      console.warn('Catalog hydration network error:', err);
    });
  }

  // Start background live sync
  fetchPage('');
})();

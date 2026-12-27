/**
 * Shatiri Product Page Live Hydration Script
 * Ensures product details (price, stock, name, description, whatsapp link)
 * are always 100% synchronized with live Firestore data even on pre-rendered static pages.
 */
(function() {
  var path = window.location.pathname;
  var matches = path.match(/\/tool\/([^/?#]+)/g);
  if (!matches || matches.length === 0) return;
  var toolId = decodeURIComponent(matches[matches.length - 1].replace(/^\/tool\//, '')).replace(/\/$/, '');
  if (!toolId) return;

  function updatePageWithTool(tool) {
    if (!tool) return;
    
    // 1. Update Price
    if (tool.price !== undefined && tool.price !== null) {
      var p = parseFloat(tool.price);
      if (!isNaN(p)) {
        var priceEl = document.getElementById('toolPrice');
        if (priceEl) priceEl.textContent = p.toFixed(2);
        var ogPrice = document.getElementById('ogPrice');
        if (ogPrice) ogPrice.setAttribute('content', p.toFixed(2));
      }
    }

    // 2. Update Name
    if (tool.name) {
      var nameEl = document.getElementById('toolName');
      if (nameEl) nameEl.textContent = tool.name;
    }

    // 3. Update Description
    if (tool.description) {
      var descEl = document.getElementById('toolDesc') || document.getElementById('toolDescription');
      if (descEl) descEl.textContent = tool.description;
    }

    // 4. Update Images
    if (tool.images && tool.images.length > 0 && tool.images[0]) {
      var imgEl = document.getElementById('mainProductImg') || document.getElementById('toolImg');
      if (imgEl && imgEl.src !== tool.images[0]) {
        imgEl.src = tool.images[0];
      }
    }

    // 5. Update Stock
    if (tool.quantity !== undefined && tool.quantity !== null) {
      var q = parseInt(tool.quantity, 10);
      var stockEl = document.getElementById('toolStock');
      if (stockEl) {
        if (q <= 0) {
          stockEl.textContent = 'نفدت الكمية حالياً';
          stockEl.className = 'badge-pill badge-stock-out';
        } else {
          stockEl.textContent = 'متوفر بالمخزون (' + q + ' قطعة)';
          stockEl.className = 'badge-pill badge-stock-in';
        }
      }
    }

    // 6. Update WhatsApp link
    var waBtn = document.getElementById('whatsappOrderBtn') || document.getElementById('whatsappBtn');
    if (waBtn) {
      var pVal = (tool.price !== undefined && tool.price !== null) ? parseFloat(tool.price).toFixed(2) : (document.getElementById('toolPrice') ? document.getElementById('toolPrice').textContent.trim() : '');
      var nVal = tool.name || (document.getElementById('toolName') ? document.getElementById('toolName').textContent.trim() : '');
      var cUrl = 'https://alshatri.online/tool/' + encodeURIComponent(toolId) + '/';
      var waMsg = 'مرحباً شركة علي الشاطري لمواد البناء، أود الاستفسار عن وطلب المنتج:\n' +
        '• الاسم: ' + nVal + '\n' +
        (pVal ? ('• السعر: ' + pVal + ' ر.س\n') : '') +
        '• الرابط: ' + cUrl;
      waBtn.href = 'https://wa.me/966573166318?text=' + encodeURIComponent(waMsg);
    }

    // 7. Update in-memory tool reference so Cart button adds with updated price
    if (typeof currentTool !== 'undefined' && currentTool) {
      Object.assign(currentTool, tool);
    }
    if (window.currentTool) {
      Object.assign(window.currentTool, tool);
    }
  }

  // Phase 1: Fast local override (instant 0ms if edited in this browser)
  try {
    var raw1 = localStorage.getItem('shatiri_tool_overrides_v1');
    if (raw1) {
      var ov1 = JSON.parse(raw1);
      if (ov1 && ov1[toolId]) updatePageWithTool(ov1[toolId]);
    }
    var raw2 = localStorage.getItem('shatiri_local_overrides');
    if (raw2) {
      var ov2 = JSON.parse(raw2);
      if (ov2 && ov2[toolId]) updatePageWithTool(ov2[toolId]);
    }
    var raw3 = localStorage.getItem('shatiri_live_prices');
    if (raw3) {
      var ov3 = JSON.parse(raw3);
      if (ov3 && ov3[toolId]) updatePageWithTool({ id: toolId, price: ov3[toolId] });
    }
  } catch (e) {}

  // Phase 2: Smart Back Button & History Navigation in Breadcrumbs
  function injectSmartBackButton() {
    var bc = document.querySelector('.breadcrumbs');
    if (bc && !document.getElementById('smartProductBackBtn')) {
      var safeBackLink = document.querySelector('.app-bar-back');
      var btn = document.createElement('a');
      btn.id = 'smartProductBackBtn';
      btn.href = safeBackLink ? safeBackLink.href : '/';
      btn.style.cssText = 'display:inline-flex;align-items:center;gap:6px;padding:4px 12px;background:#f1f5f9;border:1px solid #cbd5e1;border-radius:8px;color:#01417E;font-size:12.5px;font-weight:700;text-decoration:none;margin-left:10px;cursor:pointer;transition:all 0.15s ease;';
      btn.innerHTML = '← رجوع';
      btn.onclick = function(e) {
        e.preventDefault();
        if (safeBackLink) safeBackLink.click();
        else window.location.href = btn.href;
      };
      bc.insertBefore(btn, bc.firstChild);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', injectSmartBackButton);
  } else {
    injectSmartBackButton();
  }

  // Phase 3: Live Firestore REST fetch (always fresh)
  var firestoreUrl = 'https://firestore.googleapis.com/v1/projects/building-equipment/databases/(default)/documents/buildingTools/' + encodeURIComponent(toolId);
  fetch(firestoreUrl, {
    cache: 'no-store',
    headers: { 'Cache-Control': 'no-cache, no-store' }
  })
    .then(function(res) {
      if (!res.ok) return null;
      return res.json();
    })
    .then(function(doc) {
      if (!doc || !doc.fields) return;
      function parseField(f) {
        if (!f) return null;
        if ('stringValue' in f) return f.stringValue;
        if ('integerValue' in f) return parseInt(f.integerValue, 10);
        if ('doubleValue' in f) return parseFloat(f.doubleValue);
        if ('booleanValue' in f) return f.booleanValue;
        if ('arrayValue' in f) return (f.arrayValue.values || []).map(parseField);
        if ('mapValue' in f) {
          var res = {};
          var flds = f.mapValue.fields || {};
          for (var k in flds) res[k] = parseField(flds[k]);
          return res;
        }
        return null;
      }
      var live = { id: toolId };
      for (var k in doc.fields) {
        live[k] = parseField(doc.fields[k]);
      }
      updatePageWithTool(live);
    })
    .catch(function(err) {
      console.warn('Live tool hydration error:', err);
    });
})();

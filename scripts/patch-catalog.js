const fs = require('fs');
const content = fs.readFileSync('public/assets/js/app.js', 'utf8');

const start = content.indexOf('  function applyFiltersAndSort()');
const end = content.indexOf('  function renderToolsSkeleton()');

if (start === -1 || end === -1) {
  console.error('Could not find section boundaries!');
  process.exit(1);
}

const newSection = `  function applyFiltersAndSort() {
    let list = [...state.tools];

    // Filter by Category
    if (state.activeCategory !== 'all') {
      if (state.activeCategory === '__main_all__' && state.activeMainCategory) {
        const subNames = getSubCategories(state.activeMainCategory.id).map(s => s.name);
        const allowed = [state.activeMainCategory.name, ...subNames];
        list = list.filter(t => {
          const mainMatch = t.category && allowed.includes(t.category.name);
          const extraMatch = Array.isArray(t.extraCategories) && t.extraCategories.some(c => c && allowed.includes(c.name));
          return mainMatch || extraMatch;
        });
      } else {
        list = list.filter(t => {
          const mainMatch = t.category && t.category.name === state.activeCategory;
          const extraMatch = Array.isArray(t.extraCategories) && t.extraCategories.some(c => c && c.name === state.activeCategory);
          return mainMatch || extraMatch;
        });
      }
    }

    // Filter by Company
    if (state.selectedCompany) {
      list = list.filter(t => t.companyName === state.selectedCompany);
    }

    // Filter by Search Query
    if (state.searchQuery) {
      const q = state.searchQuery.toLowerCase().trim();
      list = list.filter(t => {
        const nameMatch = t.name && t.name.toLowerCase().includes(q);
        const compMatch = t.companyName && t.companyName.toLowerCase().includes(q);
        const catMatch = t.category && t.category.name && t.category.name.toLowerCase().includes(q);
        const keywordMatch = Array.isArray(t.keywords) && t.keywords.some(k => k && k.toLowerCase().includes(q));
        return nameMatch || compMatch || catMatch || keywordMatch;
      });
    }

    // Sort
    if (state.sortBy === 'best_seller') {
      list.sort((a, b) => (b.bestSeller || 0) - (a.bestSeller || 0));
    } else if (state.sortBy === 'price_low') {
      list.sort((a, b) => (parseFloat(a.price) || 0) - (parseFloat(b.price) || 0));
    } else if (state.sortBy === 'price_high') {
      list.sort((a, b) => (parseFloat(b.price) || 0) - (parseFloat(a.price) || 0));
    } else if (state.sortBy === 'newest') {
      list.sort((a, b) => new Date(b.timestamp || 0) - new Date(a.timestamp || 0));
    }

    state.filteredTools = list;

    // Reset infinite-scroll state and render first batch
    state.catalogPage = 0;
    state.catalogPageSize = 40;
    const container = document.getElementById('catalogProductsGrid');
    if (container) {
      if (list.length === 0) {
        container.innerHTML = \`
          <div style="grid-column: 1 / -1; text-align: center; padding: 50px 20px; background: #fff; border-radius: var(--radius-lg); border: 1.5px dashed var(--border-color);">
            <img src="assets/images/empty_cart.webp" style="width: 100px; margin: 0 auto 14px; opacity: 0.7;" alt="فارغ" />
            <h4 style="font-size: 16px; color: var(--text-main); margin-bottom: 6px;">لا توجد أصناف مطابقة</h4>
            <p style="font-size: 13px; color: var(--text-muted);">جرب تغيير خيارات البحث أو تصفح قسم آخر.</p>
          </div>
        \`;
      } else {
        container.innerHTML = '';
        appendProductBatch(container, list, 0, state.catalogPageSize);
        state.catalogPage = 1;
        setupCatalogInfiniteScroll(container, list);
      }
    }

    const countLabel = document.getElementById('catalogResultsCount');
    if (countLabel) {
      countLabel.textContent = \`تم العثور على (\${list.length}) صنف\`;
    }
  }

  // ── Infinite Scroll ────────────────────────────────────────────────────────
  let _catalogScrollObserver = null;
  let _catalogSentinel = null;

  function setupCatalogInfiniteScroll(container, list) {
    // Disconnect old observer and remove old sentinel
    if (_catalogScrollObserver) { _catalogScrollObserver.disconnect(); _catalogScrollObserver = null; }
    if (_catalogSentinel && _catalogSentinel.parentNode) _catalogSentinel.parentNode.removeChild(_catalogSentinel);

    if (state.catalogPage * state.catalogPageSize >= list.length) return;

    _catalogSentinel = document.createElement('div');
    _catalogSentinel.id = 'catalogScrollSentinel';
    _catalogSentinel.style.cssText = 'grid-column: 1 / -1; height: 1px;';
    container.appendChild(_catalogSentinel);

    _catalogScrollObserver = new IntersectionObserver((entries) => {
      if (!entries[0].isIntersecting) return;
      const start = state.catalogPage * state.catalogPageSize;
      if (start >= list.length) {
        _catalogScrollObserver.disconnect();
        if (_catalogSentinel && _catalogSentinel.parentNode) _catalogSentinel.parentNode.removeChild(_catalogSentinel);
        return;
      }
      appendProductBatch(container, list, start, state.catalogPageSize);
      state.catalogPage++;
      if (state.catalogPage * state.catalogPageSize >= list.length) {
        _catalogScrollObserver.disconnect();
        if (_catalogSentinel && _catalogSentinel.parentNode) _catalogSentinel.parentNode.removeChild(_catalogSentinel);
      }
    }, { rootMargin: '300px' });

    _catalogScrollObserver.observe(_catalogSentinel);
  }

  function appendProductBatch(container, list, start, count) {
    const end = Math.min(start + count, list.length);
    const fragment = document.createDocumentFragment();
    for (let i = start; i < end; i++) {
      fragment.appendChild(createProductCardElement(list[i]));
    }

    const sentinel = document.getElementById('catalogScrollSentinel');
    if (sentinel) container.removeChild(sentinel);

    container.appendChild(fragment);

    // Attach cart button events only on un-initialized cards
    container.querySelectorAll('.flutter-product-card-wrap:not([data-events])').forEach(card => {
      card.setAttribute('data-events', '1');
      const btn = card.querySelector('.quick-add');
      if (btn) {
        btn.addEventListener('click', (e) => {
          e.preventDefault(); e.stopPropagation();
          const id = btn.getAttribute('data-id');
          const tool = state.tools.find(t => t.id === id);
          if (tool) {
            if ((tool.subTools && tool.subTools.length > 0) || (tool.colors && tool.colors.length > 0)) {
              window.location.href = '/tool/' + encodeURIComponent(tool.id);
            } else {
              window.ShatiriCart.addItem(tool, 1);
              showToast('تمت إضافة «' + tool.name + '» إلى السلة', 'success');
            }
          }
        });
      }
    });

    if (sentinel) container.appendChild(sentinel);

    // Start observing new lazy images
    activateLazyImages(container);
  }

  // ── Lazy Image Loading (IntersectionObserver) ─────────────────────────────
  let _imgObserver = null;

  function getImgObserver() {
    if (!_imgObserver) {
      _imgObserver = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
          if (!entry.isIntersecting) return;
          const img = entry.target;
          const src = img.getAttribute('data-src');
          if (src) {
            img.src = src;
            img.removeAttribute('data-src');
          }
          _imgObserver.unobserve(img);
        });
      }, { rootMargin: '200px' });
    }
    return _imgObserver;
  }

  function activateLazyImages(container) {
    const obs = getImgObserver();
    container.querySelectorAll('img[data-src]').forEach(img => obs.observe(img));
  }

  // ── Build a single product card <div> element ─────────────────────────────
  function createProductCardElement(tool) {
    const img = (tool.images && tool.images.length > 0) ? tool.images[0] : 'assets/images/logo.png';
    const price = parseFloat(tool.price || 0).toFixed(2);
    const location = tool.location || tool.companyName || 'جدة - شركة الشاطري';

    const wrap = document.createElement('div');
    wrap.className = 'flutter-product-card-wrap';
    wrap.setAttribute('data-id', tool.id);
    wrap.innerHTML =
      '<a href="/tool/' + encodeURIComponent(tool.id) + '" class="tool-card-link" data-id="' + escapeHtml(tool.id) + '" style="text-decoration:none;color:inherit;display:block;">' +
        '<div class="tool-img-container">' +
          '<span class="tool-price-badge-pill">' + price + ' ر.س</span>' +
          '<img data-src="' + escapeHtml(img) + '" src="data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7"' +
               ' alt="' + escapeHtml(tool.name) + '" class="product-lazy-img"' +
               ' onerror="this.onerror=null;this.src=\'assets/images/logo.png\'" />' +
        '</div>' +
        '<div class="tool-name-text" title="' + escapeHtml(tool.name) + '">' + escapeHtml(tool.name) + '</div>' +
      '</a>' +
      '<div class="tool-location-text">📍 ' + escapeHtml(location) + '</div>' +
      '<button class="tool-add-cart-btn quick-add" data-id="' + escapeHtml(tool.id) + '">' +
        '<span>🛒</span><span>أضف للسلة</span>' +
      '</button>';
    return wrap;
  }

  function generateProductsHtml(toolsList) {
    // Kept for compatibility — rendering is now done via appendProductBatch
    if (!toolsList || toolsList.length === 0) {
      return '<div style="grid-column:1/-1;text-align:center;padding:50px 20px;">' +
             '<img src="assets/images/empty_cart.webp" style="width:100px;margin:0 auto 14px;opacity:0.7;" alt="فارغ" />' +
             '<h4>لا توجد أصناف مطابقة</h4></div>';
    }
    return '';
  }

  function attachProductCardEvents(container) {
    container.querySelectorAll('.quick-add').forEach(btn => {
      btn.addEventListener('click', (e) => {
        e.preventDefault();
        e.stopPropagation();
        const id = btn.getAttribute('data-id');
        const tool = state.tools.find(t => t.id === id);
        if (tool) {
          if ((tool.subTools && tool.subTools.length > 0) || (tool.colors && tool.colors.length > 0)) {
            window.location.href = '/tool/' + encodeURIComponent(tool.id);
          } else {
            window.ShatiriCart.addItem(tool, 1);
            showToast('تمت إضافة «' + tool.name + '» إلى السلة', 'success');
          }
        }
      });
    });
  }

`;

const newContent = content.slice(0, start) + newSection + content.slice(end);
fs.writeFileSync('public/assets/js/app.js', newContent, 'utf8');
console.log('Done! New file size:', newContent.length, 'bytes');
console.log('Replaced section of', end - start, 'chars with', newSection.length, 'chars');

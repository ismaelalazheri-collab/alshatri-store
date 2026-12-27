/**
 * Main Web Application & Unified Admin Dashboard Logic
 * Al-Shatiri Building Materials Store & Admin Management System
 */

document.addEventListener('DOMContentLoaded', async () => {
  // Global State
  const state = {
    currentView: 'home',
    adminActiveTab: 'overview',
    isAdminLoggedIn: false,
    categories: [],
    tools: [],
    filteredTools: [],
    orders: [],
    posts: [],
    companies: [],
    services: [],
    activeCategory: 'all',
    activeMainCategory: null,
    activeSubCategory: null,
    searchQuery: '',
    sortBy: 'default',
    selectedCompany: '',
    // Selected Tool for Modal
    selectedTool: null,
    selectedColor: null,
    selectedSubTool: null,
    selectedQty: 1,
    // Catalog infinite scroll state
    catalogPage: 0,
    catalogPageSize: 40,
    // Hero Slider items from Firebase/Local
    sliderItems: []
  };

  const DEFAULT_ADMIN_PASSCODE = 'shatiri2026';

  // Get the active admin passcode (custom or default)
  function getAdminPasscode() {
    return localStorage.getItem('shatiri_admin_pass') || DEFAULT_ADMIN_PASSCODE;
  }

  // Set a new admin passcode
  function setAdminPasscode(newPass) {
    localStorage.setItem('shatiri_admin_pass', newPass);
  }

  // Module-scoped state variables
  let _notifsPollInterval = null;
  let _catalogScrollObserver = null;
  let _catalogSentinel = null;
  let _sliderTimer = null;
  let editingToolId = null;
  let editingCatId = null;
  let editingSlideId = null;
  let activeOrderForAction = null;
  let lastHomeBackPressAt = 0;
  const HOME_BACK_CONFIRM_WINDOW_MS = 2000;

  function initializeHomeBackGuard() {
    const path = window.location.pathname.replace(/\/+$/, '') || '/';
    if (path !== '/' || window.location.hash) return;
    if (history.state && history.state.shatiriHomeBackGuard) return;
    try {
      history.pushState({ ...(history.state || {}), shatiriHomeBackGuard: true }, '', window.location.href);
    } catch (e) {}
  }

  // ==========================================
  // MODAL & BROWSER/WEBVIEW BACK BUTTON NAVIGATION
  // Requirement 6: Close open modals first, smooth view switching, no reloads
  // ==========================================
  function openModal(modalEl) {
    if (!modalEl) return;
    if (typeof modalEl === 'string') modalEl = document.getElementById(modalEl);
    if (!modalEl) return;
    modalEl.classList.add('open');
    try {
      history.pushState({ modalOpen: modalEl.id }, '');
    } catch (e) {}
  }

  function closeModal(modalEl) {
    if (!modalEl) return;
    if (typeof modalEl === 'string') modalEl = document.getElementById(modalEl);
    if (!modalEl) return;
    modalEl.classList.remove('open');
  }

  function handlePopState(e) {
    // 1. If any modal is currently open, close it first without navigating away
    const openModals = document.querySelectorAll('.modal-backdrop.open');
    if (openModals.length > 0) {
      openModals.forEach(m => m.classList.remove('open'));
      return;
    }

    const currentPath = window.location.pathname.replace(/\/+$/, '') || '/';
    if (state.currentView === 'home' && currentPath === '/' && !window.location.hash) {
      const now = Date.now();
      if (lastHomeBackPressAt && now - lastHomeBackPressAt <= HOME_BACK_CONFIRM_WINDOW_MS) {
        lastHomeBackPressAt = 0;
        try { history.back(); } catch (e) {}
        return;
      }

      lastHomeBackPressAt = now;
      try {
        history.pushState({ ...(history.state || {}), shatiriHomeBackGuard: true }, '', window.location.href);
      } catch (e) {}
      showToast('اضغط زر الرجوع مرة ثانية خلال ثانيتين للخروج', 'info');
      return;
    }
    lastHomeBackPressAt = 0;

    // 2. Handle category sub-navigation states (mainCategory / subCategory)
    const st = e && e.state;
    if (st && st.view === 'categories') {
      // Restore exact sub-state inside categories view
      if (state.currentView !== 'categories') {
        switchView('categories', false);
      }
      if (st.mainCatId) {
        const mainCat = state.categories.find(c => c.id === st.mainCatId);
        if (mainCat) {
          openMainCategory(mainCat, false); // false = don't push again
          if (st.subCatId) {
            const subCat = state.categories.find(c => c.id === st.subCatId);
            if (subCat) openSubCategory(subCat, false);
          }
        }
      } else {
        // No mainCatId => show root categories grid
        resetCategoryHierarchy();
      }
      return;
    }

    // 3. Delegate to URL routing engine
    handleUrlRouting(false);
  }

  function handleUrlRouting(pushHistory = false) {
    const path = window.location.pathname.replace(/\/$/, '') || '/';
    const hash = window.location.hash || '';
    const searchParams = new URLSearchParams(window.location.search);

    // 1. Admin URLs
    if (path === '/admin' || path.startsWith('/admin') ||
        path.startsWith('/dashboard') || path.startsWith('/control') ||
        hash === '#admin' || hash === '#dashboard' || hash.startsWith('#view=admin')) {
      openAdminDashboard();
      return;
    }

    // 2. Dedicated Company Page: /company/{id}
    if (path.startsWith('/company/')) {
      const compId = path.replace(/^\/company\//, '').replace(/\/$/, '');
      if (compId) {
        openCompanyPage(compId, pushHistory);
        return;
      }
    }

    // 3. Dedicated Search Page: /search or /search?q=...
    if (path === '/search' || path.startsWith('/search/')) {
      const q = searchParams.get('q') || '';
      openSearchPage(q, pushHistory);
      return;
    }

    // 4. Categories View: /categories or #view=categories
    if (path === '/categories' || hash === '#view=categories') {
      const mainCatId = searchParams.get('mainCatId') || searchParams.get('mainCategoryId');
      const subCatId = searchParams.get('subCatId') || searchParams.get('subCategoryId');
      const subCat = subCatId ? state.categories.find(c => c.id === subCatId) : null;
      let mainCat = mainCatId ? state.categories.find(c => c.id === mainCatId) : null;
      if (!mainCat && subCat && subCat.parentCategoryId) {
        mainCat = state.categories.find(c => c.id === subCat.parentCategoryId) || null;
      }

      switchView('categories', pushHistory);
      if (mainCat) {
        openMainCategory(mainCat, false);
        if (subCat && subCat.parentCategoryId === mainCat.id) {
          openSubCategory(subCat, false);
        }
      } else {
        resetCategoryHierarchy();
      }
      return;
    }

    // 4b. All Companies View: /companies or #view=companies
    if (path === '/companies' || hash === '#view=companies') {
      switchView('companies', pushHistory);
      return;
    }

    // 5. Cart View: #view=cart or /cart
    if (path === '/cart' || hash === '#view=cart') {
      switchView('cart', pushHistory);
      return;
    }

    // 6. Orders View: #view=orders or /orders
    if (path === '/orders' || hash === '#view=orders') {
      switchView('orders', pushHistory);
      return;
    }

    // 7. Settings View: #view=settings or /settings
    if (path === '/settings' || hash === '#view=settings') {
      switchView('settings', pushHistory);
      return;
    }

    // 8. Default: Home
    switchView('home', pushHistory);
  }

  // Expose globally for header, footer and inline handlers
  window.openAdminDashboard = openAdminDashboard;
  window.openSearchPage = openSearchPage;
  window.openCompanyPage = openCompanyPage;
  window.switchView = switchView;
  window.toggleCatDesc = function () {
    const text = document.getElementById('catDescText');
    const button = document.querySelector('.cat-desc-more');
    if (!text || !button) return;
    const clamped = text.classList.toggle('clamped');
    button.textContent = clamped ? 'عرض المزيد ▾' : 'عرض أقل ▴';
  };

  // Initialize
  checkAdminAuth();
  setupNavigation();
  setupEventListeners();
  initCartBadge();
  renderHomeImageSlider();
  initOrderNotificationSystem();
  initAdminSearchAndFilters();
  window.addEventListener('popstate', handlePopState);
  window.addEventListener('hashchange', checkUrlForAdmin);
  initializeHomeBackGuard();
  await loadInitialData();
  handleUrlRouting(false);

  // ==========================================
  // DATA LOADING
  // ==========================================
  function applyToolOverrides() {
    const overrides = (window.ShatiriApi && typeof window.ShatiriApi.getLocalToolOverrides === 'function')
      ? window.ShatiriApi.getLocalToolOverrides()
      : {};
    if (!overrides || Object.keys(overrides).length === 0) return;

    // Sanitize any corrupt overrides in localStorage that mistakenly wiped images or category
    for (const k in overrides) {
      if (overrides[k] && Array.isArray(overrides[k].images) && overrides[k].images.length === 0) {
        delete overrides[k].images;
      }
      if (overrides[k] && (!overrides[k].category || !overrides[k].category.name)) {
        delete overrides[k].category;
      }
    }

    let anyChanged = false;
    state.tools = state.tools.map(tool => {
      const o = overrides[tool.id];
      if (o) {
        anyChanged = true;
        // CRITICAL: NEVER overwrite existing valid images, name, or category with empty/null/undefined!
        const validImages = (Array.isArray(o.images) && o.images.length > 0)
          ? o.images
          : (Array.isArray(tool.images) && tool.images.length > 0 ? tool.images : (tool.image ? [tool.image] : []));
        const validName = o.name || tool.name;
        const validCat = (o.category && (o.category.name || o.category.id)) ? o.category : tool.category;
        const validPrice = (o.price !== undefined && o.price !== null && !isNaN(o.price) && o.price > 0) ? o.price : tool.price;

        return {
          ...tool,
          ...o,
          images: validImages,
          name: validName,
          category: validCat,
          price: validPrice
        };
      }
      return tool;
    });

    for (const id in overrides) {
      if (!state.tools.some(t => t.id === id)) {
        const o = overrides[id];
        // Only insert if it has at least a valid name and price
        if (o && o.name && o.price) {
          state.tools.unshift(o);
          anyChanged = true;
        }
      }
    }

    if (anyChanged) {
      state.filteredTools = [...state.tools];
    }
  }

  async function loadInitialData() {
    renderToolsSkeleton();
    let dataLoaded = false;
    const deletedIds = (window.ShatiriApi && typeof window.ShatiriApi.getDeletedToolIds === 'function')
      ? window.ShatiriApi.getDeletedToolIds()
      : [];

    try {
      // 1. Try instantaneous load from fast static CDN catalog cache
      const catalog = await window.ShatiriApi.getCatalog();
      if (catalog && Array.isArray(catalog.tools) && catalog.tools.length > 0) {
        state.categories = catalog.categories || [];
        state.tools = catalog.tools.filter(t => !deletedIds.includes(t.id));
        state.filteredTools = [...state.tools];
        state.posts = catalog.posts || [];
        state.companies = catalog.companies || [];
        state.services = catalog.services || [];
        dataLoaded = true;
      }
    } catch (e) {
      console.warn('Catalog cache failed:', e);
    }

    // 2. ALWAYS apply local overrides (prices/edits from admin panel take instant effect)
    applyToolOverrides();

    // 3. Fallback to direct REST API calls if catalog cache unavailable
    if (!dataLoaded) {
      try {
        const [categories, tools, posts, companies, services] = await Promise.all([
          window.ShatiriApi.getCategories(),
          window.ShatiriApi.getTools(),
          window.ShatiriApi.getPosts(),
          window.ShatiriApi.getCompanies(),
          window.ShatiriApi.getServices()
        ]);
        state.categories = categories || [];
        state.tools = (tools || []).filter(t => !deletedIds.includes(t.id));
        state.filteredTools = [...state.tools];
        state.posts = posts || [];
        state.companies = companies || [];
        state.services = services || [];
        applyToolOverrides();
        dataLoaded = true;
      } catch (err) {
        console.error('Live data fetch failed:', err);
        showToast('تعذر تحميل بعض البيانات الحية من السيرفر', 'danger');
      }
    }

    // Sort categories & companies ascending by order (strictly matching Flutter app order)
    if (Array.isArray(state.categories)) {
      state.categories.sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
    }
    if (Array.isArray(state.companies)) {
      state.companies.sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
    }

    // Load Hero Slider Items
    try {
      state.sliderItems = await window.ShatiriApi.getSliderItems();
    } catch (e) {
      console.warn('Slider load failed, using defaults', e);
      state.sliderItems = [];
    }

    // 4. Render UI (always attempt, even on partial data)
    try {
      renderHomeImageSlider();
      renderHomeCategories();
      renderHomeCompanies();
      renderBestSellers();
      renderRecentTools();
      renderHomePosts();
      renderCatalogCategories();
      populateCompanyDropdown();
      applyFiltersAndSort();
      if (state.isAdminLoggedIn && state.currentView === 'admin') {
        refreshAdminData();
      }
    } catch (renderErr) {
      console.error('UI render error:', renderErr);
    }

    // 5. Stale-While-Revalidate: Background sync with Firestore
    // Silently pulls any updated prices/products added from the Flutter mobile app or cloud
    if (dataLoaded) {
      setTimeout(syncLiveBackgroundData, 50);
    } else {
      syncLiveBackgroundData();
    }

    // Periodic live sync every 25 seconds
    setInterval(syncLiveBackgroundData, 25000);

    // Immediate sync on window focus
    window.addEventListener('focus', () => {
      syncLiveBackgroundData();
    });
  }

  async function syncLiveBackgroundData() {
    try {
      const [liveCategories, liveTools, liveCompanies] = await Promise.all([
        window.ShatiriApi.getCategories(),
        window.ShatiriApi.getTools(),
        window.ShatiriApi.getCompanies()
      ]);

      let changed = false;
      let companiesChanged = false;

      if (Array.isArray(liveCompanies) && liveCompanies.length > 0) {
        const currentCompaniesById = new Map(state.companies.map(company => [company.id, company]));
        const companyDataChanged = liveCompanies.length !== state.companies.length || liveCompanies.some(company => {
          const current = currentCompaniesById.get(company.id);
          return !current || current.name !== company.name || current.image !== company.image ||
            Number(current.order || 0) !== Number(company.order || 0) || current.ownerId !== company.ownerId;
        });

        if (companyDataChanged) {
          state.companies = liveCompanies.sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
          companiesChanged = true;
          changed = true;
        }
      }

      if (companiesChanged) {
        renderHomeCompanies();
        if (state.currentView === 'companies') {
          const searchInput = document.getElementById('allCompaniesSearchInput');
          renderAllCompaniesPage(searchInput ? searchInput.value : '');
        } else if (state.currentView === 'company' && state.selectedCompanyId) {
          openCompanyPage(state.selectedCompanyId, false, false);
        }
      }
      if (Array.isArray(liveTools) && liveTools.length > 0) {
        let toolsChanged = false;
        const liveMap = new Map();
        liveTools.forEach(t => { if (t && t.id) liveMap.set(t.id, t); });

        state.tools = state.tools.map(tool => {
          const live = liveMap.get(tool.id);
          if (live) {
            // Check all critical fields for changes
            let toolDiff = false;
            const scalarFields = ['name', 'price', 'costPrice', 'quantity', 'description', 'companyName', 'bestSeller', 'order', 'location', 'ownerId'];
            for (const k of scalarFields) {
              if (tool[k] !== live[k]) {
                toolDiff = true;
                break;
              }
            }
            if (!toolDiff) {
              if (JSON.stringify(tool.images || []) !== JSON.stringify(live.images || [])) toolDiff = true;
              else if (JSON.stringify(tool.subTools || []) !== JSON.stringify(live.subTools || [])) toolDiff = true;
              else if (JSON.stringify(tool.category || {}) !== JSON.stringify(live.category || {})) toolDiff = true;
              else if (JSON.stringify(tool.extraCategories || []) !== JSON.stringify(live.extraCategories || [])) toolDiff = true;
            }

            if (toolDiff) {
              toolsChanged = true;
              return { ...tool, ...live };
            }
          }
          return tool;
        });

        liveTools.forEach(live => {
          if (!state.tools.some(t => t.id === live.id)) {
            state.tools.unshift(live);
            toolsChanged = true;
          }
        });

        // Purge deleted tools and items removed from authoritative liveMap in Firestore
        const deletedIds = (window.ShatiriApi && typeof window.ShatiriApi.getDeletedToolIds === 'function')
          ? window.ShatiriApi.getDeletedToolIds()
          : [];
        const beforePurgeCount = state.tools.length;
        state.tools = state.tools.filter(tool => {
          if (deletedIds.includes(tool.id)) return false;
          if (liveTools.length > 50 && !liveMap.has(tool.id)) return false;
          return true;
        });
        if (state.tools.length !== beforePurgeCount) {
          toolsChanged = true;
        }

        // Always re-apply local overrides on top so admin edits take instant effect
        applyToolOverrides();

        if (toolsChanged) {
          changed = true;
          state.filteredTools = [...state.tools];
        }
      }

      if (Array.isArray(liveCategories) && liveCategories.length > 0) {
        if (liveCategories.length !== state.categories.length) {
          state.categories = liveCategories.sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
          changed = true;
        }
      }

      if (changed) {
        renderHomeCategories();
        renderBestSellers();
        renderRecentTools();
        renderCatalogCategories();
        populateCompanyDropdown();
        applyFiltersAndSort();
        if (state.isAdminLoggedIn && state.currentView === 'admin') {
          refreshAdminData();
        }
      }
    } catch (e) {
      // Non-critical background sync, fail silently
    }
  }

  // ==========================================
  // NAVIGATION & VIEW SWITCHING (Tabs)
  // ==========================================
  function setupNavigation() {
    // Desktop Nav Items
    document.querySelectorAll('.desktop-nav .nav-item').forEach(item => {
      item.addEventListener('click', () => {
        const view = item.getAttribute('data-view');
        switchView(view);
      });
    });

    // Mobile Bottom Nav Tabs
    document.querySelectorAll('.mobile-bottom-nav .bottom-nav-tab').forEach(tab => {
      tab.addEventListener('click', () => {
        const view = tab.getAttribute('data-view');
        switchView(view);
      });
    });

    // Admin Header Link
    const adminLink = document.getElementById('adminHeaderLink') || document.getElementById('adminHeaderBtn');
    if (adminLink) {
      adminLink.addEventListener('click', (e) => {
        e.preventDefault();
        openAdminDashboard();
      });
    }

    // Setting Admin Tile & Footer Admin Link
    const settingAdminTile = document.getElementById('settingAdminTile');
    if (settingAdminTile) {
      settingAdminTile.addEventListener('click', () => {
        openAdminDashboard();
      });
    }
    const adminFooterLink = document.getElementById('adminFooterLink');
    if (adminFooterLink) {
      adminFooterLink.addEventListener('click', (e) => {
        e.preventDefault();
        openAdminDashboard();
      });
    }

    // Return to Store from Admin
    const backToStoreBtn = document.getElementById('adminBackToStoreBtn');
    if (backToStoreBtn) {
      backToStoreBtn.addEventListener('click', () => {
        switchView('home');
        if (window.location.pathname.startsWith('/admin')) {
          try { history.pushState(null, '', '/'); } catch (e) {}
        }
      });
    }

    // Logo Click -> Home
    const logoWrap = document.querySelector('.logo-wrapper');
    if (logoWrap) {
      logoWrap.addEventListener('click', () => {
        switchView('home');
      });
    }
  }

  function switchView(viewName, pushHistory = true) {
    if (!viewName) return;
    if (viewName !== 'home') lastHomeBackPressAt = 0;

    // Close open modals when switching views
    document.querySelectorAll('.modal-backdrop.open').forEach(m => m.classList.remove('open'));

    if (pushHistory && state.currentView !== viewName) {
      try {
        let cleanUrl = '/';
        if (viewName === 'home') cleanUrl = '/';
        else if (viewName === 'categories') cleanUrl = '/categories';
        else if (viewName === 'companies') cleanUrl = '#view=companies';
        else if (viewName === 'cart') cleanUrl = '#view=cart';
        else if (viewName === 'orders') cleanUrl = '#view=orders';
        else if (viewName === 'settings') cleanUrl = '#view=settings';
        else if (viewName === 'admin') cleanUrl = '#view=admin';
        else if (viewName === 'search') cleanUrl = state.searchQuery ? `/search?q=${encodeURIComponent(state.searchQuery)}` : '/search';
        else if (viewName === 'company') cleanUrl = state.selectedCompanyId ? `/company/${encodeURIComponent(state.selectedCompanyId)}` : '/';
        else cleanUrl = `#view=${viewName}`;

        history.pushState({ view: viewName }, '', cleanUrl);
      } catch (e) {}
    }

    state.currentView = viewName;
    if (viewName === 'home') initializeHomeBackGuard();

    // Toggle View Containers
    document.querySelectorAll('.app-view').forEach(view => {
      view.classList.remove('active');
    });
    const targetView = document.getElementById(`view-${viewName}`);
    if (targetView) targetView.classList.add('active');

    // Update Desktop Nav Active State
    document.querySelectorAll('.desktop-nav .nav-item').forEach(item => {
      item.classList.toggle('active', item.getAttribute('data-view') === viewName);
    });

    // Update Mobile Bottom Nav Active State
    document.querySelectorAll('.mobile-bottom-nav .bottom-nav-tab').forEach(tab => {
      tab.classList.toggle('active', tab.getAttribute('data-view') === viewName);
    });

    // Manage Admin View Isolation (Hides floating WhatsApp in admin)
    if (viewName === 'admin') {
      document.body.classList.add('is-admin-view');
    } else {
      document.body.classList.remove('is-admin-view');
    }

    // View-specific Triggers
    if (viewName === 'categories') {
      renderCatalogCategories();
      applyFiltersAndSort();
    } else if (viewName === 'companies') {
      renderAllCompaniesPage();
    } else if (viewName === 'cart') {
      renderCartPage();
    } else if (viewName === 'orders') {
      loadMyOrders();
    } else if (viewName === 'admin') {
      if (!state.isAdminLoggedIn) {
        showAdminLoginModal();
      } else {
        refreshAdminData();
      }
    }

    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  // ==========================================
  // HOME VIEW RENDERING
  // ==========================================
  // ==========================================
  // CATEGORIES HIERARCHY HELPERS (Matching Flutter Order strictly)
  // ==========================================
  function getMainCategories() {
    return state.categories
      .filter(c => !c.parentCategoryId || c.parentCategoryId.trim() === '')
      .sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
  }

  function getSubCategories(parentId) {
    if (!parentId) return [];
    return state.categories
      .filter(c => c.parentCategoryId === parentId)
      .sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
  }

  // ==========================================
  // HOME VIEW RENDERING
  // ==========================================
  function renderHomeCategories() {
    const container = document.getElementById('homeCategoriesSlider');
    const tabBar = document.getElementById('homeTabBarSection');
    const mainCats = getMainCategories();

    // 1. Tab Bar in Header Section (HomeTabBarSection in Flutter)
    if (tabBar) {
      let tabsHtml = `
        <div class="home-tab-primary" onclick="document.querySelector('[data-view=home]').click();">الرئيسية</div>
        <div class="home-tab-chip ${state.activeCategory === 'all' && !state.activeMainCategory ? 'active' : ''}" data-cat-name="all">جميع المنتجات</div>
      `;
      mainCats.forEach(cat => {
        tabsHtml += `
          <a href="/categories?mainCatId=${encodeURIComponent(cat.id)}" class="home-tab-chip ${state.activeMainCategory && state.activeMainCategory.id === cat.id ? 'active' : ''}" data-cat-id="${escapeHtml(cat.id)}" data-cat-name="${escapeHtml(cat.name)}" style="text-decoration:none;color:inherit;">
            ${escapeHtml(cat.name)}
          </a>
        `;
      });
      tabBar.innerHTML = tabsHtml;

      tabBar.querySelectorAll('.home-tab-chip[data-cat-name="all"]').forEach(chip => {
        chip.addEventListener('click', (event) => {
          event.preventDefault();
          const catId = chip.getAttribute('data-cat-id');
          if (!catId || chip.getAttribute('data-cat-name') === 'all') {
            resetCategoryHierarchy();
            switchView('categories');
          } else {
            const cat = state.categories.find(c => c.id === catId);
            if (cat) {
              switchView('categories');
              openMainCategory(cat);
            }
          }
        });
      });
    }

    // 2. Horizontal Category Cards (_buildCategoryCard in Flutter)
    if (!container) return;

    let html = '';
    mainCats.forEach(cat => {
      const img = cat.image || 'assets/images/tools.png';
      html += `
        <a href="/categories?mainCatId=${encodeURIComponent(cat.id)}" class="flutter-category-item-card" data-cat-id="${escapeHtml(cat.id)}" data-cat-name="${escapeHtml(cat.name)}" style="text-decoration:none;color:inherit;">
          <img src="${escapeHtml(img)}" class="cat-circle-img-box" alt="${escapeHtml(cat.name)}" onerror="this.src='assets/images/tools.png'" />
          <span class="cat-title-text">${escapeHtml(cat.name)}</span>
          <div class="cat-corner-bubble"></div>
        </a>
      `;
    });

    container.innerHTML = html;

  }

  // ==========================================
  // ARABIC NORMALIZATION & BRAND/COMPANY HELPERS
  // ==========================================
  function normalizeArabicText(str) {
    if (!str) return '';
    return str.toString()
      .toLowerCase()
      .replace(/[\u064B-\u065F\u0670]/g, '') // remove tashkeel/diacritics
      .replace(/[أإآٱ]/g, 'ا')
      .replace(/ة/g, 'ه')
      .replace(/ى/g, 'ي')
      .replace(/[ؤئ]/g, 'ء')
      .replace(/[-_]/g, ' ')
      .replace(/\s+/g, ' ')
      .trim();
  }

  function isToolMatchingCompany(tool, comp) {
    if (!tool || !comp) return false;
    if (tool.companyId && comp.id && tool.companyId === comp.id) return true;
    const toolCompNorm = normalizeArabicText(tool.companyName || '');
    const compNameNorm = normalizeArabicText(comp.name || '');
    if (!toolCompNorm || !compNameNorm) return false;
    return toolCompNorm === compNameNorm || toolCompNorm.includes(compNameNorm) || compNameNorm.includes(toolCompNorm);
  }

  function renderHomeCompanies() {
    const container = document.getElementById('homeCompaniesScroll');
    if (!container) return;

    if (!Array.isArray(state.companies) || state.companies.length === 0) {
      container.innerHTML = '<p style="color: var(--text-muted); font-size: 13px; text-align: center; grid-column: 1 / -1; padding: 20px;">لا توجد شركات مسجلة حالياً</p>';
      return;
    }

    let html = '';
    state.companies.forEach(comp => {
      const img = comp.image || 'assets/images/logo.png';
      const count = state.tools.filter(t => isToolMatchingCompany(t, comp)).length;
      const cardTag = count > 0 ? 'a' : 'div';
      const cardHref = count > 0 ? ` href="/company/${encodeURIComponent(comp.id)}/"` : '';
      html += `
        <${cardTag}${cardHref} class="company-brand-card" data-comp-id="${escapeHtml(comp.id)}" data-comp-name="${escapeHtml(comp.name)}" style="text-decoration:none;color:inherit;">
          <div class="company-brand-card-img-wrap">
            <img src="${escapeHtml(img)}" class="company-brand-card-img" alt="${escapeHtml(comp.name)}" loading="lazy" onerror="this.src='assets/images/logo.png'" />
          </div>
          <span class="company-brand-card-name" title="${escapeHtml(comp.name)}">${escapeHtml(comp.name)}</span>
          <span class="company-brand-card-count">${count > 0 ? (count + ' منتج') : 'قريبًا'}</span>
        </${cardTag}>
      `;
    });

    container.innerHTML = html;

  }

  function renderAllCompaniesPage(searchQuery = '') {
    const grid = document.getElementById('allCompaniesGrid');
    const countBadge = document.getElementById('allCompaniesCountBadge');
    if (!grid) return;

    const allCompanies = Array.isArray(state.companies) ? state.companies : [];
    const qNorm = normalizeArabicText(searchQuery || '');
    const filtered = qNorm
      ? allCompanies.filter(c => normalizeArabicText(c.name || '').includes(qNorm))
      : allCompanies;

    if (countBadge) {
      countBadge.innerHTML = `<i class="fa-solid fa-building"></i> ${filtered.length} شركة`;
    }

    if (filtered.length === 0) {
      grid.innerHTML = '<p style="color: var(--text-muted); font-size: 14px; text-align: center; grid-column: 1 / -1; padding: 40px 20px;">لا توجد شركات مطابقة للبحث</p>';
      return;
    }

    let html = '';
    filtered.forEach(comp => {
      const img = comp.image || '/assets/images/logo.png';
      const productCount = state.tools.filter(t => isToolMatchingCompany(t, comp)).length;
      const cardTag = productCount > 0 ? 'a' : 'div';
      const cardHref = productCount > 0 ? ` href="/company/${encodeURIComponent(comp.id)}/"` : '';
      html += `
        <${cardTag}${cardHref} class="all-company-card" data-comp-id="${escapeHtml(comp.id)}" data-comp-name="${escapeHtml(comp.name)}" aria-label="عرض منتجات ${escapeHtml(comp.name)}" style="text-decoration:none;">
          <span class="all-company-card-image-wrap">
            <img src="${escapeHtml(img)}" class="all-company-card-image" alt="${escapeHtml(comp.name)}" loading="lazy" onerror="this.onerror=null;this.src='/assets/images/logo.png'" />
          </span>
          <span class="all-company-card-name">${escapeHtml(comp.name)}</span>
        </${cardTag}>
      `;
    });

    grid.innerHTML = html;

  }

  const homeCompaniesMoreBtn = document.getElementById('homeCompaniesMoreBtn');
  if (homeCompaniesMoreBtn) homeCompaniesMoreBtn.setAttribute('href', '/company/');

  const companiesBackHomeLink = document.getElementById('companiesBackHomeLink');
  if (companiesBackHomeLink) {
    companiesBackHomeLink.addEventListener('click', (e) => {
      e.preventDefault();
      switchView('home', true);
    });
  }

  const allCompaniesSearchInput = document.getElementById('allCompaniesSearchInput');
  if (allCompaniesSearchInput) {
    allCompaniesSearchInput.addEventListener('input', (e) => {
      renderAllCompaniesPage(e.target.value);
    });
  }

  // Dedicated Company Page Controller (/company/{companyId})
  function openCompanyPage(companyIdentifier, pushHistory = true, scrollToTop = true) {
    if (!companyIdentifier) return;

    // Find matching company in state
    let comp = state.companies.find(c => c.id === companyIdentifier);
    if (!comp) {
      const idNorm = normalizeArabicText(decodeURIComponent(companyIdentifier.toString()).replace(/-/g, ' '));
      comp = state.companies.find(c => {
        return normalizeArabicText(c.name) === idNorm || normalizeArabicText(c.id) === idNorm;
      });
    }

    const compName = comp ? comp.name : decodeURIComponent(companyIdentifier.toString()).replace(/-/g, ' ');
    const compImg = comp && comp.image ? comp.image : '/assets/images/logo.png';
    const compId = comp ? comp.id : companyIdentifier;

    state.selectedCompanyId = compId;
    state.selectedCompany = compName;

    // Filter tools strictly for this company
    const matchingTools = state.tools.filter(t => {
      if (comp) return isToolMatchingCompany(t, comp);
      const tNorm = normalizeArabicText(t.companyName || '');
      const qNorm = normalizeArabicText(compName);
      if (!tNorm || !qNorm) return false;
      return tNorm === qNorm || tNorm.includes(qNorm) || qNorm.includes(tNorm);
    });

    // Update Header & Breadcrumb
    const breadcrumbName = document.getElementById('companyBreadcrumbName');
    if (breadcrumbName) breadcrumbName.textContent = compName;
    const titleEl = document.getElementById('companyPageTitle');
    if (titleEl) titleEl.textContent = compName;
    const logoEl = document.getElementById('companyPageLogo');
    if (logoEl) logoEl.src = compImg;
    const countEl = document.getElementById('companyPageProductCount');
    if (countEl) countEl.innerHTML = `<i class="fa-solid fa-boxes-stacked"></i> ${matchingTools.length} منتج متاح`;

    // Render Grid or Empty State
    const grid = document.getElementById('companyProductsGrid');
    const emptyState = document.getElementById('companyEmptyState');

    if (matchingTools.length === 0) {
      if (grid) grid.innerHTML = '';
      if (emptyState) emptyState.style.display = 'block';
    } else {
      if (emptyState) emptyState.style.display = 'none';
      if (grid) {
        grid.innerHTML = '';
        const fragment = document.createDocumentFragment();
        matchingTools.forEach((tool, idx) => {
          fragment.appendChild(createProductCardElement(tool, idx));
        });
        grid.appendChild(fragment);
        attachProductCardEvents(grid);
      }
    }

    if (pushHistory) {
      try {
        const cleanSlug = comp ? encodeURIComponent(comp.id) : encodeURIComponent(companyIdentifier);
        history.pushState({ view: 'company', companyId: compId }, '', `/company/${cleanSlug}/`);
      } catch (e) {}
    }

    switchView('company', false);
    if (scrollToTop) window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  // Dedicated Search Page Controller (/search?q=...)
  function openSearchPage(query, pushHistory = true) {
    const rawQuery = (query || '').toString().trim();
    const queryNorm = normalizeArabicText(rawQuery);
    state.searchQuery = rawQuery;

    // Synchronize search inputs
    const headerSearch = document.getElementById('headerSearchInput');
    if (headerSearch && headerSearch.value !== rawQuery) headerSearch.value = rawQuery;
    const dedicatedInput = document.getElementById('dedicatedSearchInput');
    if (dedicatedInput && dedicatedInput.value !== rawQuery) dedicatedInput.value = rawQuery;
    const clearBtn = document.getElementById('dedicatedSearchClearBtn');
    if (clearBtn) clearBtn.style.display = rawQuery.length > 0 ? 'block' : 'none';

    // Update Titles & Status
    const titleEl = document.getElementById('searchResultsTitle');
    const subEl = document.getElementById('searchResultsQueryText');
    const countEl = document.getElementById('searchResultsCount');
    const grid = document.getElementById('searchResultsGrid');
    const emptyState = document.getElementById('searchEmptyState');
    const loadingState = document.getElementById('searchLoadingState');

    if (titleEl) {
      titleEl.textContent = rawQuery ? `نتائج البحث عن: «${rawQuery}»` : 'جميع المنتجات والمواد';
    }
    if (subEl) {
      subEl.textContent = rawQuery ? `عرض المواد والأدوات المطابقة لكلمة «${rawQuery}»` : 'تصفح كافة مواد البناء والعوازل المتاحة';
    }

    if (loadingState) loadingState.style.display = 'none';

    if (!queryNorm) {
      // Empty query -> show all products
      const list = state.tools.slice(0, 60);
      if (countEl) countEl.textContent = `${list.length} منتج`;
      if (emptyState) emptyState.style.display = 'none';
      if (grid) {
        grid.innerHTML = '';
        const fragment = document.createDocumentFragment();
        list.forEach((tool, idx) => fragment.appendChild(createProductCardElement(tool, idx)));
        grid.appendChild(fragment);
        attachProductCardEvents(grid);
      }
    } else {
      const searchTerms = queryNorm.split(/\s+/).filter(Boolean);
      const results = state.tools.filter(tool => {
        const nameNorm = normalizeArabicText(tool.name || '');
        const descNorm = normalizeArabicText(tool.description || '');
        const compNorm = normalizeArabicText(tool.companyName || '');
        const catNorm = normalizeArabicText((tool.category && tool.category.mainCategoryName) || '');
        const subCatNorm = normalizeArabicText((tool.category && tool.category.subCategoryName) || '');
        const combined = `${nameNorm} ${descNorm} ${compNorm} ${catNorm} ${subCatNorm}`;

        return searchTerms.every(term => combined.includes(term));
      });

      if (countEl) countEl.textContent = `${results.length} منتج`;

      if (results.length === 0) {
        if (grid) grid.innerHTML = '';
        if (emptyState) {
          emptyState.style.display = 'block';
          const emptyText = document.getElementById('searchEmptyQueryText');
          if (emptyText) {
            emptyText.textContent = `لم نجد أي منتج يطابق «${rawQuery}». يرجى التأكد من صحة الكلمات أو تجربة البحث باسم عام مثل: عازل، سيليكون، شريط، إيبوكسي.`;
          }
        }
      } else {
        if (emptyState) emptyState.style.display = 'none';
        if (grid) {
          grid.innerHTML = '';
          const fragment = document.createDocumentFragment();
          results.forEach((tool, idx) => fragment.appendChild(createProductCardElement(tool, idx)));
          grid.appendChild(fragment);
          attachProductCardEvents(grid);
        }
      }
    }

    if (pushHistory) {
      try {
        const url = rawQuery ? `/search?q=${encodeURIComponent(rawQuery)}` : '/search';
        history.pushState({ view: 'search', q: rawQuery }, '', url);
      } catch (e) {}
    }

    switchView('search', false);

    // Check if scroll was saved for this exact search URL
    const savedScroll = sessionStorage.getItem('shatiri_scroll_' + window.location.pathname + window.location.search);
    if (savedScroll) {
      setTimeout(() => {
        window.scrollTo({ top: parseInt(savedScroll, 10), behavior: 'auto' });
      }, 60);
    } else {
      window.scrollTo({ top: 0, behavior: 'smooth' });
    }
  }

  // ==========================================
  // HERO IMAGE SLIDER (DYNAMIC CAROUSEL MATCHING FLUTTER)
  // Supports admin CRUD, custom intervals, touch swipe & store location slide
  // ==========================================
  function getSliderInterval() {
    const saved = localStorage.getItem('shatiri_slider_interval');
    const parsed = parseInt(saved, 10);
    return (parsed && parsed >= 1000) ? parsed : 2500;
  }

  function renderHomeImageSlider() {
    const slider = document.getElementById('homeImageSliderCard');
    const slidesContainer = document.getElementById('homeSliderSlides');
    const dotsContainer = document.getElementById('homeSliderDots');
    if (!slider || !slidesContainer) return;

    if (_sliderTimer) {
      clearInterval(_sliderTimer);
      _sliderTimer = null;
    }

    // Filter active and sort by order
    const activeSlides = (Array.isArray(state.sliderItems) ? state.sliderItems : [])
      .filter(s => s.isActive !== false)
      .sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));

    // Fallback if no slides exist
    const displaySlides = activeSlides.length > 0 ? activeSlides : [
      {
        id: 'default_1',
        title: 'شركة علي الشاطري التجارية',
        description: 'توريد مواد البناء والتشييد، مواد العوازل والإيبوكسي بأعلى معايير الجودة',
        imageUrl: '/assets/images/home_slide1.jpeg',
        linkUrl: 'https://wa.me/966573166318?text=' + encodeURIComponent('مرحباً شركة الشاطري، أود الاستفسار عن المواد'),
        buttonText: 'اعرف المزيد',
        isStoreLocation: false
      },
      {
        id: 'default_location',
        title: '📍 موقع المحل الرسمي بجدة على خرائط Google',
        description: 'جدة، مخطط الرياض - تفضل بزيارتنا للاطلاع على كامل تشكيلة المنتجات والعينات',
        imageUrl: '/assets/images/home_slide2.jpeg',
        linkUrl: 'https://maps.app.goo.gl/mnc8YLazq9x212Zs5?g_st=aw',
        buttonText: 'عرض موقع المحل 📍',
        isStoreLocation: true
      },
      {
        id: 'default_3',
        title: 'عروض وخصومات المشاريع',
        description: 'أسعار جملة وتوريد فوري للمقاولين وكافة مدن المملكة',
        imageUrl: '/assets/images/home_slide3.jpeg',
        linkUrl: 'https://wa.me/966573166318?text=' + encodeURIComponent('مرحباً شركة الشاطري، أود معرفة أحدث العروض'),
        buttonText: 'تواصل الآن',
        isStoreLocation: false
      }
    ];

    slidesContainer.innerHTML = displaySlides.map((slide, idx) => `
      <div class="flutter-slide ${idx === 0 ? 'active' : ''}" data-slide-id="${escapeHtml(slide.id || '')}">
        <img src="${escapeHtml(slide.imageUrl)}" alt="${escapeHtml(slide.title || 'شركة علي الشاطري التجارية')}" loading="${idx === 0 ? 'eager' : 'lazy'}" />
        ${(slide.title || slide.description || slide.linkUrl) ? `
          <div class="flutter-slider-overlay">
            ${slide.title ? `<div style="font-size: 15px; font-weight: 700; color: #fff; margin-bottom: 4px; text-shadow: 0 1px 3px rgba(0,0,0,0.8);">${escapeHtml(slide.title)}</div>` : ''}
            ${slide.description ? `<div style="font-size: 12px; color: #f1f5f9; margin-bottom: 8px; text-shadow: 0 1px 2px rgba(0,0,0,0.8); max-width: 85%;">${escapeHtml(slide.description)}</div>` : ''}
            ${slide.linkUrl ? `
              <a href="${escapeHtml(slide.linkUrl)}" target="_blank" rel="noopener noreferrer" class="flutter-slider-btn" style="${slide.isStoreLocation ? 'background: #dc2626; color: #fff; border-color: #ef4444;' : ''}">
                ${escapeHtml(slide.buttonText || (slide.isStoreLocation ? 'عرض موقع المحل على الخريطة 📍' : 'اعرف المزيد'))}
              </a>
            ` : ''}
          </div>
        ` : ''}
      </div>
    `).join('');

    if (dotsContainer) {
      dotsContainer.innerHTML = displaySlides.map((_, idx) => `
        <span class="slider-dot ${idx === 0 ? 'active' : ''}" data-index="${idx}"></span>
      `).join('');
    }

    const slides = slidesContainer.querySelectorAll('.flutter-slide');
    const dots = dotsContainer ? dotsContainer.querySelectorAll('.slider-dot') : [];
    if (slides.length <= 1) return;

    let currentIndex = 0;
    const intervalMs = getSliderInterval();

    function goToSlide(index) {
      currentIndex = (index + slides.length) % slides.length;
      slides.forEach((s, i) => s.classList.toggle('active', i === currentIndex));
      dots.forEach((d, i) => d.classList.toggle('active', i === currentIndex));
    }

    function nextSlide() {
      goToSlide(currentIndex + 1);
    }

    function startTimer() {
      stopTimer();
      _sliderTimer = setInterval(nextSlide, intervalMs);
    }

    function stopTimer() {
      if (_sliderTimer) {
        clearInterval(_sliderTimer);
        _sliderTimer = null;
      }
    }

    dots.forEach((dot, idx) => {
      dot.addEventListener('click', (e) => {
        e.preventDefault();
        goToSlide(idx);
        startTimer();
      });
    });

    let touchStartX = 0;
    slider.addEventListener('touchstart', (e) => {
      stopTimer();
      if (e.changedTouches && e.changedTouches[0]) {
        touchStartX = e.changedTouches[0].screenX;
      }
    }, { passive: true });

    slider.addEventListener('touchend', (e) => {
      if (e.changedTouches && e.changedTouches[0]) {
        const touchEndX = e.changedTouches[0].screenX;
        const diff = touchEndX - touchStartX;
        if (Math.abs(diff) > 35) {
          if (diff < 0) {
            goToSlide(currentIndex + 1);
          } else {
            goToSlide(currentIndex - 1);
          }
        }
      }
      startTimer();
    }, { passive: true });

    slider.addEventListener('mouseenter', stopTimer);
    slider.addEventListener('mouseleave', startTimer);

    startTimer();
  }

  function renderBestSellers() {
    const container = document.getElementById('homeBestSellersGrid');
    if (!container) return;

    const bestSellers = state.tools.filter(t => t.bestSeller && t.bestSeller > 0);
    const displayList = bestSellers.length > 0 ? bestSellers.slice(0, 8) : state.tools.slice(0, 8);

    container.innerHTML = '';
    const fragment = document.createDocumentFragment();
    displayList.forEach((tool, idx) => {
      fragment.appendChild(createProductCardElement(tool, idx));
    });
    container.appendChild(fragment);
    attachProductCardEvents(container);
  }

  function renderRecentTools() {
    const container = document.getElementById('homeRecentToolsGrid');
    if (!container) return;

    const sortedByDate = [...state.tools].sort((a, b) => new Date(b.timestamp || 0) - new Date(a.timestamp || 0));
    const displayList = sortedByDate.slice(0, 8);

    container.innerHTML = '';
    const fragment = document.createDocumentFragment();
    displayList.forEach((tool, idx) => {
      fragment.appendChild(createProductCardElement(tool, idx));
    });
    container.appendChild(fragment);
    attachProductCardEvents(container);
  }

  function renderHomePosts() {
    const container = document.getElementById('homePostsGrid');
    if (!container) return;

    if (state.posts.length === 0) {
      container.innerHTML = '<p style="grid-column: 1 / -1; color: var(--text-muted); text-align: center; padding: 20px;">لا توجد عروض حالياً</p>';
      return;
    }

    let html = '';
    state.posts.slice(0, 4).forEach(post => {
      const date = post.timestamp ? new Date(post.timestamp).toLocaleDateString('ar-SA') : '';
      const img = post.imageUrl || 'assets/images/home_slide1.jpeg';
      const catName = post.category ? post.category.name : 'عرض خاص';

      html += `
        <div class="post-card">
          <div class="post-img-wrap">
            <img src="${escapeHtml(img)}" alt="عرض" onerror="this.src='assets/images/home_slide1.jpeg'" />
          </div>
          <div class="post-body">
            <div class="post-meta">
              <span>🏷️ ${escapeHtml(catName)}</span>
              <span>📅 ${date}</span>
            </div>
            <p class="post-text">${escapeHtml(post.description || '')}</p>
          </div>
        </div>
      `;
    });

    container.innerHTML = html;
  }

  // ==========================================
  // HIERARCHICAL CATALOG VIEW (Main Categories & Subcategories)
  // ==========================================
  function categoryShareUrl(mainCat, subCat = null) {
    const category = subCat || mainCat;
    if (!category || !category.id) return 'https://alshatri.online/category/';
    return `https://alshatri.online/category/${encodeURIComponent(category.id)}/`;
  }

  function showCategoryShareFeedback(card, message) {
    const feedback = card && card.querySelector('.category-card-share-feedback');
    if (!feedback) return;
    feedback.textContent = message;
    clearTimeout(feedback._shareTimer);
    feedback._shareTimer = setTimeout(() => { feedback.textContent = ''; }, 2600);
  }

  async function shareCategoryCardLink(url, title, card) {
    if (navigator.share) {
      try {
        await navigator.share({ title, text: `رابط ${title}`, url });
        return;
      } catch (error) {
        if (error && error.name === 'AbortError') return;
      }
    }

    try {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        await navigator.clipboard.writeText(url);
      } else {
        const field = document.createElement('textarea');
        field.value = url;
        field.style.position = 'fixed';
        field.style.opacity = '0';
        document.body.appendChild(field);
        field.select();
        const copied = document.execCommand('copy');
        field.remove();
        if (!copied) throw new Error('Clipboard unavailable');
      }
      showCategoryShareFeedback(card, 'تم نسخ رابط القسم');
    } catch (_) {
      window.prompt('انسخ رابط القسم:', url);
      showCategoryShareFeedback(card, 'انسخ الرابط من النافذة');
    }
  }

  function bindCategoryCardSharing(card, url, title) {
    const shareButton = card.querySelector('[data-category-card-share]');
    if (shareButton) {
      shareButton.addEventListener('click', event => {
        event.preventDefault();
        event.stopPropagation();
        shareCategoryCardLink(url, title, card);
      });
    }

    let pressTimer = null;
    card.addEventListener('pointerdown', event => {
      if (event.pointerType === 'mouse' || event.target.closest('[data-category-card-share]')) return;
      card._categoryLongPressHandled = false;
      clearTimeout(pressTimer);
      pressTimer = setTimeout(() => {
        card._categoryLongPressHandled = true;
        shareCategoryCardLink(url, title, card);
      }, 550);
    }, { passive: false });
    ['pointerup', 'pointercancel', 'pointerleave'].forEach(type => {
      card.addEventListener(type, () => clearTimeout(pressTimer), { passive: true });
    });
    card.addEventListener('contextmenu', event => event.preventDefault());
  }

  function renderMainCategoriesGrid() {
    const grid = document.getElementById('mainCategoriesGrid');
    if (!grid) return;

    const mainCats = getMainCategories();
    let html = '';

    mainCats.forEach(cat => {
      const img = cat.image || 'assets/images/tools.png';
      const subs = getSubCategories(cat.id);
      const subCount = subs.length;
      const badgeText = subCount > 0 ? `${subCount} أقسام فرعية` : 'تصفح المواد';
      const shareUrl = categoryShareUrl(cat);

      html += `
        <div class="main-cat-card" data-cat-id="${escapeHtml(cat.id)}">
          <img src="${escapeHtml(img)}" class="main-cat-img" alt="${escapeHtml(cat.name)}" onerror="this.src='assets/images/tools.png'" />
          <div class="main-cat-info">
            <div class="main-cat-title">${escapeHtml(cat.name)}</div>
            <span class="main-cat-badge">
              <i class="fa-solid fa-folder-tree" style="font-size: 10px;"></i>
              ${badgeText}
            </span>
          </div>
          <i class="fa-solid fa-chevron-left main-cat-arrow"></i>
          <span class="category-card-share-feedback" role="status" aria-live="polite"></span>
        </div>
      `;
    });

    grid.innerHTML = html;

    grid.querySelectorAll('.main-cat-card').forEach(card => {
      const catId = card.getAttribute('data-cat-id');
      const cat = state.categories.find(c => c.id === catId);
      if (cat) bindCategoryCardSharing(card, categoryShareUrl(cat), cat.name);
      card.addEventListener('click', event => {
        if (event.target.closest('[data-category-card-share]')) return;
        if (card._categoryLongPressHandled) {
          card._categoryLongPressHandled = false;
          event.preventDefault();
          return;
        }
        if (cat) openMainCategory(cat);
      });
    });
  }

  function openMainCategory(mainCat, pushHist = true) {
    state.activeMainCategory = mainCat;
    state.activeSubCategory = null;

    // Push a history entry so the phone back button returns to the categories root
    if (pushHist) {
      try {
        history.pushState({ view: 'categories', mainCatId: mainCat.id }, '', `/categories?mainCatId=${encodeURIComponent(mainCat.id)}`);
      } catch (e) {}
    }

    // 1. Update Breadcrumb
    const sep = document.getElementById('breadcrumbSeparator');
    const mainLabel = document.getElementById('breadcrumbMainCat');
    const subSep = document.getElementById('breadcrumbSubSeparator');
    const subLabel = document.getElementById('breadcrumbSubCat');
    const backBtn = document.getElementById('categoryBackToMainBtn');

    if (sep) sep.style.display = 'inline';
    if (mainLabel) {
      mainLabel.style.display = 'inline';
      mainLabel.textContent = mainCat.name;
    }
    if (subSep) subSep.style.display = 'none';
    if (subLabel) subLabel.style.display = 'none';
    if (backBtn) backBtn.style.display = 'inline-flex';

    // 2. Hide Main Categories Grid, Show Subcategories Grid
    const mainSec = document.getElementById('mainCategoriesSection');
    const subSec = document.getElementById('subCategoriesSection');
    if (mainSec) mainSec.style.display = 'none';
    if (subSec) subSec.style.display = 'block';

    const titleEl = document.getElementById('currentMainCatTitle');
    if (titleEl) titleEl.textContent = `الأقسام الفرعية لـ "${mainCat.name}"`;

    const subGrid = document.getElementById('subCategoriesGrid');
    const selectedSubSummary = document.getElementById('selectedSubCategorySummary');
    if (subGrid) subGrid.style.display = 'grid';
    if (selectedSubSummary) {
      selectedSubSummary.style.display = 'none';
      selectedSubSummary.innerHTML = '';
    }

    // 3. Render Subcategories
    renderSubCategoriesGrid(mainCat);

    // 4. Update Pills to show subcategories of this main category
    const subCats = getSubCategories(mainCat.id);
    renderCatalogCategoriesPills(subCats, `كل مواد ${mainCat.name}`, '__main_all__');

    // 5. Filter products for all items in this main category and its subcategories
    state.activeCategory = '__main_all__';
    const headerTitle = document.getElementById('catalogHeaderTitle');
    if (headerTitle) headerTitle.textContent = `مواد ومستلزمات: ${mainCat.name}`;

    applyFiltersAndSort();

    // Smooth scroll to subcategories section
    if (subSec) subSec.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  }

  function renderSubCategoriesGrid(mainCat) {
    const grid = document.getElementById('subCategoriesGrid');
    if (!grid) return;

    const subCats = getSubCategories(mainCat.id);

    if (subCats.length === 0) {
      grid.innerHTML = `
        <div style="grid-column: 1 / -1; text-align: center; padding: 24px; background: #fff; border-radius: var(--radius-md); border: 1px dashed var(--border-color);">
          <p style="color: var(--text-muted); font-size: 14px; margin-bottom: 10px;">لا توجد أقسام فرعية مسجلة مباشرة لهذا القسم</p>
          <span style="font-size: 12px; color: var(--primary);">تصفح كافة المواد المندرجة تحته في الأسفل 👇</span>
        </div>
      `;
      return;
    }

    let html = '';
    subCats.forEach(sub => {
      const img = sub.image || mainCat.image || 'assets/images/tools.png';
      const isActive = state.activeSubCategory && state.activeSubCategory.id === sub.id;
      const shareUrl = categoryShareUrl(mainCat, sub);

      html += `
        <div class="sub-cat-card ${isActive ? 'active' : ''}" data-sub-id="${escapeHtml(sub.id)}">
          <img src="${escapeHtml(img)}" class="sub-cat-img" alt="${escapeHtml(sub.name)}" onerror="this.src='assets/images/tools.png'" />
          <div class="sub-cat-title">${escapeHtml(sub.name)}</div>
          <span class="category-card-share-feedback" role="status" aria-live="polite"></span>
        </div>
      `;
    });

    grid.innerHTML = html;

    grid.querySelectorAll('.sub-cat-card').forEach(card => {
      const subId = card.getAttribute('data-sub-id');
      const sub = state.categories.find(c => c.id === subId);
      if (sub) bindCategoryCardSharing(card, categoryShareUrl(mainCat, sub), sub.name);
      card.addEventListener('click', event => {
        if (event.target.closest('[data-category-card-share]')) return;
        if (card._categoryLongPressHandled) {
          card._categoryLongPressHandled = false;
          event.preventDefault();
          return;
        }
        if (sub) openSubCategory(sub);
      });
    });
  }

  function openSubCategory(subCat, pushHist = true) {
    state.activeSubCategory = subCat;

    // Push a history entry so back returns to the main category view
    if (pushHist && state.activeMainCategory) {
      try {
        history.pushState(
          { view: 'categories', mainCatId: state.activeMainCategory.id, subCatId: subCat.id },
          '', `/categories?mainCatId=${encodeURIComponent(state.activeMainCategory.id)}&subCatId=${encodeURIComponent(subCat.id)}`
        );
      } catch (e) {}
    }

    // Highlight in grid
    document.querySelectorAll('.sub-cat-card').forEach(c => {
      c.classList.toggle('active', c.getAttribute('data-sub-id') === subCat.id);
    });

    // Update Breadcrumb
    const subSep = document.getElementById('breadcrumbSubSeparator');
    const subLabel = document.getElementById('breadcrumbSubCat');
    if (subSep) subSep.style.display = 'inline';
    if (subLabel) {
      subLabel.style.display = 'inline';
      subLabel.textContent = subCat.name;
    }

    // Shared subcategory URLs land on one compact category card followed by its products.
    // Normal in-app taps keep the full sibling grid visible.
    const subGrid = document.getElementById('subCategoriesGrid');
    const selectedSubSummary = document.getElementById('selectedSubCategorySummary');
    if (!pushHist && state.activeMainCategory && selectedSubSummary && subGrid) {
      const image = subCat.image || state.activeMainCategory.image || 'assets/images/tools.png';
      selectedSubSummary.innerHTML = `
        <img src="${escapeHtml(image)}" alt="${escapeHtml(subCat.name)}" onerror="this.src='assets/images/tools.png'" />
        <div class="selected-subcategory-copy">
          <span>القسم المختار</span>
          <strong>${escapeHtml(subCat.name)}</strong>
        </div>
        <span class="category-card-share-feedback" role="status" aria-live="polite"></span>
      `;
      selectedSubSummary.style.display = 'flex';
      subGrid.style.display = 'none';
      bindCategoryCardSharing(selectedSubSummary, categoryShareUrl(state.activeMainCategory, subCat), subCat.name);
    } else if (selectedSubSummary) {
      selectedSubSummary.style.display = 'none';
      selectedSubSummary.innerHTML = '';
      if (subGrid) subGrid.style.display = 'grid';
    }

    // Filter by this subcategory
    state.activeCategory = subCat.name;
    const headerTitle = document.getElementById('catalogHeaderTitle');
    if (headerTitle) headerTitle.textContent = `مواد: ${subCat.name}`;

    // Highlight in pills
    const pills = document.querySelectorAll('#catalogCategoriesPills .category-pill');
    pills.forEach(p => {
      p.classList.toggle('active', p.getAttribute('data-cat-name') === subCat.name);
    });

    applyFiltersAndSort();

    // On a shared subcategory link, keep its compact card in view before the products.
    const landingCard = selectedSubSummary && selectedSubSummary.style.display !== 'none'
      ? selectedSubSummary
      : document.getElementById('catalogProductsGrid');
    if (landingCard) landingCard.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }

  function resetCategoryHierarchy() {
    state.activeMainCategory = null;
    state.activeSubCategory = null;
    if ((window.location.pathname.replace(/\/$/, '') || '/') === '/categories') {
      try { history.replaceState({ view: 'categories' }, '', '/categories'); } catch (e) {}
    }

    // Reset Breadcrumbs
    const sep = document.getElementById('breadcrumbSeparator');
    const mainLabel = document.getElementById('breadcrumbMainCat');
    const subSep = document.getElementById('breadcrumbSubSeparator');
    const subLabel = document.getElementById('breadcrumbSubCat');
    const backBtn = document.getElementById('categoryBackToMainBtn');

    if (sep) sep.style.display = 'none';
    if (mainLabel) mainLabel.style.display = 'none';
    if (subSep) subSep.style.display = 'none';
    if (subLabel) subLabel.style.display = 'none';
    if (backBtn) backBtn.style.display = 'none';

    // Show Main, Hide Sub
    const mainSec = document.getElementById('mainCategoriesSection');
    const subSec = document.getElementById('subCategoriesSection');
    if (mainSec) mainSec.style.display = 'block';
    if (subSec) subSec.style.display = 'none';
    const subGrid = document.getElementById('subCategoriesGrid');
    const selectedSubSummary = document.getElementById('selectedSubCategorySummary');
    if (subGrid) subGrid.style.display = 'grid';
    if (selectedSubSummary) {
      selectedSubSummary.style.display = 'none';
      selectedSubSummary.innerHTML = '';
    }

    // Reset Title and Pills
    const headerTitle = document.getElementById('catalogHeaderTitle');
    if (headerTitle) headerTitle.textContent = 'كافة مواد وأدوات البناء المتاحة';

    state.activeCategory = 'all';
    renderCatalogCategories();
    applyFiltersAndSort();
  }

  function renderCatalogCategoriesPills(categoryList, allLabel = '🏪 جميع المواد', allValue = 'all') {
    const container = document.getElementById('catalogCategoriesPills');
    if (!container) return;

    let html = `
      <div class="category-pill ${state.activeCategory === allValue ? 'active' : ''}" data-cat-name="${escapeHtml(allValue)}">
        <span>${escapeHtml(allLabel)}</span>
      </div>
    `;

    categoryList.forEach(cat => {
      const img = cat.image || 'assets/images/tools.png';
      html += `
        <div class="category-pill ${state.activeCategory === cat.name ? 'active' : ''}" data-cat-name="${escapeHtml(cat.name)}">
          <img src="${escapeHtml(img)}" alt="${escapeHtml(cat.name)}" onerror="this.src='assets/images/tools.png'" />
          <span>${escapeHtml(cat.name)}</span>
        </div>
      `;
    });

    container.innerHTML = html;

    container.querySelectorAll('.category-pill').forEach(pill => {
      pill.addEventListener('click', () => {
        container.querySelectorAll('.category-pill').forEach(p => p.classList.remove('active'));
        pill.classList.add('active');
        const catName = pill.getAttribute('data-cat-name');
        state.activeCategory = catName;

        if (catName === '__main_all__' && state.activeMainCategory) {
          state.activeSubCategory = null;
          const subSep = document.getElementById('breadcrumbSubSeparator');
          const subLabel = document.getElementById('breadcrumbSubCat');
          if (subSep) subSep.style.display = 'none';
          if (subLabel) subLabel.style.display = 'none';
          document.querySelectorAll('.sub-cat-card').forEach(c => c.classList.remove('active'));
        }

        applyFiltersAndSort();
      });
    });
  }

  function renderCatalogCategories() {
    renderMainCategoriesGrid();
    renderCatalogCategoriesPills(getMainCategories(), '🏪 جميع المواد', 'all');
  }

  function setupCategoryBreadcrumbs() {
    const rootBtn = document.getElementById('breadcrumbRoot');
    const backBtn = document.getElementById('categoryBackToMainBtn');
    const mainCatLabel = document.getElementById('breadcrumbMainCat');
    const viewAllBtn = document.getElementById('viewAllInMainCatBtn');

    if (rootBtn) rootBtn.addEventListener('click', resetCategoryHierarchy);
    if (backBtn) backBtn.addEventListener('click', resetCategoryHierarchy);
    if (mainCatLabel) {
      mainCatLabel.addEventListener('click', () => {
        if (state.activeMainCategory) openMainCategory(state.activeMainCategory);
      });
    }
    if (viewAllBtn) {
      viewAllBtn.addEventListener('click', () => {
        if (state.activeMainCategory) {
          state.activeSubCategory = null;
          state.activeCategory = '__main_all__';
          const subSep = document.getElementById('breadcrumbSubSeparator');
          const subLabel = document.getElementById('breadcrumbSubCat');
          if (subSep) subSep.style.display = 'none';
          if (subLabel) subLabel.style.display = 'none';
          document.querySelectorAll('.sub-cat-card').forEach(c => c.classList.remove('active'));
          applyFiltersAndSort();
        }
      });
    }
  }

  function populateCompanyDropdown() {
    const select = document.getElementById('catalogCompanyFilter');
    if (!select) return;

    const companies = new Set();
    state.tools.forEach(t => {
      if (t.companyName && t.companyName.trim()) companies.add(t.companyName.trim());
    });

    let options = '<option value="">جميع الشركات / الماركات</option>';
    companies.forEach(c => {
      options += `<option value="${escapeHtml(c)}">${escapeHtml(c)}</option>`;
    });

    select.innerHTML = options;
  }

  function applyFiltersAndSort() {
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
    state.catalogPageSize = 80;
    const container = document.getElementById('catalogProductsGrid');
    if (container) {
      if (list.length === 0) {
        container.innerHTML = `
          <div style="grid-column: 1 / -1; text-align: center; padding: 50px 20px; background: #fff; border-radius: var(--radius-lg); border: 1.5px dashed var(--border-color);">
            <img src="assets/images/empty_cart.webp" style="width: 100px; margin: 0 auto 14px; opacity: 0.7;" alt="فارغ" />
            <h4 style="font-size: 16px; color: var(--text-main); margin-bottom: 6px;">لا توجد أصناف مطابقة</h4>
            <p style="font-size: 13px; color: var(--text-muted);">جرب تغيير خيارات البحث أو تصفح قسم آخر.</p>
          </div>
        `;
      } else {
        container.innerHTML = '';
        appendProductBatch(container, list, 0, state.catalogPageSize);
        state.catalogPage = 1;
        setupCatalogInfiniteScroll(container, list);
      }
    }

    const countLabel = document.getElementById('catalogResultsCount');
    if (countLabel) {
      countLabel.textContent = `تم العثور على (${list.length}) صنف`;
    }
  }

  // ── Infinite Scroll ────────────────────────────────────────────────────────

  function setupCatalogInfiniteScroll(container, list) {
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
    }, { rootMargin: '800px' });

    _catalogScrollObserver.observe(_catalogSentinel);
  }

  function rememberInternalProductNavigation(target) {
    try {
      const url = new URL(target, window.location.origin);
      const segments = url.pathname.split('/').filter(Boolean);
      if (url.origin !== window.location.origin || segments.length !== 2 || segments[0] !== 'tool') return;
      sessionStorage.setItem('shatiriInternalProductNavigation', JSON.stringify({ path: url.pathname, at: Date.now() }));
    } catch (e) {}
  }

  function navigateToInternalProduct(toolId) {
    const target = '/tool/' + encodeURIComponent(toolId) + '/';
    rememberInternalProductNavigation(target);
    window.location.href = target;
  }

  document.addEventListener('click', (event) => {
    if (event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    const target = event.target;
    const anchor = target && target.closest ? target.closest('a[href]') : null;
    if (!anchor || (anchor.target && anchor.target.toLowerCase() !== '_self')) return;
    rememberInternalProductNavigation(anchor.href);
  }, true);

  function appendProductBatch(container, list, start, count) {
    const end = Math.min(start + count, list.length);
    const fragment = document.createDocumentFragment();
    for (let i = start; i < end; i++) {
      fragment.appendChild(createProductCardElement(list[i], i));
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
              navigateToInternalProduct(tool.id);
            } else {
              window.ShatiriCart.addItem(tool, 1);
              showToast('تمت إضافة «' + tool.name + '» إلى السلة', 'success');
            }
          }
        });
      }
    });

    if (sentinel) container.appendChild(sentinel);
  }

  // ── Build a single product card <div> element ─────────────────────────────
  function createProductCardElement(tool, index = 0) {
    const img = (tool.images && tool.images.length > 0 && tool.images[0]) ? tool.images[0] : '/assets/images/logo.png';
    const price = parseFloat(tool.price || 0).toFixed(2);
    const location = tool.location || tool.companyName || 'جدة - شركة الشاطري';
    const isEager = (typeof index === 'number' && index < 8);

    const wrap = document.createElement('div');
    wrap.className = 'flutter-product-card-wrap';
    wrap.setAttribute('data-id', tool.id);
    wrap.innerHTML =
      '<a href="/tool/' + encodeURIComponent(tool.id) + '/" class="tool-card-link" data-id="' + escapeHtml(tool.id) + '" style="text-decoration:none;color:inherit;display:block;">' +
        '<div class="tool-img-container">' +
          '<span class="tool-price-badge-pill">' + price + ' ر.س</span>' +
          '<img src="' + escapeHtml(img) + '" ' + (isEager ? 'loading="eager" fetchpriority="high"' : 'loading="lazy" decoding="async"') +
               ' alt="' + escapeHtml(tool.name) + '" class="tool-card-img"' +
               ' onerror="this.onerror=null;this.src=\'/assets/images/logo.png\'" />' +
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
    if (!toolsList || toolsList.length === 0) {
      return '<div style="grid-column:1/-1;text-align:center;padding:50px 20px;">' +
             '<img src="assets/images/empty_cart.webp" style="width:100px;margin:0 auto 14px;opacity:0.7;" alt="فارغ" />' +
             '<h4>لا توجد أصناف مطابقة</h4></div>';
    }
    return toolsList.map((t, idx) => createProductCardElement(t, idx).outerHTML).join('');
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
            navigateToInternalProduct(tool.id);
          } else {
            window.ShatiriCart.addItem(tool, 1);
            showToast('تمت إضافة «' + tool.name + '» إلى السلة', 'success');
          }
        }
      });
    });
  }

  function renderToolsSkeleton() {
    const grids = [document.getElementById('homeBestSellersGrid'), document.getElementById('catalogProductsGrid')];
    grids.forEach(g => {
      if (g) {
        let html = '';
        for (let i = 0; i < 4; i++) {
          html += `<div class="skeleton" style="height: 240px; border-radius: var(--radius-lg);"></div>`;
        }
        g.innerHTML = html;
      }
    });
  }

  // ==========================================
  // PRODUCT DETAIL MODAL
  // ==========================================
  function openProductModal(tool) {
    state.selectedTool = tool;
    state.selectedQty = 1;
    state.selectedColor = (tool.colors && tool.colors.length > 0) ? tool.colors[0] : null;
    state.selectedSubTool = (tool.subTools && tool.subTools.length > 0) ? tool.subTools[0] : null;

    const modal = document.getElementById('productModalBackdrop');
    const content = document.getElementById('productModalContent');
    if (!modal || !content) return;

    const images = (tool.images && tool.images.length > 0) ? tool.images : ['assets/images/logo.png'];
    const currentPrice = state.selectedSubTool && state.selectedSubTool.price
      ? parseFloat(state.selectedSubTool.price)
      : parseFloat(tool.price || 0);

    let thumbsHtml = '';
    images.forEach((img, idx) => {
      thumbsHtml += `<img src="${escapeHtml(img)}" class="detail-thumb ${idx === 0 ? 'active' : ''}" data-index="${idx}" onerror="this.src='assets/images/logo.png'" />`;
    });

    let colorsHtml = '';
    if (tool.colors && tool.colors.length > 0) {
      colorsHtml = `
        <div class="form-group" style="margin-top: 12px;">
          <label>اللون:</label>
          <div class="color-swatches" id="modalColorsWrap">
            ${tool.colors.map((c, i) => `
              <div class="color-swatch ${i === 0 ? 'active' : ''}" style="background-color: ${escapeHtml(c)};" data-color="${escapeHtml(c)}"></div>
            `).join('')}
          </div>
        </div>
      `;
    }

    let subToolsHtml = '';
    if (tool.subTools && tool.subTools.length > 0) {
      subToolsHtml = `
        <div class="form-group" style="margin-top: 12px;">
          <label>المقاس / النوع الفرعي:</label>
          <select class="form-control" id="modalSubToolSelect">
            ${tool.subTools.map((st, i) => `
              <option value="${i}">${escapeHtml(st.name)} - ${parseFloat(st.price || tool.price).toFixed(2)} ر.س</option>
            `).join('')}
          </select>
        </div>
      `;
    }

    content.innerHTML = `
      <div class="product-detail-layout" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 24px; padding: 24px;">
        <div>
          <img src="${escapeHtml(images[0])}" id="modalMainImg" style="width: 100%; height: 260px; object-fit: cover; border-radius: var(--radius-lg); background: #f1f5f9;" onerror="this.src='assets/images/logo.png'" />
          <div style="display: flex; gap: 8px; margin-top: 10px; overflow-x: auto;">${thumbsHtml}</div>
        </div>
        <div style="display: flex; flex-direction: column;">
          <div style="font-size: 12px; color: var(--primary-light); font-weight: 600;">${escapeHtml(tool.category ? tool.category.name : 'مواد بناء')}</div>
          <h2 style="font-size: 20px; font-weight: 700; margin: 6px 0 10px; color: var(--text-main);">${escapeHtml(tool.name)}</h2>
          ${tool.companyName ? `<div style="font-size: 13px; color: var(--text-muted); margin-bottom: 8px;">🏢 الشركة: <strong>${escapeHtml(tool.companyName)}</strong></div>` : ''}
          <div style="font-size: 24px; font-weight: 700; color: var(--primary); margin-bottom: 12px;" id="modalPriceLabel">
            ${currentPrice.toFixed(2)} <span style="font-size: 14px; font-weight: normal; color: var(--text-muted);">ريال سعودي (غير شامل الضريبة)</span>
          </div>

          ${colorsHtml}
          ${subToolsHtml}

          <div style="margin-top: 14px;">
            <label style="font-size: 13px; font-weight: 600; display: block; margin-bottom: 6px;">الكمية:</label>
            <div class="cart-qty-ctrl" style="display: inline-flex; padding: 6px 12px;">
              <button type="button" id="modalQtyMinus" style="font-size: 18px; padding: 0 8px;">−</button>
              <span id="modalQtyVal" style="font-size: 16px; margin: 0 10px; min-width: 20px; text-align: center;">1</span>
              <button type="button" id="modalQtyPlus" style="font-size: 18px; padding: 0 8px;">+</button>
            </div>
          </div>

          <div style="display: flex; flex-direction: column; gap: 10px; margin-top: 24px;">
            <button class="btn-primary" id="modalAddToCartBtn" style="padding: 12px; font-size: 15px;">
              🛒 إضافة إلى السلة
            </button>
            <a id="modalWhatsAppBtn" target="_blank" class="btn-whatsapp" style="justify-content: center; padding: 12px;">
              💬 طلب مباشر عبر واتساب
            </a>
            <button type="button" id="modalShareProductBtn" class="btn-secondary" style="justify-content: center; padding: 11px;">
              📤 مشاركة رابط المنتج بالصورة
            </button>
            <a href="/tool/${encodeURIComponent(tool.id)}/" style="text-align: center; font-size: 13px; color: var(--primary); text-decoration: underline; margin-top: 6px; padding: 4px;">
              🔗 فتح صفحة المنتج المستقلة
            </a>
          </div>
        </div>
      </div>
    `;

    // Gallery Thumbs Click
    content.querySelectorAll('.detail-thumb').forEach(th => {
      th.addEventListener('click', () => {
        content.querySelectorAll('.detail-thumb').forEach(t => t.classList.remove('active'));
        th.classList.add('active');
        const idx = parseInt(th.getAttribute('data-index'), 10);
        document.getElementById('modalMainImg').src = images[idx];
      });
    });

    // Color Swatch Click
    content.querySelectorAll('.color-swatch').forEach(sw => {
      sw.addEventListener('click', () => {
        content.querySelectorAll('.color-swatch').forEach(s => s.classList.remove('active'));
        sw.classList.add('active');
        state.selectedColor = sw.getAttribute('data-color');
        updateModalWhatsAppLink();
      });
    });

    // SubTool Select Change
    const subToolSelect = document.getElementById('modalSubToolSelect');
    if (subToolSelect) {
      subToolSelect.addEventListener('change', (e) => {
        const idx = parseInt(e.target.value, 10);
        state.selectedSubTool = tool.subTools[idx];
        const newPrice = state.selectedSubTool.price ? parseFloat(state.selectedSubTool.price) : parseFloat(tool.price || 0);
        document.getElementById('modalPriceLabel').innerHTML = `${newPrice.toFixed(2)} <span style="font-size: 14px; font-weight: normal; color: var(--text-muted);">ريال سعودي (غير شامل الضريبة)</span>`;
        updateModalWhatsAppLink();
      });
    }

    // Qty +/-
    document.getElementById('modalQtyMinus').addEventListener('click', () => {
      if (state.selectedQty > 1) {
        state.selectedQty--;
        document.getElementById('modalQtyVal').textContent = state.selectedQty;
        updateModalWhatsAppLink();
      }
    });

    document.getElementById('modalQtyPlus').addEventListener('click', () => {
      state.selectedQty++;
      document.getElementById('modalQtyVal').textContent = state.selectedQty;
      updateModalWhatsAppLink();
    });

    function updateModalWhatsAppLink() {
      const price = state.selectedSubTool && state.selectedSubTool.price ? parseFloat(state.selectedSubTool.price) : parseFloat(tool.price || 0);
      let text = `مرحباً الشاطري لمواد البناء، أود طلب:\n*${tool.name}*\n`;
      if (state.selectedSubTool) text += `- المقاس/النوع: ${state.selectedSubTool.name}\n`;
      if (state.selectedColor) text += `- اللون: ${state.selectedColor}\n`;
      text += `- الكمية: ${state.selectedQty}\n`;
      text += `- الإجمالي: ${(state.selectedQty * price).toFixed(2)} ر.س\n`;
      document.getElementById('modalWhatsAppBtn').href = `https://wa.me/966573166318?text=${encodeURIComponent(text)}`;
    }
    updateModalWhatsAppLink();

    // Add to Cart
    document.getElementById('modalAddToCartBtn').addEventListener('click', () => {
      window.ShatiriCart.addItem(tool, state.selectedQty, {
        color: state.selectedColor,
        subTool: state.selectedSubTool
      });
      modal.classList.remove('open');
      showToast(`تمت إضافة «${tool.name}» إلى سلة المشتريات`, 'success');
    });

    const modalShareBtn = document.getElementById('modalShareProductBtn');
    if (modalShareBtn) {
      modalShareBtn.addEventListener('click', () => {
        openShareProductModal(tool);
      });
    }

    openModal(modal);
  }

  // ==========================================
  // CART PAGE VIEW
  // ==========================================
  function renderCartPage() {
    const items = window.ShatiriCart.getItems();
    const container = document.getElementById('cartPageItemsList');
    const subtotalEl = document.getElementById('cartPageSubtotal');
    const totalEl = document.getElementById('cartPageGrandTotal');
    const checkoutBtn = document.getElementById('cartPageCheckoutBtn');
    const whatsappBtn = document.getElementById('cartPageWhatsAppBtn');

    if (!container) return;

    if (items.length === 0) {
      container.innerHTML = `
        <div style="text-align: center; padding: 60px 20px; background: #fff; border-radius: var(--radius-xl); border: 1px solid var(--border-color);">
          <img src="assets/images/empty_cart.webp" style="width: 130px; margin: 0 auto 16px; opacity: 0.8;" alt="السلة فارغة" />
          <h3 style="font-size: 18px; margin-bottom: 8px; color: var(--text-main);">سلة مشترياتك فارغة</h3>
          <p style="font-size: 14px; color: var(--text-muted); margin-bottom: 20px;">تصفح أقسام مواد البناء والعوازل وأضف ما يحتاجه مشروعك.</p>
          <button class="btn-primary" id="emptyCartGoCatalog">🛍️ ابدأ التسوق الآن</button>
        </div>
      `;
      const btn = document.getElementById('emptyCartGoCatalog');
      if (btn) btn.addEventListener('click', () => switchView('categories'));
      if (subtotalEl) subtotalEl.textContent = '0.00 ر.س';
      if (totalEl) totalEl.textContent = '0.00 ر.س';
      if (checkoutBtn) { checkoutBtn.disabled = true; checkoutBtn.style.opacity = '0.5'; }
      if (whatsappBtn) { whatsappBtn.style.display = 'none'; }
      return;
    }

    if (checkoutBtn) { checkoutBtn.disabled = false; checkoutBtn.style.opacity = '1'; }
    if (whatsappBtn) { whatsappBtn.style.display = 'inline-flex'; }

    let html = '';
    items.forEach(item => {
      html += `
        <div class="cart-item" style="background: #fff; margin-bottom: 12px;">
          <img src="${escapeHtml(item.image)}" class="cart-item-img" alt="${escapeHtml(item.name)}" onerror="this.src='assets/images/logo.png'" />
          <div class="cart-item-info">
            <h4 class="cart-item-title">${escapeHtml(item.name)}</h4>
            <div class="cart-item-meta">
              ${item.selectedSubTool ? `<span>${escapeHtml(item.selectedSubTool)}</span>` : ''}
              ${item.selectedColor ? `<span style="display:inline-block;width:12px;height:12px;border-radius:50%;background:${escapeHtml(item.selectedColor)};vertical-align:middle;margin-right:4px;"></span>` : ''}
            </div>
            <div class="cart-item-price">${parseFloat(item.price).toFixed(2)} ر.س</div>
          </div>
          <div class="cart-qty-ctrl">
            <button type="button" class="page-cart-minus" data-key="${escapeHtml(item.key)}">−</button>
            <span>${item.quantity}</span>
            <button type="button" class="page-cart-plus" data-key="${escapeHtml(item.key)}">+</button>
          </div>
          <div class="cart-item-remove page-cart-remove" data-key="${escapeHtml(item.key)}" title="حذف">✕</div>
        </div>
      `;
    });

    container.innerHTML = html;

    const subtotal = window.ShatiriCart.getSubtotal().toFixed(2);
    const grandTotal = window.ShatiriCart.getGrandTotal().toFixed(2);
    if (subtotalEl) subtotalEl.textContent = `${subtotal} ر.س`;
    if (totalEl) totalEl.textContent = `${grandTotal} ر.س`;

    // Events
    container.querySelectorAll('.page-cart-minus').forEach(b => {
      b.addEventListener('click', () => {
        window.ShatiriCart.updateQuantity(b.getAttribute('data-key'), -1);
        renderCartPage();
      });
    });

    container.querySelectorAll('.page-cart-plus').forEach(b => {
      b.addEventListener('click', () => {
        window.ShatiriCart.updateQuantity(b.getAttribute('data-key'), 1);
        renderCartPage();
      });
    });

    container.querySelectorAll('.page-cart-remove').forEach(b => {
      b.addEventListener('click', () => {
        window.ShatiriCart.removeItem(b.getAttribute('data-key'));
        renderCartPage();
      });
    });
  }

  function initCartBadge() {
    updateBadge();
    window.addEventListener('shatiri:cart-updated', () => {
      updateBadge();
    });
  }

  function updateBadge() {
    const count = window.ShatiriCart.getCount();
    const badges = document.querySelectorAll('.cart-badge, .bottom-nav-badge');
    badges.forEach(b => {
      b.textContent = count;
      b.style.display = count > 0 ? 'flex' : 'none';
    });
  }

  // ==========================================
  // ORDERS VIEW (طلباتي - My Orders Tracking)
  // ==========================================
  async function loadMyOrders() {
    const container = document.getElementById('myOrdersContainer');
    const phoneInput = document.getElementById('myOrdersPhoneInput');
    if (!container) return;

    const savedPhone = localStorage.getItem('shatiri_customer_phone') || '';
    if (savedPhone && phoneInput && !phoneInput.value) {
      phoneInput.value = savedPhone;
    }

    const phoneToSearch = (phoneInput && phoneInput.value.trim()) || savedPhone;

    container.innerHTML = '<div class="skeleton" style="height: 120px; border-radius: var(--radius-lg);"></div>';

    try {
      const allOrders = await window.ShatiriApi.getAllOrders();
      state.orders = allOrders || [];

      let userOrders = state.orders;
      if (phoneToSearch) {
        userOrders = state.orders.filter(o => o.customerPhone && o.customerPhone.includes(phoneToSearch));
      }

      if (userOrders.length === 0) {
        container.innerHTML = `
          <div style="text-align: center; padding: 40px 20px; background: #fff; border-radius: var(--radius-lg); border: 1px solid var(--border-color);">
            <div style="font-size: 38px; margin-bottom: 10px;">📦</div>
            <h4 style="font-size: 16px; color: var(--text-main); margin-bottom: 6px;">لا توجد طلبات مسجلة بهذا الرقم</h4>
            <p style="font-size: 13px; color: var(--text-muted);">تأكد من إدخال نفس رقم الجوال المستخدم أثناء إتمام طلب الشراء.</p>
          </div>
        `;
        return;
      }

      let html = '';
      userOrders.forEach(order => {
        const date = order.timestamp ? new Date(order.timestamp).toLocaleString('ar-SA') : '';
        const statusMap = {
          pending: { text: 'قيد المراجعة والانتظار ⏳', cls: 'pending' },
          confirmed: { text: 'تم تأكيد الطلب وجارٍ التجهيز ✅', cls: 'confirmed' },
          delivered: { text: 'تم التوصيل بنجاح 🚚', cls: 'delivered' },
          cancelled: { text: 'تم إلغاء الطلب ❌', cls: 'cancelled' }
        };
        const statusInfo = statusMap[order.status] || { text: order.status || 'قيد الانتظار', cls: 'pending' };

        let itemsHtml = '';
        if (Array.isArray(order.items)) {
          order.items.forEach(it => {
            itemsHtml += `
              <div style="display: flex; align-items: center; justify-content: space-between; font-size: 13px; padding: 4px 0;">
                <span>• ${escapeHtml(it.name)} ${it.selectedSubTool ? `(${escapeHtml(it.selectedSubTool)})` : ''} × ${it.quantity}</span>
                <span style="font-weight: 600;">${(it.quantity * it.price).toFixed(2)} ر.س</span>
              </div>
            `;
          });
        }

        html += `
          <div class="order-card-widget">
            <div class="order-header-row">
              <span class="order-id-label">طلب #${escapeHtml(order.id.substring(0, 8))}</span>
              <span class="order-status-badge ${statusInfo.cls}">${statusInfo.text}</span>
            </div>
            <div style="font-size: 12px; color: var(--text-muted);">تاريخ الطلب: ${date}</div>

            <div style="background: var(--bg-page); padding: 12px; border-radius: var(--radius-md); margin: 6px 0;">
              ${itemsHtml}
              <div style="display: flex; justify-content: space-between; font-size: 14px; font-weight: 700; color: var(--primary); margin-top: 8px; padding-top: 8px; border-top: 1px dashed var(--border-color);">
                <span>المجموع الكلي:</span>
                <span>${parseFloat(order.total || 0).toFixed(2)} ر.س</span>
              </div>
            </div>

            ${order.confirmationNote ? `
              <div style="font-size: 13px; background: #e0f2fe; color: #0369a1; padding: 8px 12px; border-radius: var(--radius-sm);">
                <strong>ملاحظة الإدارة:</strong> ${escapeHtml(order.confirmationNote)}
              </div>
            ` : ''}

            ${order.reasonForRejection ? `
              <div style="font-size: 13px; background: #fee2e2; color: #b91c1c; padding: 8px 12px; border-radius: var(--radius-sm);">
                <strong>سبب الإلغاء:</strong> ${escapeHtml(order.reasonForRejection)}
              </div>
            ` : ''}
          </div>
        `;
      });

      container.innerHTML = html;
    } catch (err) {
      console.error('Error loading my orders:', err);
      container.innerHTML = '<p style="text-align: center; color: var(--danger);">تعذر جلب الطلبات، يرجى إعادة المحاولة.</p>';
    }
  }

  // ==========================================
  // UNIFIED ADMIN DASHBOARD MANAGEMENT
  // ==========================================
  // UNIFIED ADMIN DASHBOARD MANAGEMENT & ROUTING
  // ==========================================
  function checkUrlForAdmin() {
    const path = (window.location.pathname || '').toLowerCase();
    const search = (window.location.search || '').toLowerCase();
    const hash = (window.location.hash || '').toLowerCase();

    const isAdminUrl = path.startsWith('/admin') ||
                       path.startsWith('/dashboard') ||
                       path.startsWith('/control') ||
                       path.startsWith('/cp') ||
                       search.includes('admin') ||
                       hash === '#admin' ||
                       hash === '#dashboard' ||
                       hash.includes('admin');

    if (isAdminUrl) {
      // Open admin dashboard (prompts for password if not already logged in)
      updateAdminVisibility();
      openAdminDashboard();
    }
  }

  function checkAdminAuth() {
    const isAuth = (sessionStorage.getItem('shatiri_admin_logged') === 'true') ||
                   (localStorage.getItem('shatiri_admin_logged') === 'true');
    state.isAdminLoggedIn = isAuth;
    updateAdminVisibility();
  }

  function updateAdminVisibility() {
    const adminHeaderLink = document.getElementById('adminHeaderLink') || document.getElementById('adminHeaderBtn');
    if (adminHeaderLink) {
      adminHeaderLink.innerHTML = state.isAdminLoggedIn
        ? '<i class="fa-solid fa-shield-halved" style="font-size: 12px;"></i> <span>لوحة التحكم 👑</span>'
        : '<i class="fa-solid fa-shield-halved" style="font-size: 12px;"></i> <span>لوحة التحكم</span>';
    }
    const navLink = document.getElementById('adminNavDesktopLink');
    if (navLink) {
      navLink.innerHTML = state.isAdminLoggedIn
        ? '<i class="fa-solid fa-shield-halved" style="margin-left: 6px;"></i>لوحة التحكم 👑'
        : '<i class="fa-solid fa-shield-halved" style="margin-left: 6px;"></i>لوحة التحكم';
    }
  }

  function showAdminLoginModal() {
    const modal = document.getElementById('adminLoginModalBackdrop');
    if (modal) {
      modal.classList.add('open');
      const passInput = document.getElementById('adminPasscodeInput');
      const errDiv = document.getElementById('adminLoginError');
      if (passInput) {
        passInput.value = '';
        setTimeout(() => { passInput.focus(); }, 150);
      }
      if (errDiv) errDiv.style.display = 'none';
    }
  }

  function grantAdminAccess(rememberMe = true) {
    state.isAdminLoggedIn = true;
    if (rememberMe) {
      localStorage.setItem('shatiri_admin_logged', 'true');
    }
    sessionStorage.setItem('shatiri_admin_logged', 'true');
    updateAdminVisibility();
    const modal = document.getElementById('adminLoginModalBackdrop');
    if (modal) modal.classList.remove('open');
    showToast('تم فتح لوحة التحكم بنجاح ✅', 'success');
    switchView('admin');
    if (!window.location.pathname.startsWith('/admin')) {
      try { history.pushState(null, '', '/admin'); } catch (e) {}
    }
  }

  function normalizePasscode(str) {
    if (!str) return '';
    const arabicDigits = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
    let s = String(str).trim().toLowerCase();
    for (let i = 0; i < 10; i++) {
      s = s.split(arabicDigits[i]).join(String(i));
    }
    return s;
  }

  function openAdminDashboard() {
    state.currentView = 'admin';

    // Show view-admin
    document.querySelectorAll('.app-view').forEach(view => {
      view.classList.remove('active');
    });
    const targetView = document.getElementById('view-admin');
    if (targetView) targetView.classList.add('active');

    document.body.classList.add('is-admin-view');

    // Update Desktop Nav Active State
    document.querySelectorAll('.desktop-nav .nav-item').forEach(item => {
      item.classList.toggle('active', item.getAttribute('data-view') === 'admin');
    });

    // Update Mobile Bottom Nav Active State
    document.querySelectorAll('.mobile-bottom-nav .bottom-nav-tab').forEach(tab => {
      tab.classList.toggle('active', tab.getAttribute('data-view') === 'admin');
    });

    try {
      if (!window.location.pathname.startsWith('/admin') && window.location.hash !== '#admin') {
        history.pushState({ view: 'admin' }, '', '#admin');
      }
    } catch (e) {}

    if (!state.isAdminLoggedIn) {
      showAdminLoginModal();
    } else {
      refreshAdminData();
    }

    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  // Toggle password visibility in login modal
  const togglePassBtn = document.getElementById('toggleAdminPassView');
  if (togglePassBtn) {
    togglePassBtn.addEventListener('click', () => {
      const inp = document.getElementById('adminPasscodeInput');
      const icon = document.getElementById('adminPassEyeIcon');
      if (!inp) return;
      if (inp.type === 'password') {
        inp.type = 'text';
        if (icon) { icon.className = 'fa-solid fa-eye-slash'; }
      } else {
        inp.type = 'password';
        if (icon) { icon.className = 'fa-solid fa-eye'; }
      }
    });
  }

  // Admin Login Form Submit
  const adminLoginForm = document.getElementById('adminLoginForm');
  if (adminLoginForm) {
    adminLoginForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const passInput = document.getElementById('adminPasscodeInput');
      const errDiv = document.getElementById('adminLoginError');
      const raw = passInput ? passInput.value : '';
      const pass = normalizePasscode(raw);
      const correctPass = normalizePasscode(getAdminPasscode());

      if (pass && pass === correctPass) {
        if (errDiv) errDiv.style.display = 'none';
        const rememberMe = document.getElementById('adminRememberMe')?.checked ?? true;
        grantAdminAccess(rememberMe);
      } else {
        // Wrong password
        if (errDiv) errDiv.style.display = 'block';
        if (passInput) {
          passInput.value = '';
          passInput.focus();
          passInput.style.borderColor = '#dc2626';
          setTimeout(() => { passInput.style.borderColor = ''; }, 2000);
        }
      }
    });
  }

  // Admin Logout
  const adminLogoutBtn = document.getElementById('adminLogoutBtn');
  if (adminLogoutBtn) {
    adminLogoutBtn.addEventListener('click', () => {
      state.isAdminLoggedIn = false;
      sessionStorage.removeItem('shatiri_admin_logged');
      localStorage.removeItem('shatiri_admin_logged');
      updateAdminVisibility();
      showToast('تم تسجيل الخروج من لوحة التحكم', 'info');
      switchView('home');
      if (window.location.pathname.startsWith('/admin')) {
        try { history.pushState(null, '', '/'); } catch (e) {}
      }
    });
  }

  // Admin login modal — only close when user clicks X button explicitly
  // (do NOT close on backdrop click so admin can't bypass by clicking outside)
  const adminLoginModalEl = document.getElementById('adminLoginModalBackdrop');
  if (adminLoginModalEl) {
    adminLoginModalEl.addEventListener('click', (e) => {
      // Only close if user explicitly clicks the modal-close button (we removed it, so this is a no-op safety)
      if (e.target.classList.contains('modal-close')) {
        adminLoginModalEl.classList.remove('open');
      }
    });
  }

  // Admin Sub-Tabs Navigation
  document.querySelectorAll('.admin-nav-tabs .admin-tab-btn').forEach(btn => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('.admin-nav-tabs .admin-tab-btn').forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
      const tab = btn.getAttribute('data-admin-tab');
      state.adminActiveTab = tab;

      document.querySelectorAll('.admin-tab-section').forEach(sec => sec.style.display = 'none');
      const targetSec = document.getElementById(`admin-sec-${tab}`);
      if (targetSec) targetSec.style.display = 'block';

      if (tab === 'orders') {
        renderAdminOrders();
        refreshAdminOrdersOnly();
      }
      else if (tab === 'tools') renderAdminTools();
      else if (tab === 'categories') renderAdminCategories();
      else if (tab === 'posts') renderAdminPosts();
      else if (tab === 'companies') renderAdminCompanies();
      else if (tab === 'notifications') renderAdminNotifications();
      else if (tab === 'slider') renderAdminSlides();
      // settings tab needs no special render, it's static
    });
  });

  // ==========================================
  // ADMIN SETTINGS — Change Password
  // ==========================================
  const adminChangePassForm = document.getElementById('adminChangePassForm');
  if (adminChangePassForm) {
    adminChangePassForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const currentPass = document.getElementById('adminCurrentPass')?.value || '';
      const newPass = document.getElementById('adminNewPass')?.value || '';
      const confirmPass = document.getElementById('adminConfirmPass')?.value || '';
      const msgDiv = document.getElementById('adminChangePassMsg');

      function showMsg(text, isError) {
        if (!msgDiv) return;
        msgDiv.style.display = 'block';
        msgDiv.style.background = isError ? '#fef2f2' : '#f0fdf4';
        msgDiv.style.border = `1px solid ${isError ? '#fecaca' : '#bbf7d0'}`;
        msgDiv.style.color = isError ? '#dc2626' : '#166534';
        msgDiv.textContent = text;
      }

      // Verify current password
      const correctPass = normalizePasscode(getAdminPasscode());
      if (normalizePasscode(currentPass) !== correctPass) {
        showMsg('❌ كلمة السر الحالية غير صحيحة.', true);
        document.getElementById('adminCurrentPass').focus();
        return;
      }

      // Validate new password
      if (newPass.length < 6) {
        showMsg('❌ كلمة السر الجديدة يجب أن تكون 6 أحرف على الأقل.', true);
        document.getElementById('adminNewPass').focus();
        return;
      }

      if (newPass !== confirmPass) {
        showMsg('❌ كلمة السر الجديدة وتأكيدها غير متطابقين.', true);
        document.getElementById('adminConfirmPass').focus();
        return;
      }

      // Save new password
      setAdminPasscode(newPass);
      adminChangePassForm.reset();
      showMsg('✅ تم تغيير كلمة السر بنجاح! سيُطبَّق عند تسجيل الدخول التالي.', false);
      showToast('✅ تم تغيير كلمة السر بنجاح', 'success');
    });
  }

  // Toggle password visibility in settings form
  document.querySelectorAll('.admin-pass-toggle').forEach(btn => {
    btn.addEventListener('click', () => {
      const targetId = btn.getAttribute('data-target');
      const inp = document.getElementById(targetId);
      if (!inp) return;
      const icon = btn.querySelector('i');
      if (inp.type === 'password') {
        inp.type = 'text';
        if (icon) icon.className = 'fa-solid fa-eye-slash';
      } else {
        inp.type = 'password';
        if (icon) icon.className = 'fa-solid fa-eye';
      }
    });
  });

  // Universal Search State across Admin Sections
  const adminSearchState = {
    overview: '',
    tools: '',
    orders: '',
    categories: '',
    posts: '',
    companies: '',
    notifications: '',
    slider: ''
  };

  function normalizeArabicText(str) {
    if (!str || typeof str !== 'string') return '';
    return str
      .replace(/[\u064B-\u065F\u0670]/g, '') // remove diacritics / tashkeel
      .replace(/[إأآا]/g, 'ا')
      .replace(/ة/g, 'ه')
      .replace(/ى/g, 'ي')
      .toLowerCase()
      .trim();
  }

  function matchArabicSearch(text, query) {
    if (!query) return true;
    if (!text) return false;
    return normalizeArabicText(String(text)).includes(normalizeArabicText(query));
  }

  function initAdminSearchAndFilters() {
    const searchBindings = [
      { inputId: 'adminSearchOverview', clearId: 'adminClearOverview', key: 'overview', onSearch: (val) => handleOverviewSearch(val) },
      { inputId: 'adminSearchTools', clearId: 'adminClearTools', key: 'tools', onSearch: () => renderAdminTools() },
      { inputId: 'adminSearchOrders', clearId: 'adminClearOrders', key: 'orders', onSearch: () => renderAdminOrders() },
      { inputId: 'adminSearchCats', clearId: 'adminClearCats', key: 'categories', onSearch: () => renderAdminCategories() },
      { inputId: 'adminSearchPosts', clearId: 'adminClearPosts', key: 'posts', onSearch: () => renderAdminPosts() },
      { inputId: 'adminSearchCompanies', clearId: 'adminClearCompanies', key: 'companies', onSearch: () => renderAdminCompanies() },
      { inputId: 'adminSearchNotifs', clearId: 'adminClearNotifs', key: 'notifications', onSearch: () => renderAdminNotifications() },
      { inputId: 'adminSearchSlider', clearId: 'adminClearSlider', key: 'slider', onSearch: () => renderAdminSlides() }
    ];

    searchBindings.forEach(b => {
      const input = document.getElementById(b.inputId);
      const clearBtn = document.getElementById(b.clearId);
      if (!input) return;

      let debounceTimer = null;
      input.addEventListener('input', () => {
        const val = input.value.trim();
        adminSearchState[b.key] = val;
        if (clearBtn) clearBtn.style.display = val ? 'flex' : 'none';

        clearTimeout(debounceTimer);
        debounceTimer = setTimeout(() => {
          b.onSearch(val);
        }, 200);
      });

      if (clearBtn) {
        clearBtn.addEventListener('click', () => {
          input.value = '';
          adminSearchState[b.key] = '';
          clearBtn.style.display = 'none';
          b.onSearch('');
          input.focus();
        });
      }
    });

    function handleOverviewSearch(val) {
      const resultsInfo = document.getElementById('adminResultsOverview');
      if (!resultsInfo) return;
      if (!val) {
        resultsInfo.style.display = 'none';
        return;
      }
      const matchTools = state.tools.filter(t => matchArabicSearch(t.name, val));
      const matchOrders = state.orders.filter(o => matchArabicSearch(o.id, val) || matchArabicSearch(o.customerName, val));
      const matchCats = state.categories.filter(c => matchArabicSearch(c.name, val));

      resultsInfo.style.display = 'block';
      resultsInfo.innerHTML = `
        <div style="background:#fff;padding:12px;border-radius:var(--radius-md);border:1px solid var(--border-color);margin-top:8px;">
          <strong>نتائج البحث السريع:</strong>
          <span style="margin: 0 8px;">📦 ${matchTools.length} منتج</span> |
          <span style="margin: 0 8px;">🛍️ ${matchOrders.length} طلب</span> |
          <span style="margin: 0 8px;">🗂️ ${matchCats.length} قسم</span>
          <button type="button" class="btn-secondary" style="font-size:11.5px;padding:3px 10px;margin-right:10px;" onclick="document.querySelector('[data-admin-tab=tools]').click();const s=document.getElementById('adminSearchTools');if(s){s.value='${escapeHtml(val)}';s.dispatchEvent(new Event('input'));}">
            الانتقال للنتائج في المنتجات ❯
          </button>
        </div>
      `;
    }
  }

  async function refreshAdminOrdersOnly() {
    try {
      const orders = await window.ShatiriApi.getAllOrders();
      state.orders = orders || [];
      const totalOrdersEl = document.getElementById('adminStatTotalOrders');
      const pendingOrdersEl = document.getElementById('adminStatPendingOrders');
      if (totalOrdersEl) totalOrdersEl.textContent = state.orders.length;
      if (pendingOrdersEl) {
        const pendingCount = state.orders.filter(o => o.status === 'pending').length;
        pendingOrdersEl.textContent = pendingCount;
        const ordersTabBadge = document.getElementById('adminOrdersTabBadge');
        if (ordersTabBadge) {
          ordersTabBadge.textContent = pendingCount;
          ordersTabBadge.style.display = pendingCount > 0 ? 'inline-block' : 'none';
        }
      }
      renderAdminOrders();
      if (window.ShatiriNotifications && typeof window.ShatiriNotifications.checkOrders === 'function') {
        window.ShatiriNotifications.checkOrders(state.orders);
      }
    } catch (e) {
      console.error('Failed to refresh orders:', e);
      showToast('تعذر تحديث قائمة الطلبات: ' + (e.message || 'خطأ في الاتصال'), 'danger');
    }
  }

  const ADMIN_PUSH_PREF_KEY = 'shatiri_admin_push_enabled';
  const NOTIFY_BACKEND_URL = () => ((window.ShatiriShare && window.ShatiriShare.getProxyBaseUrl()) || 'https://shatiri-share.vercel.app') + '/api/notify-order';

  async function subscribeAdminBackgroundPush(forcePrompt = false) {
    try {
      if (!state.isAdminLoggedIn) return { ok: false, reason: 'not_admin' };
      if (!forcePrompt && localStorage.getItem(ADMIN_PUSH_PREF_KEY) === 'false') {
        return { ok: false, reason: 'disabled_by_pref' };
      }
      if (!('serviceWorker' in navigator) || !('PushManager' in window) || !('Notification' in window)) {
        return { ok: false, reason: 'unsupported' };
      }
      const perm = (Notification.permission === 'default' || forcePrompt)
        ? await Notification.requestPermission().catch(() => Notification.permission)
        : Notification.permission;
      if (perm !== 'granted') return { ok: false, reason: 'permission_' + perm };

      const reg = await navigator.serviceWorker.register('/sw.js');
      await navigator.serviceWorker.ready;
      const vapidKey = window.ShatiriWebPush && window.ShatiriWebPush.vapidPublicKey;
      if (!vapidKey) return { ok: false, reason: 'missing_vapid' };

      const padding = '='.repeat((4 - (vapidKey.length % 4)) % 4);
      const b64 = (vapidKey + padding).replace(/-/g, '+').replace(/_/g, '/');
      const raw = atob(b64);
      const appServerKey = new Uint8Array(raw.length);
      for (let i = 0; i < raw.length; i++) appServerKey[i] = raw.charCodeAt(i);

      let sub = await reg.pushManager.getSubscription();
      if (!sub) {
        sub = await reg.pushManager.subscribe({
          userVisibleOnly: true,
          applicationServerKey: appServerKey
        });
      }
      if (sub) {
        const token = await window.ShatiriApi.getAuthToken(true);
        const deviceLabel = `${navigator.platform || 'جهاز'} — ${/Mobile|Android|iPhone/i.test(navigator.userAgent) ? 'هاتف' : 'كمبيوتر'}`;
        const r = await fetch(NOTIFY_BACKEND_URL(), {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            ...(token ? { Authorization: `Bearer ${token}` } : {})
          },
          body: JSON.stringify({
            mode: 'subscribe_push',
            deviceLabel,
            subscription: sub.toJSON ? sub.toJSON() : sub
          })
        });
        const j = await r.json().catch(() => ({}));
        if (!r.ok || !j.ok) {
          return { ok: false, reason: j.error || ('HTTP ' + r.status) };
        }
        return { ok: true, deviceId: j.deviceId || null };
      }
      return { ok: false, reason: 'no_subscription' };
    } catch (e) {
      return { ok: false, reason: (e && e.name ? e.name + ': ' : '') + (e && e.message ? e.message : String(e)) };
    }
  }

  async function refreshPushControlPanel() {
    const statusBadge = document.getElementById('adminPushStatusBadge');
    const toggleEl = document.getElementById('adminPushEnabledToggle');
    const devicesList = document.getElementById('adminRegisteredDevicesList');
    if (toggleEl) {
      toggleEl.checked = localStorage.getItem(ADMIN_PUSH_PREF_KEY) !== 'false';
    }
    if (statusBadge) {
      if (!('Notification' in window) || !('serviceWorker' in navigator) || !('PushManager' in window)) {
        statusBadge.textContent = 'غير مدعوم في هذا المتصفح';
        statusBadge.style.background = '#fee2e2';
        statusBadge.style.color = '#b91c1c';
      } else if (Notification.permission === 'denied') {
        statusBadge.textContent = 'الإذن مرفوض (فعّله من إعدادات المتصفح)';
        statusBadge.style.background = '#fee2e2';
        statusBadge.style.color = '#b91c1c';
      } else if (Notification.permission === 'granted') {
        try {
          const reg = await navigator.serviceWorker.getRegistration('/sw.js');
          const sub = reg ? await reg.pushManager.getSubscription() : null;
          if (sub && localStorage.getItem(ADMIN_PUSH_PREF_KEY) !== 'false') {
            statusBadge.textContent = 'متصل ومفعّل ✅';
            statusBadge.style.background = '#dcfce7';
            statusBadge.style.color = '#15803d';
          } else {
            statusBadge.textContent = 'الإذن ممنوح — غير مسجل';
            statusBadge.style.background = '#fef3c7';
            statusBadge.style.color = '#b45309';
          }
        } catch (_) {
          statusBadge.textContent = 'الإذن ممنوح';
        }
      } else {
        statusBadge.textContent = 'بانتظار السماح بالإشعارات';
        statusBadge.style.background = '#f1f5f9';
        statusBadge.style.color = '#475569';
      }
    }

    if (devicesList && state.isAdminLoggedIn) {
      try {
        const token = await window.ShatiriApi.getAuthToken();
        const r = await fetch(NOTIFY_BACKEND_URL(), {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            ...(token ? { Authorization: `Bearer ${token}` } : {})
          },
          body: JSON.stringify({ mode: 'list_devices' })
        });
        const j = await r.json();
        const devices = Array.isArray(j.devices) ? j.devices : [];
        if (devices.length === 0) {
          devicesList.innerHTML = '<div>لا توجد أجهزة مسجلة حالياً. اضغط «تسجيل هذا الجهاز» لتلقي الإشعارات في الخلفية.</div>';
        } else {
          devicesList.innerHTML = devices.map(d => `
            <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;padding:6px 10px;background:#f8fafc;border:1px solid #e2e8f0;border-radius:8px;">
              <span>📲 <strong>${escapeHtml(d.deviceLabel || 'جهاز إداري')}</strong> <small style="color:#94a3b8;">(${d.updatedAt ? new Date(d.updatedAt).toLocaleString('ar-SA') : ''})</small></span>
              <button type="button" class="btn-danger admin-remove-push-device" data-device-id="${escapeHtml(d.id)}" style="font-size:11px;padding:3px 10px;">إلغاء تسجيل</button>
            </div>
          `).join('');
          devicesList.querySelectorAll('.admin-remove-push-device').forEach(btn => {
            btn.addEventListener('click', async () => {
              const devId = btn.getAttribute('data-device-id');
              const tok = await window.ShatiriApi.getAuthToken();
              await fetch(NOTIFY_BACKEND_URL(), {
                method: 'POST',
                headers: { 'Content-Type': 'application/json', ...(tok ? { Authorization: `Bearer ${tok}` } : {}) },
                body: JSON.stringify({ mode: 'remove_device', deviceId: devId })
              });
              showToast('تم إلغاء تسجيل الجهاز بنجاح', 'info');
              refreshPushControlPanel();
            });
          });
        }
      } catch (_) {
        devicesList.innerHTML = '<div>تعذر تحميل قائمة الأجهزة المسجلة</div>';
      }
    }
  }

  (function wireAdminPushControls() {
    const toggleEl = document.getElementById('adminPushEnabledToggle');
    if (toggleEl) {
      toggleEl.addEventListener('change', async () => {
        localStorage.setItem(ADMIN_PUSH_PREF_KEY, toggleEl.checked ? 'true' : 'false');
        if (toggleEl.checked) {
          await subscribeAdminBackgroundPush(true);
          showToast('تم تفعيل إشعارات الطلبات على هذا الجهاز ✅', 'success');
        } else {
          try {
            const reg = await navigator.serviceWorker.getRegistration('/sw.js');
            const sub = reg ? await reg.pushManager.getSubscription() : null;
            if (sub) await sub.unsubscribe();
          } catch (_) {}
          showToast('تم تعطيل الإشعارات على هذا الجهاز', 'info');
        }
        refreshPushControlPanel();
      });
    }

    const reqBtn = document.getElementById('btnRequestPushPermission');
    if (reqBtn) {
      reqBtn.addEventListener('click', async () => {
        if (!('Notification' in window)) return showToast('المتصفح لا يدعم الإشعارات', 'danger');
        const perm = await Notification.requestPermission();
        showToast(perm === 'granted' ? 'تم منح إذن الإشعارات بنجاح ✅' : 'لم يتم منح إذن الإشعارات', perm === 'granted' ? 'success' : 'warning');
        refreshPushControlPanel();
      });
    }

    const regBtn = document.getElementById('btnRegisterPushDevice');
    if (regBtn) {
      regBtn.addEventListener('click', async () => {
        localStorage.setItem(ADMIN_PUSH_PREF_KEY, 'true');
        const res = await subscribeAdminBackgroundPush(true);
        if (res.ok) {
          showToast('تم تسجيل هذا الجهاز لاستقبال إشعارات الطلبات ✅', 'success');
        } else {
          showToast('تعذر تسجيل الجهاز (' + (res.reason || 'خطأ') + ')', 'danger');
        }
        refreshPushControlPanel();
      });
    }

    const testBtn = document.getElementById('btnTestPushNotification');
    if (testBtn) {
      testBtn.addEventListener('click', async () => {
        try {
          const tok = await window.ShatiriApi.getAuthToken();
          const r = await fetch(NOTIFY_BACKEND_URL(), {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', ...(tok ? { Authorization: `Bearer ${tok}` } : {}) },
            body: JSON.stringify({ mode: 'test_push' })
          });
          const j = await r.json();
          if (j.ok && j.webPushResult && j.webPushResult.sentCount > 0) {
            showToast(`تم إرسال إشعار تجريبي إلى ${j.webPushResult.sentCount} جهاز ✅`, 'success');
          } else {
            showToast('سجّل جهازاً أولاً عبر «تسجيل هذا الجهاز» ثم أعد الاختبار', 'warning');
          }
        } catch (e) {
          showToast('فشل إرسال الإشعار التجريبي', 'danger');
        }
      });
    }
  })();

  async function refreshAdminData() {
    subscribeAdminBackgroundPush();
    // Stats
    const totalToolsEl = document.getElementById('adminStatTotalTools');
    const totalCatsEl = document.getElementById('adminStatTotalCats');
    const totalOrdersEl = document.getElementById('adminStatTotalOrders');
    const pendingOrdersEl = document.getElementById('adminStatPendingOrders');

    if (totalToolsEl) totalToolsEl.textContent = state.tools.length;
    if (totalCatsEl) totalCatsEl.textContent = state.categories.length;

    try {
      const orders = await window.ShatiriApi.getAllOrders();
      state.orders = orders || [];
      if (totalOrdersEl) totalOrdersEl.textContent = state.orders.length;
      if (pendingOrdersEl) {
        const pendingCount = state.orders.filter(o => o.status === 'pending').length;
        pendingOrdersEl.textContent = pendingCount;
        const ordersTabBadge = document.getElementById('adminOrdersTabBadge');
        if (ordersTabBadge) {
          ordersTabBadge.textContent = pendingCount;
          ordersTabBadge.style.display = pendingCount > 0 ? 'inline-block' : 'none';
        }
      }
      if (window.ShatiriNotifications && typeof window.ShatiriNotifications.checkOrders === 'function') {
        window.ShatiriNotifications.checkOrders(state.orders);
      }
    } catch (e) {
      console.error(e);
      showToast('تعذر تحميل الطلبات من قاعدة البيانات', 'danger');
    }

    try {
      const slides = await window.ShatiriApi.getSliderItems();
      state.sliderItems = slides || [];
    } catch (e) {
      console.warn('Could not refresh slider items', e);
    }

    renderAdminTools();
    renderAdminOrders();
    renderAdminCategories();
    renderAdminPosts();
    renderAdminCompanies();
    renderAdminNotifications();
    renderAdminSlides();

    // Open specific order if arrived from Web Push notification click (#view=admin&orderId=...)
    try {
      const hashStr = window.location.hash || '';
      const m = hashStr.match(/orderId=([^&]+)/);
      if (m && m[1] && window.ShatiriNotifications && typeof window.ShatiriNotifications.openOrderFromNotification === 'function') {
        const targetOrderId = decodeURIComponent(m[1]);
        window.history.replaceState(null, '', '#view=admin');
        setTimeout(() => window.ShatiriNotifications.openOrderFromNotification(targetOrderId), 150);
      }
    } catch (_) {}
  }

  // 1. ADMIN TOOLS TABLE
  function renderAdminTools() {
    const tableBody = document.getElementById('adminToolsTableBody');
    if (!tableBody) return;

    const q = adminSearchState.tools;
    let filteredTools = state.tools;
    if (q) {
      filteredTools = state.tools.filter(t =>
        matchArabicSearch(t.name, q) ||
        matchArabicSearch(t.id, q) ||
        matchArabicSearch(t.companyName, q) ||
        matchArabicSearch(t.category ? t.category.name : '', q) ||
        (Array.isArray(t.extraCategories) && t.extraCategories.some(c => matchArabicSearch(c.name, q)))
      );
    }

    const countInfo = document.getElementById('adminResultsTools');
    if (countInfo) {
      countInfo.textContent = `عرض ${filteredTools.length} من أصل ${state.tools.length} منتج`;
    }

    if (filteredTools.length === 0) {
      tableBody.innerHTML = `
        <tr>
          <td colspan="6" style="text-align: center; padding: 36px 20px;">
            <div style="color: var(--text-muted); font-size: 14px;">لا توجد منتجات مطابقة للبحث «${escapeHtml(q)}»</div>
          </td>
        </tr>
      `;
      return;
    }

    let html = '';
    filteredTools.forEach((tool) => {
      const img = (tool.images && tool.images.length > 0) ? tool.images[0] : 'assets/images/logo.png';
      const catName = tool.category ? tool.category.name : '-';
      const isBest = tool.bestSeller && tool.bestSeller > 0;
      const extraCount = Array.isArray(tool.extraCategories) ? tool.extraCategories.length : 0;
      const allCatsLabel = extraCount > 0
        ? `${escapeHtml(catName)} <span style="background:#e8f0fe;color:#1a56db;font-size:10px;padding:1px 5px;border-radius:20px;font-weight:600;">+${extraCount}</span>`
        : escapeHtml(catName);

      // Quantity badge
      let qtyHtml = '';
      if (tool.quantity != null && tool.quantity !== '') {
        const qty = parseInt(tool.quantity, 10);
        const qtyColor = qty === 0 ? '#dc2626' : qty < 5 ? '#d97706' : '#16a34a';
        qtyHtml = `<span style="background:${qtyColor}20;color:${qtyColor};font-size:11px;font-weight:700;padding:2px 8px;border-radius:20px;border:1px solid ${qtyColor}40;">${qty === 0 ? 'نفدت الكمية' : qty + ' وحدة'}</span>`;
      } else {
        qtyHtml = `<span style="color:var(--text-muted);font-size:11px;">غير محدد</span>`;
      }

      html += `
        <tr>
          <td>
            <div style="display: flex; align-items: center; gap: 10px;">
              <img src="${escapeHtml(img)}" style="width: 40px; height: 40px; border-radius: 6px; object-fit: cover;" onerror="this.src='assets/images/logo.png'" />
              <div>
                <strong>${escapeHtml(tool.name)}</strong>
                <div style="font-size: 11px; color: var(--text-muted);">${escapeHtml(tool.companyName || '')}</div>
              </div>
            </div>
          </td>
          <td>${allCatsLabel}</td>
          <td>
            <div class="admin-quick-price-box" style="display: flex; align-items: center; gap: 4px; white-space: nowrap;">
              <input type="number" step="0.5" min="0" class="admin-quick-price-input" data-id="${escapeHtml(tool.id)}" value="${parseFloat(tool.price || 0)}" style="width: 75px; padding: 4px 6px; font-size: 13px; font-weight: 700; border: 1.5px solid #cbd5e1; border-radius: 6px; text-align: center; direction: ltr; background: #fff;" title="اضغط Enter أو زر الحفظ لحفظ السعر الجديد فوراً" />
              <span style="font-size: 11px; color: var(--text-muted); font-weight: 600;">ر.س</span>
              <button type="button" class="action-icon-btn admin-quick-price-btn" data-id="${escapeHtml(tool.id)}" title="حفظ السعر فوراً في الموقع والتطبيق السحابي" style="background: #059669; color: #fff; width: 28px; height: 28px; border-radius: 6px; display: inline-flex; align-items: center; justify-content: center; border: none; cursor: pointer; font-size: 11px;">
                💾
              </button>
            </div>
          </td>
          <td>${qtyHtml}</td>
          <td>
            <button class="action-icon-btn admin-toggle-best" data-id="${escapeHtml(tool.id)}" data-best="${isBest ? 1 : 0}" title="${isBest ? 'إلغاء من الأكثر طلباً' : 'تحديد كأكثر طلباً'}">
              ${isBest ? '🔥' : '⭐'}
            </button>
          </td>
          <td>
            <div class="table-actions">
              <button class="action-icon-btn admin-share-tool" data-id="${escapeHtml(tool.id)}" title="مشاركة رابط المنتج بالصورة">📤</button>
              <button class="action-icon-btn admin-edit-tool" data-id="${escapeHtml(tool.id)}" title="تعديل كافة البيانات">✏️</button>
              <button class="action-icon-btn delete admin-delete-tool" data-id="${escapeHtml(tool.id)}" title="حذف">🗑️</button>
            </div>
          </td>
        </tr>
      `;
    });

    tableBody.innerHTML = html;

    // Admin Tools Events
    tableBody.querySelectorAll('.admin-toggle-best').forEach(btn => {
      btn.addEventListener('click', async () => {
        const id = btn.getAttribute('data-id');
        const currentBest = parseInt(btn.getAttribute('data-best'), 10);
        try {
          const newBest = await window.ShatiriApi.toggleToolBestSeller(id, currentBest);
          const t = state.tools.find(tool => tool.id === id);
          if (t) t.bestSeller = newBest;
          showToast('تم تحديث حالة المنتج', 'success');
          renderAdminTools();
          renderBestSellers();
        } catch (e) {
          showToast('فشل التحديث', 'danger');
        }
      });
    });

    tableBody.querySelectorAll('.admin-share-tool').forEach(btn => {
      btn.addEventListener('click', () => {
        const id = btn.getAttribute('data-id');
        const tool = state.tools.find(t => t.id === id);
        if (tool) openShareProductModal(tool);
      });
    });

    tableBody.querySelectorAll('.admin-edit-tool').forEach(btn => {
      btn.addEventListener('click', () => {
        const id = btn.getAttribute('data-id');
        const tool = state.tools.find(t => t.id === id);
        if (tool) openAddOrEditToolModal(tool);
      });
    });

    tableBody.querySelectorAll('.admin-delete-tool').forEach(btn => {
      btn.addEventListener('click', async () => {
        const id = btn.getAttribute('data-id');
        const tool = state.tools.find(t => t.id === id);
        const toolName = tool ? tool.name : 'هذا المنتج';

        const confirmed = confirm(
          `هل أنت متأكد من رغبتك في حذف المنتج «${toolName}» نهائياً من قاعدة البيانات والمتجر والتطبيق؟\n\nتنبيه: لا يمكن التراجع عن هذا الإجراء وسيتم حذف المنتج بشكل دائم وفوري.`
        );
        if (!confirmed) return;

        const originalContent = btn.innerHTML;
        btn.disabled = true;
        btn.innerHTML = '⏳';

        try {
          await window.ShatiriApi.deleteTool(id);

          // Remove from memory state and filtered lists
          state.tools = state.tools.filter(t => t.id !== id);
          state.filteredTools = state.filteredTools.filter(t => t.id !== id);

          showToast(`تم حذف المنتج «${toolName}» نهائياً بنجاح`, 'success');

          // Re-render admin tools and store views
          renderAdminTools();
          applyFiltersAndSort();
          renderBestSellers();
          renderRecentTools();
          renderHomeCompanies();
        } catch (e) {
          console.error('Admin deleteTool failed:', e);
          btn.disabled = false;
          btn.innerHTML = originalContent;
          showToast(e.message || 'فشل حذف المنتج من قاعدة البيانات', 'danger');
        }
      });
    });

    // Quick In-Table Price Save Button
    tableBody.querySelectorAll('.admin-quick-price-btn').forEach(btn => {
      btn.addEventListener('click', async (e) => {
        e.preventDefault();
        e.stopPropagation();
        const id = btn.getAttribute('data-id');
        const input = tableBody.querySelector(`.admin-quick-price-input[data-id="${id}"]`);
        if (!input) return;
        await handleQuickPriceSave(id, input.value, btn);
      });
    });

    // Enter Key on Quick Price Input
    tableBody.querySelectorAll('.admin-quick-price-input').forEach(input => {
      input.addEventListener('keydown', async (e) => {
        if (e.key === 'Enter') {
          e.preventDefault();
          e.stopPropagation();
          const id = input.getAttribute('data-id');
          const btn = tableBody.querySelector(`.admin-quick-price-btn[data-id="${id}"]`);
          await handleQuickPriceSave(id, input.value, btn);
        }
      });
    });
  }

  async function handleQuickPriceSave(id, rawPrice, btn) {
    const num = (window.ShatiriApi && typeof window.ShatiriApi.parseLocalizedNumber === 'function')
      ? window.ShatiriApi.parseLocalizedNumber(rawPrice)
      : parseFloat(rawPrice || 0);

    if (isNaN(num) || num <= 0) {
      showToast('يرجى إدخال سعر صحيح أكبر من الصفر', 'warning');
      return;
    }

    const originalContent = btn ? btn.innerHTML : '💾';
    if (btn) {
      btn.disabled = true;
      btn.innerHTML = '⏳';
    }

    try {
      await window.ShatiriApi.updateToolPrice(id, num);

      // Update state in memory
      const t = state.tools.find(tool => tool.id === id);
      if (t) {
        t.price = num;
        if (Array.isArray(t.subTools)) {
          t.subTools.forEach(st => { st.price = num; });
        }
      }

      // Update filteredTools
      const ft = state.filteredTools.find(tool => tool.id === id);
      if (ft) {
        ft.price = num;
        if (Array.isArray(ft.subTools)) {
          ft.subTools.forEach(st => { st.price = num; });
        }
      }

      // Update product modal if currently open for this tool
      if (state.selectedTool && state.selectedTool.id === id) {
        state.selectedTool.price = num;
        const modalPriceEl = document.getElementById('modalPriceLabel');
        if (modalPriceEl) {
          modalPriceEl.innerHTML = `${num.toFixed(2)} <span style="font-size: 14px; font-weight: normal; color: var(--text-muted);">ريال سعودي (شامل ضريبة القيمة)</span>`;
        }
      }

      // Direct live DOM update for any matching product cards on the screen
      document.querySelectorAll(`.flutter-product-card-wrap[data-id="${id}"] .tool-price-badge-pill, .product-item-card[data-id="${id}"] .product-card-price`).forEach(el => {
        if (el.classList.contains('product-card-price')) {
          el.innerHTML = `${num.toFixed(2)} <small>ر.س</small>`;
        } else {
          el.textContent = `${num.toFixed(2)} ر.س`;
        }
      });

      // Update shatiri_live_prices in localStorage for instant access across all tabs
      try {
        const lp = JSON.parse(localStorage.getItem('shatiri_live_prices') || '{}');
        lp[id] = num;
        localStorage.setItem('shatiri_live_prices', JSON.stringify(lp));
      } catch (e) {}

      // Silently refresh other visible cards & product catalog grid
      renderBestSellers();
      renderRecentTools();
      renderCatalogCategories();
      applyFiltersAndSort();

      if (btn) {
        btn.innerHTML = '✅';
        btn.style.background = '#16a34a';
        setTimeout(() => {
          btn.innerHTML = originalContent;
          btn.style.background = '#059669';
          btn.disabled = false;
        }, 2200);
      }

      const toolName = t ? t.name : 'المنتج';
      showToast(`تم تحديث سعر «${toolName}» إلى ${num.toFixed(2)} ر.س في الموقع والتطبيق فوراً ✅`, 'success');
    } catch (err) {
      console.error('Quick price save error:', err);
      if (btn) {
        btn.innerHTML = originalContent;
        btn.disabled = false;
      }
      showToast('تعذر حفظ السعر: ' + (err.message || 'خطأ غير معروف'), 'danger');
    }
  }

  // 2. ADMIN ORDERS TABLE
  function renderAdminOrders() {
    const tableBody = document.getElementById('adminOrdersTableBody');
    if (!tableBody) return;

    if (state.orders.length === 0) {
      tableBody.innerHTML = '<tr><td colspan="6" style="text-align: center; padding: 24px;">لا توجد طلبات واردة حالياً</td></tr>';
      const countInfo = document.getElementById('adminResultsOrders');
      if (countInfo) countInfo.textContent = '0 طلبات';
      return;
    }

    const q = adminSearchState.orders;
    let filteredOrders = state.orders;
    if (q) {
      filteredOrders = state.orders.filter(o =>
        matchArabicSearch(o.id, q) ||
        matchArabicSearch(o.customerName, q) ||
        matchArabicSearch(o.customerPhone, q) ||
        matchArabicSearch(o.customerAddress, q) ||
        matchArabicSearch(o.status, q)
      );
    }

    const countInfo = document.getElementById('adminResultsOrders');
    if (countInfo) {
      countInfo.textContent = `عرض ${filteredOrders.length} من أصل ${state.orders.length} طلب`;
    }

    if (filteredOrders.length === 0) {
      tableBody.innerHTML = `
        <tr>
          <td colspan="6" style="text-align: center; padding: 36px 20px;">
            <div style="color: var(--text-muted); font-size: 14px;">لا توجد طلبات مطابقة للبحث «${escapeHtml(q)}»</div>
          </td>
        </tr>
      `;
      return;
    }

    let html = '';
    filteredOrders.forEach(order => {
      const date = order.timestamp ? new Date(order.timestamp).toLocaleDateString('ar-SA') : '';
      const statusMap = {
        pending: { text: 'قيد الانتظار', cls: 'pending' },
        confirmed: { text: 'مؤكد', cls: 'confirmed' },
        delivered: { text: 'تم التوصيل', cls: 'delivered' },
        cancelled: { text: 'ملغي', cls: 'cancelled' }
      };
      const statusInfo = statusMap[order.status] || { text: order.status, cls: 'pending' };

      html += `
        <tr>
          <td>
            <strong>#${escapeHtml(order.id.substring(0, 8))}</strong>
            <div style="font-size: 11px; color: var(--text-muted);">${date}</div>
          </td>
          <td>
            <div>${escapeHtml(order.customerName || 'عميل المتجر')}</div>
            <a href="tel:${escapeHtml(order.customerPhone || '')}" style="font-size: 12px; color: var(--primary); direction: ltr; display: inline-block;">${escapeHtml(order.customerPhone || '')}</a>
          </td>
          <td>
            <span style="font-size: 12px;">${Array.isArray(order.items) ? order.items.length : 0} أصناف</span>
          </td>
          <td><strong>${parseFloat(order.total || 0).toFixed(2)} ر.س</strong></td>
          <td><span class="order-status-badge ${statusInfo.cls}">${statusInfo.text}</span></td>
          <td>
            <div class="table-actions">
              <button class="action-icon-btn admin-order-action" data-id="${escapeHtml(order.id)}" title="تغيير الحالة والتأكيد">⚙️</button>
              ${order.customerPhone ? `
                <a href="https://wa.me/${encodeURIComponent(order.customerPhone.replace(/\D/g, ''))}?text=${encodeURIComponent('مرحباً بخصوص طلبك من الشاطري لمواد البناء رقم #' + order.id.substring(0,6))}" target="_blank" class="action-icon-btn" style="color: #25D366;" title="محادثة واتساب">💬</a>
              ` : ''}
              <button class="action-icon-btn delete admin-delete-order" data-id="${escapeHtml(order.id)}" title="حذف الطلب">🗑️</button>
            </div>
          </td>
        </tr>
      `;
    });

    tableBody.innerHTML = html;

    // Order Action Events
    tableBody.querySelectorAll('.admin-order-action').forEach(btn => {
      btn.addEventListener('click', () => {
        const id = btn.getAttribute('data-id');
        const order = state.orders.find(o => o.id === id);
        if (order) openOrderActionModal(order);
      });
    });

    tableBody.querySelectorAll('.admin-delete-order').forEach(btn => {
      btn.addEventListener('click', async () => {
        const id = btn.getAttribute('data-id');
        if (confirm('هل أنت متأكد من حذف هذا الطلب؟')) {
          try {
            await window.ShatiriApi.deleteOrder(id);
            state.orders = state.orders.filter(o => o.id !== id);
            showToast('تم حذف الطلب', 'success');
            renderAdminOrders();
          } catch (e) {
            showToast('فشل حذف الطلب', 'danger');
          }
        }
      });
    });
  }

  // 3. ADMIN CATEGORIES TABLE
  function renderAdminCategories() {
    const tableBody = document.getElementById('adminCatsTableBody');
    if (!tableBody) return;

    const q = adminSearchState.categories;
    let filteredCats = state.categories;
    if (q) {
      filteredCats = state.categories.filter(c =>
        matchArabicSearch(c.name, q) ||
        matchArabicSearch(c.id, q)
      );
    }

    const countInfo = document.getElementById('adminResultsCats');
    if (countInfo) {
      countInfo.textContent = `عرض ${filteredCats.length} من أصل ${state.categories.length} قسم`;
    }

    if (filteredCats.length === 0) {
      tableBody.innerHTML = `
        <tr>
          <td colspan="3" style="text-align: center; padding: 36px 20px;">
            <div style="color: var(--text-muted); font-size: 14px;">لا توجد أقسام مطابقة للبحث «${escapeHtml(q)}»</div>
          </td>
        </tr>
      `;
      return;
    }

    let html = '';
    filteredCats.forEach(cat => {
      const img = cat.image || 'assets/images/tools.png';
      html += `
        <tr>
          <td>
            <div style="display: flex; align-items: center; gap: 10px;">
              <img src="${escapeHtml(img)}" style="width: 36px; height: 36px; border-radius: 50%; object-fit: cover;" onerror="this.src='assets/images/tools.png'" />
              <strong>${escapeHtml(cat.name)}</strong>
            </div>
          </td>
          <td>${cat.order || 1}</td>
          <td>
            <div class="table-actions">
              <button class="action-icon-btn admin-edit-cat" data-id="${escapeHtml(cat.id)}" title="تعديل">✏️</button>
              <button class="action-icon-btn delete admin-delete-cat" data-id="${escapeHtml(cat.id)}" title="حذف">🗑️</button>
            </div>
          </td>
        </tr>
      `;
    });

    tableBody.innerHTML = html;

    tableBody.querySelectorAll('.admin-edit-cat').forEach(btn => {
      btn.addEventListener('click', () => {
        const id = btn.getAttribute('data-id');
        const cat = state.categories.find(c => c.id === id);
        if (cat) openCategoryModal(cat);
      });
    });

    tableBody.querySelectorAll('.admin-delete-cat').forEach(btn => {
      btn.addEventListener('click', async () => {
        const id = btn.getAttribute('data-id');
        if (confirm('هل أنت متأكد من حذف هذا القسم؟')) {
          try {
            await window.ShatiriApi.deleteCategory(id);
            state.categories = state.categories.filter(c => c.id !== id);
            showToast('تم حذف القسم', 'success');
            renderAdminCategories();
            renderHomeCategories();
            renderCatalogCategories();
          } catch (e) {
            showToast('فشل حذف القسم', 'danger');
          }
        }
      });
    });
  }

  // 4. ADMIN POSTS & COMPANIES
  function renderAdminPosts() {
    const tableBody = document.getElementById('adminPostsTableBody');
    if (!tableBody) return;

    const q = adminSearchState.posts;
    let filteredPosts = state.posts;
    if (q) {
      filteredPosts = state.posts.filter(p =>
        matchArabicSearch(p.description, q) ||
        matchArabicSearch(p.category ? p.category.name : '', q)
      );
    }

    const countInfo = document.getElementById('adminResultsPosts');
    if (countInfo) {
      countInfo.textContent = `عرض ${filteredPosts.length} من أصل ${state.posts.length} عرض`;
    }

    if (filteredPosts.length === 0) {
      tableBody.innerHTML = `
        <tr>
          <td colspan="3" style="text-align: center; padding: 36px 20px;">
            <div style="color: var(--text-muted); font-size: 14px;">لا توجد عروض مطابقة للبحث «${escapeHtml(q)}»</div>
          </td>
        </tr>
      `;
      return;
    }

    let html = '';
    filteredPosts.forEach(post => {
      html += `
        <tr>
          <td><img src="${escapeHtml(post.imageUrl || 'assets/images/home_slide1.jpeg')}" style="width: 50px; height: 36px; border-radius: 4px; object-fit: cover;" /></td>
          <td>${escapeHtml(post.description ? post.description.substring(0, 60) + '...' : '')}</td>
          <td>
            <button class="action-icon-btn delete admin-delete-post" data-id="${escapeHtml(post.id)}">🗑️</button>
          </td>
        </tr>
      `;
    });

    tableBody.innerHTML = html;

    tableBody.querySelectorAll('.admin-delete-post').forEach(b => {
      b.addEventListener('click', async () => {
        const id = b.getAttribute('data-id');
        if (confirm('حذف هذا المنشور؟')) {
          await window.ShatiriApi.deletePost(id);
          state.posts = state.posts.filter(p => p.id !== id);
          showToast('تم حذف المنشور', 'success');
          renderAdminPosts();
          renderHomePosts();
        }
      });
    });
  }

  function renderAdminCompanies() {
    const tableBody = document.getElementById('adminCompaniesTableBody');
    if (!tableBody) return;

    const q = adminSearchState.companies;
    let filteredComps = state.companies;
    if (q) {
      filteredComps = state.companies.filter(c =>
        matchArabicSearch(c.name, q)
      );
    }

    const countInfo = document.getElementById('adminResultsCompanies');
    if (countInfo) {
      countInfo.textContent = `عرض ${filteredComps.length} من أصل ${state.companies.length} شركة`;
    }

    if (filteredComps.length === 0) {
      tableBody.innerHTML = `
        <tr>
          <td colspan="3" style="text-align: center; padding: 36px 20px;">
            <div style="color: var(--text-muted); font-size: 14px;">لا توجد شركات مطابقة للبحث «${escapeHtml(q)}»</div>
          </td>
        </tr>
      `;
      return;
    }

    let html = '';
    filteredComps.forEach(comp => {
      html += `
        <tr>
          <td><img src="${escapeHtml(comp.image || 'assets/images/logo.png')}" style="width: 36px; height: 36px; border-radius: 50%; object-fit: contain;" /></td>
          <td><strong>${escapeHtml(comp.name)}</strong></td>
          <td>
            <button class="action-icon-btn delete admin-delete-company" data-id="${escapeHtml(comp.id)}">🗑️</button>
          </td>
        </tr>
      `;
    });

    tableBody.innerHTML = html;

    tableBody.querySelectorAll('.admin-delete-company').forEach(b => {
      b.addEventListener('click', async () => {
        const id = b.getAttribute('data-id');
        if (confirm('حذف هذه الشركة؟')) {
          await window.ShatiriApi.deleteCompany(id);
          state.companies = state.companies.filter(c => c.id !== id);
          showToast('تم حذف الشركة', 'success');
          renderAdminCompanies();
          renderHomeCompanies();
        }
      });
    });
  }

  // 5. ADMIN NOTIFICATIONS HISTORY TAB
  function renderAdminNotifications() {
    refreshPushControlPanel();
    const container = document.getElementById('adminNotifHistoryList');
    if (!container || !window.ShatiriNotifications) return;

    const notifs = window.ShatiriNotifications.getNotifications();
    const readIds = window.ShatiriNotifications.getReadIds();
    const q = adminSearchState.notifications;

    let filtered = notifs;
    if (q) {
      filtered = notifs.filter(n =>
        matchArabicSearch(n.title, q) ||
        matchArabicSearch(n.desc, q) ||
        matchArabicSearch(n.orderId, q)
      );
    }

    const countInfo = document.getElementById('adminResultsNotifs');
    if (countInfo) {
      countInfo.textContent = `عرض ${filtered.length} من أصل ${notifs.length} تنبيه`;
    }

    if (filtered.length === 0) {
      container.innerHTML = `
        <div class="notif-empty-state" style="background:#fff;border-radius:var(--radius-md);border:1px dashed var(--border-color);padding:40px 20px;">
          <i class="fa-regular fa-bell-slash"></i>
          <p>${q ? 'لا توجد تنبيهات مطابقة للبحث' : 'سجل التنبيهات فارغ حالياً'}</p>
        </div>
      `;
      return;
    }

    let html = '';
    filtered.forEach(n => {
      const isRead = readIds.has(n.id);
      html += `
        <div class="notif-history-card ${isRead ? '' : 'unread'}" data-notif-id="${escapeHtml(n.id)}" data-order-id="${escapeHtml(n.orderId || '')}">
          <div class="notif-history-icon">${n.icon || '🛍️'}</div>
          <div class="notif-history-body">
            <div class="notif-history-title">
              <span>${escapeHtml(n.title)}</span>
              <span class="notif-time">${window.ShatiriNotifications.timeAgo(n.timestamp)}</span>
            </div>
            <div class="notif-history-desc">${escapeHtml(n.desc || '')}</div>
          </div>
          <div style="font-size:12px;color:var(--primary);font-weight:700;">تفاصيل ❯</div>
        </div>
      `;
    });
    container.innerHTML = html;

    container.querySelectorAll('.notif-history-card').forEach(card => {
      card.addEventListener('click', () => {
        const notifId = card.getAttribute('data-notif-id');
        const orderId = card.getAttribute('data-order-id');
        if (notifId) window.ShatiriNotifications.markAsRead(notifId);
        if (orderId) window.ShatiriNotifications.openOrderFromNotification(orderId);
      });
    });
  }

  // 6. ADMIN SLIDER MANAGEMENT TAB
  function renderAdminSlides() {
    const tableBody = document.getElementById('adminSlidesTableBody') || document.getElementById('adminSliderTableBody');
    if (!tableBody) return;

    const q = adminSearchState.slider;
    let filteredSlides = [...state.sliderItems].sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
    if (q) {
      filteredSlides = filteredSlides.filter(s =>
        matchArabicSearch(s.title, q) ||
        matchArabicSearch(s.description, q) ||
        matchArabicSearch(s.linkUrl, q)
      );
    }

    const countInfo = document.getElementById('adminResultsSlider');
    if (countInfo) {
      countInfo.textContent = `عرض ${filteredSlides.length} من أصل ${state.sliderItems.length} شريحة`;
    }

    // Interval Selector sync
    const intervalSelect = document.getElementById('adminSliderSpeedSelect') || document.getElementById('adminSliderIntervalSelect');
    if (intervalSelect) {
      const savedInterval = localStorage.getItem('shatiri_slider_interval') || '2500';
      intervalSelect.value = savedInterval;
    }

    if (filteredSlides.length === 0) {
      tableBody.innerHTML = `
        <tr>
          <td colspan="6" style="text-align: center; padding: 36px 20px;">
            <div style="color: var(--text-muted); font-size: 14px;">${q ? 'لا توجد شرائح مطابقة للبحث' : 'لا توجد شرائح عرض مضافة حالياً'}</div>
          </td>
        </tr>
      `;
      return;
    }

    let html = '';
    filteredSlides.forEach(slide => {
      const isLoc = slide.isStoreLocation || (slide.linkUrl && slide.linkUrl.includes('goo.gl'));
      const activeText = slide.isActive !== false ? 'مفعلة ✅' : 'معطلة ⏸️';
      const activeClass = slide.isActive !== false ? 'badge-success' : 'badge-secondary';

      html += `
        <tr>
          <td>
            <img src="${escapeHtml(slide.imageUrl)}" alt="${escapeHtml(slide.title || 'Slide')}" style="width: 70px; height: 42px; border-radius: 6px; object-fit: cover; border: 1px solid #e2e8f0;" onerror="this.src='/assets/images/home_slide1.jpeg'" />
          </td>
          <td>
            <div style="font-weight: 700; color: var(--text-main); display: flex; align-items: center; gap: 6px;">
              <span>${escapeHtml(slide.title || 'بدون عنوان')}</span>
              ${isLoc ? '<span style="background: #eff6ff; color: #1d4ed8; font-size: 10px; font-weight: 700; padding: 2px 6px; border-radius: 4px; border: 1px solid #bfdbfe;">📍 موقع المحل</span>' : ''}
            </div>
            ${slide.description ? `<div style="font-size: 11.5px; color: var(--text-muted); margin-top: 2px; max-width: 280px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">${escapeHtml(slide.description)}</div>` : ''}
          </td>
          <td>
            ${slide.linkUrl ? `
              <a href="${escapeHtml(slide.linkUrl)}" target="_blank" rel="noopener noreferrer" style="font-size: 11.5px; color: var(--primary); text-decoration: underline; max-width: 180px; display: inline-block; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">
                ${escapeHtml(slide.linkUrl)}
              </a>
            ` : '<span style="color: var(--text-muted); font-size: 12px;">-- لا يوجد رابط --</span>'}
          </td>
          <td>
            <div style="display: flex; align-items: center; gap: 6px;">
              <span style="font-weight: 700; font-size: 13px;">${Number(slide.order) || 1}</span>
            </div>
          </td>
          <td>
            <button type="button" class="admin-toggle-slide-active" data-id="${escapeHtml(slide.id)}" style="background: none; border: none; cursor: pointer; padding: 2px 6px; border-radius: 4px; font-size: 11.5px; font-weight: 700;">
              <span class="${activeClass}">${activeText}</span>
            </button>
          </td>
          <td>
            <div style="display: flex; gap: 6px; justify-content: center;">
              <button class="action-icon-btn edit admin-edit-slide" data-id="${escapeHtml(slide.id)}" title="تعديل الشريحة">✏️</button>
              <button class="action-icon-btn delete admin-delete-slide" data-id="${escapeHtml(slide.id)}" title="حذف الشريحة">🗑️</button>
            </div>
          </td>
        </tr>
      `;
    });

    tableBody.innerHTML = html;

    // Actions
    tableBody.querySelectorAll('.admin-edit-slide').forEach(btn => {
      btn.addEventListener('click', () => {
        const id = btn.getAttribute('data-id');
        const slide = state.sliderItems.find(s => s.id === id);
        if (slide) openSlideModal(slide);
      });
    });

    tableBody.querySelectorAll('.admin-delete-slide').forEach(btn => {
      btn.addEventListener('click', async () => {
        const id = btn.getAttribute('data-id');
        if (confirm('هل أنت متأكد من حذف هذه الشريحة؟')) {
          try {
            await window.ShatiriApi.deleteSliderItem(id);
            state.sliderItems = state.sliderItems.filter(s => s.id !== id);
            showToast('تم حذف شريحة العرض بنجاح', 'success');
            renderAdminSlides();
            renderHomeImageSlider();
          } catch (e) {
            showToast('تعذر حذف الشريحة', 'danger');
          }
        }
      });
    });

    tableBody.querySelectorAll('.admin-toggle-slide-active').forEach(btn => {
      btn.addEventListener('click', async () => {
        const id = btn.getAttribute('data-id');
        const slide = state.sliderItems.find(s => s.id === id);
        if (!slide) return;
        const newActive = !(slide.isActive !== false);
        try {
          await window.ShatiriApi.updateSliderItem(id, { isActive: newActive });
          slide.isActive = newActive;
          showToast(newActive ? 'تم تفعيل الشريحة' : 'تم تعطيل الشريحة مؤقتاً', 'info');
          renderAdminSlides();
          renderHomeImageSlider();
        } catch (e) {
          showToast('فشل تعديل حالة التفعيل', 'danger');
        }
      });
    });
  }

  // ==========================================
  // REAL-TIME ORDER NOTIFICATION SYSTEM
  // ==========================================
  function initOrderNotificationSystem() {
    const NOTIFS_STORAGE_KEY = 'shatiri_admin_notifications_v2';
    const READ_STORAGE_KEY = 'shatiri_read_notifications_v2';
    const KNOWN_ORDERS_KEY = 'shatiri_known_orders_v2';

    let notifications = [];
    let readIds = new Set();
    let knownOrders = {};

    try {
      notifications = JSON.parse(localStorage.getItem(NOTIFS_STORAGE_KEY) || '[]');
      readIds = new Set(JSON.parse(localStorage.getItem(READ_STORAGE_KEY) || '[]'));
      knownOrders = JSON.parse(localStorage.getItem(KNOWN_ORDERS_KEY) || '{}');
    } catch (e) {
      notifications = [];
      readIds = new Set();
      knownOrders = {};
    }

    function saveState() {
      try {
        localStorage.setItem(NOTIFS_STORAGE_KEY, JSON.stringify(notifications.slice(0, 100)));
        localStorage.setItem(READ_STORAGE_KEY, JSON.stringify(Array.from(readIds)));
        localStorage.setItem(KNOWN_ORDERS_KEY, JSON.stringify(knownOrders));
      } catch (e) {}
    }

    function playChime() {
      try {
        const AudioContext = window.AudioContext || window.webkitAudioContext;
        if (!AudioContext) return;
        const ctx = new AudioContext();
        const osc = ctx.createOscillator();
        const gain = ctx.createGain();
        osc.connect(gain);
        gain.connect(ctx.destination);
        osc.type = 'sine';
        osc.frequency.setValueAtTime(587.33, ctx.currentTime);
        osc.frequency.setValueAtTime(880, ctx.currentTime + 0.12);
        gain.gain.setValueAtTime(0.12, ctx.currentTime);
        gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.35);
        osc.start(ctx.currentTime);
        osc.stop(ctx.currentTime + 0.35);
      } catch (e) {}
    }

    function updateNotifBadges() {
      const unreadCount = notifications.filter(n => !readIds.has(n.id)).length;
      const bellBadge = document.getElementById('adminNotifBadge');
      const tabBadge = document.getElementById('adminNotifsTabBadge');
      const dropdownCount = document.getElementById('notifDropdownUnreadCount');

      if (bellBadge) {
        bellBadge.textContent = unreadCount > 99 ? '99+' : unreadCount;
        bellBadge.style.display = unreadCount > 0 ? 'inline-flex' : 'none';
      }
      if (tabBadge) {
        tabBadge.textContent = unreadCount > 99 ? '99+' : unreadCount;
        tabBadge.style.display = unreadCount > 0 ? 'inline-block' : 'none';
      }
      if (dropdownCount) {
        dropdownCount.textContent = `${unreadCount} جديد`;
      }
    }

    function timeAgo(date) {
      if (!date) return '';
      const now = new Date();
      const past = new Date(date);
      const diffSec = Math.floor((now - past) / 1000);
      if (diffSec < 60) return 'الآن';
      if (diffSec < 3600) return `منذ ${Math.floor(diffSec / 60)} دقيقة`;
      if (diffSec < 86400) return `منذ ${Math.floor(diffSec / 3600)} ساعة`;
      return past.toLocaleDateString('ar-SA');
    }

    function renderDropdown() {
      const container = document.getElementById('adminNotifList');
      if (!container) return;

      if (notifications.length === 0) {
        container.innerHTML = `
          <div class="notif-empty-state">
            <i class="fa-regular fa-bell-slash"></i>
            <p>لا توجد تنبيهات حالياً</p>
          </div>
        `;
        return;
      }

      let html = '';
      notifications.slice(0, 15).forEach(n => {
        const isRead = readIds.has(n.id);
        html += `
          <div class="notif-item ${isRead ? '' : 'unread'}" data-notif-id="${escapeHtml(n.id)}" data-order-id="${escapeHtml(n.orderId || '')}">
            <div class="notif-icon-box">${n.icon || '🛍️'}</div>
            <div class="notif-content">
              <div class="notif-title">
                <span>${escapeHtml(n.title)}</span>
                <span class="notif-time">${timeAgo(n.timestamp)}</span>
              </div>
              <div class="notif-desc">${escapeHtml(n.desc || n.message || '')}</div>
            </div>
          </div>
        `;
      });
      container.innerHTML = html;

      container.querySelectorAll('.notif-item').forEach(item => {
        item.addEventListener('click', () => {
          const notifId = item.getAttribute('data-notif-id');
          const orderId = item.getAttribute('data-order-id');
          readIds.add(notifId);
          saveState();
          updateNotifBadges();
          renderDropdown();
          if (state.adminActiveTab === 'notifications') renderAdminNotifications();
          closeDropdown();

          if (orderId) {
            openOrderFromNotification(orderId);
          }
        });
      });
    }

    function closeDropdown() {
      const dropdown = document.getElementById('adminNotifDropdown');
      if (dropdown) dropdown.classList.remove('open');
    }

    function toggleDropdown() {
      const dropdown = document.getElementById('adminNotifDropdown');
      if (dropdown) dropdown.classList.toggle('open');
    }

    async function openOrderFromNotification(orderId) {
      if (state.currentView !== 'admin') {
        switchView('admin');
      }
      const ordersTabBtn = document.querySelector('.admin-tab-btn[data-admin-tab="orders"]');
      if (ordersTabBtn) ordersTabBtn.click();

      let order = state.orders.find(o => o.id === orderId);
      if (!order) {
        try {
          const freshOrders = await window.ShatiriApi.getAllOrders();
          state.orders = freshOrders || [];
          order = state.orders.find(o => o.id === orderId);
        } catch (e) {}
      }

      if (order) {
        openOrderActionModal(order);
      } else {
        showToast('لم يتم العثور على تفاصيل الطلب #' + orderId.slice(0, 8), 'warning');
      }
    }

    function checkOrders(ordersList) {
      if (!Array.isArray(ordersList) || ordersList.length === 0) return;

      const isFirstRun = Object.keys(knownOrders).length === 0;
      let hasNewEvents = false;

      ordersList.forEach(order => {
        if (!order || !order.id) return;
        const prev = knownOrders[order.id];

        if (!prev) {
          knownOrders[order.id] = { status: order.status || 'pending', timestamp: order.timestamp };
          if (!isFirstRun) {
            const notifId = 'notif_new_' + order.id;
            const notif = {
              id: notifId,
              orderId: order.id,
              type: 'new_order',
              icon: '🛍️',
              title: `طلب جديد #${order.id.slice(0, 8)}`,
              desc: `${order.customerName || 'عميل'} - ${parseFloat(order.total || 0).toFixed(2)} ر.س`,
              timestamp: order.timestamp || Date.now()
            };
            if (!notifications.some(n => n.id === notifId)) {
              notifications.unshift(notif);
              hasNewEvents = true;
            }
          }
        } else if (prev.status !== order.status) {
          const statusLabels = {
            pending: 'قيد الانتظار',
            confirmed: 'تم التأكيد وجاري التجهيز',
            delivered: 'تم التوصيل بنجاح',
            cancelled: 'تم إلغاء الطلب'
          };
          const statusIcons = {
            pending: '⏳',
            confirmed: '✅',
            delivered: '🚚',
            cancelled: '❌'
          };
          const notifId = `notif_status_${order.id}_${order.status}`;
          const notif = {
            id: notifId,
            orderId: order.id,
            type: 'status_change',
            icon: statusIcons[order.status] || '📋',
            title: `تحديث الطلب #${order.id.slice(0, 8)}`,
            desc: `الحالة الجديدة: ${statusLabels[order.status] || order.status}`,
            timestamp: Date.now()
          };
          knownOrders[order.id].status = order.status;
          if (!notifications.some(n => n.id === notifId)) {
            notifications.unshift(notif);
            hasNewEvents = true;
          }
        }
      });

      if (hasNewEvents) {
        playChime();
        showToast('🔔 لديك تنبيهات جديدة في لوحة التحكم', 'info');
        if ('Notification' in window && Notification.permission === 'granted' && notifications[0] && localStorage.getItem(ADMIN_PUSH_PREF_KEY) !== 'false') {
          const latestNotif = notifications[0];
          const notifOpts = {
            body: latestNotif.desc || '',
            icon: '/assets/images/logo.png',
            badge: '/assets/images/logo.png',
            tag: latestNotif.id || 'shatiri-order',
            renotify: true,
            vibrate: [200, 100, 200],
            data: { url: latestNotif.orderId ? ('/#view=admin&orderId=' + encodeURIComponent(latestNotif.orderId)) : '/#view=admin' }
          };
          if ('serviceWorker' in navigator) {
            navigator.serviceWorker.ready
              .then(reg => reg.showNotification(latestNotif.title, notifOpts))
              .catch(() => { try { new Notification(latestNotif.title, notifOpts); } catch (_) {} });
          } else {
            try { new Notification(latestNotif.title, notifOpts); } catch (_) {}
          }
        }
      }

      saveState();
      updateNotifBadges();
      renderDropdown();
      if (state.adminActiveTab === 'notifications') {
        renderAdminNotifications();
      }
    }

    const bellBtn = document.getElementById('adminNotifBellBtn');
    if (bellBtn) {
      bellBtn.addEventListener('click', (e) => {
        e.stopPropagation();
        toggleDropdown();
      });
    }

    document.addEventListener('click', (e) => {
      const dropdown = document.getElementById('adminNotifDropdown');
      if (dropdown && dropdown.classList.contains('open') && !dropdown.contains(e.target) && e.target !== bellBtn && !bellBtn.contains(e.target)) {
        closeDropdown();
      }
    });

    const markAllBtn = document.getElementById('markAllNotifsReadBtn');
    if (markAllBtn) {
      markAllBtn.addEventListener('click', () => {
        notifications.forEach(n => readIds.add(n.id));
        saveState();
        updateNotifBadges();
        renderDropdown();
        if (state.adminActiveTab === 'notifications') renderAdminNotifications();
        showToast('تم تحديد جميع التنبيهات كمقروءة', 'success');
      });
    }

    const secMarkAllBtn = document.getElementById('notifSecMarkAllReadBtn');
    if (secMarkAllBtn) {
      secMarkAllBtn.addEventListener('click', () => {
        notifications.forEach(n => readIds.add(n.id));
        saveState();
        updateNotifBadges();
        renderDropdown();
        renderAdminNotifications();
        showToast('تم تحديد جميع التنبيهات كمقروءة', 'success');
      });
    }

    const clearBtn = document.getElementById('clearNotifsBtn');
    if (clearBtn) {
      clearBtn.addEventListener('click', () => {
        if (confirm('هل تريد مسح سجل التنبيهات؟')) {
          notifications = [];
          readIds.clear();
          saveState();
          updateNotifBadges();
          renderDropdown();
          if (state.adminActiveTab === 'notifications') renderAdminNotifications();
          showToast('تم مسح سجل التنبيهات', 'info');
        }
      });
    }

    const secClearBtn = document.getElementById('notifSecClearBtn');
    if (secClearBtn) {
      secClearBtn.addEventListener('click', () => {
        if (confirm('هل تريد مسح سجل التنبيهات بالكامل؟')) {
          notifications = [];
          readIds.clear();
          saveState();
          updateNotifBadges();
          renderDropdown();
          renderAdminNotifications();
          showToast('تم مسح سجل التنبيهات', 'info');
        }
      });
    }

    const viewAllLink = document.getElementById('notifViewAllTabBtn');
    if (viewAllLink) {
      viewAllLink.addEventListener('click', () => {
        closeDropdown();
        const tabBtn = document.querySelector('.admin-tab-btn[data-admin-tab="notifications"]');
        if (tabBtn) tabBtn.click();
      });
    }

    function updateConnStatus() {
      const isOnline = navigator.onLine;
      const dot = document.querySelector('#adminConnStatus .conn-dot');
      const text = document.getElementById('adminConnStatusText');
      if (dot && text) {
        if (isOnline) {
          dot.className = 'conn-dot online';
          text.textContent = 'متصل (Realtime)';
        } else {
          dot.className = 'conn-dot offline';
          text.textContent = 'غير متصل (Offline)';
        }
      }
    }
    window.addEventListener('online', updateConnStatus);
    window.addEventListener('offline', updateConnStatus);
    updateConnStatus();

    if (_notifsPollInterval) clearInterval(_notifsPollInterval);
    _notifsPollInterval = setInterval(async () => {
      if (state.isAdminLoggedIn && !document.hidden) {
        try {
          const freshOrders = await window.ShatiriApi.getAllOrders();
          if (Array.isArray(freshOrders)) {
            state.orders = freshOrders;
            checkOrders(freshOrders);
            const totalOrdersEl = document.getElementById('adminStatTotalOrders');
            const pendingOrdersEl = document.getElementById('adminStatPendingOrders');
            if (totalOrdersEl) totalOrdersEl.textContent = state.orders.length;
            if (pendingOrdersEl) {
              const pendingCount = state.orders.filter(o => o.status === 'pending').length;
              pendingOrdersEl.textContent = pendingCount;
              const badge = document.getElementById('adminOrdersTabBadge');
              if (badge) {
                badge.textContent = pendingCount;
                badge.style.display = pendingCount > 0 ? 'inline-block' : 'none';
              }
            }
            if (state.currentView === 'admin' && state.adminActiveTab === 'orders') {
              renderAdminOrders();
            }
          }
        } catch (e) {}
      }
    }, 20000);

    updateNotifBadges();
    renderDropdown();

    window.ShatiriNotifications = {
      checkOrders,
      getNotifications: () => notifications,
      getReadIds: () => readIds,
      timeAgo,
      openOrderFromNotification,
      markAsRead: (id) => { readIds.add(id); saveState(); updateNotifBadges(); renderDropdown(); }
    };
  }

  // ==========================================
  // MODALS & FORMS LOGIC (ADD/EDIT)
  // ==========================================
  // Tool Modal (Add / Edit)
  function normalizeArabicText(text) {
    if (!text) return '';
    return text.toString().trim().toLowerCase()
      .replace(/[أإآ]/g, 'ا')
      .replace(/ة/g, 'ه')
      .replace(/ى/g, 'ي')
      .replace(/[\u064B-\u065F]/g, '')
      .replace(/\s+/g, ' ');
  }

  function renderToolSubToolsEditor(subTools = []) {
    const list = document.getElementById('toolFormSubToolsList');
    if (!list) return;
    if (!Array.isArray(subTools) || subTools.length === 0) {
      list.innerHTML = '<div style="padding: 10px; text-align: center; color: #64748b; background: #fff; border: 1px dashed #cbd5e1; border-radius: 8px; font-size: 12px;">لا توجد مقاسات مضافة. اضغط «إضافة مقاس» لإضافة خيارات داخل هذا المنتج.</div>';
      return;
    }

    list.innerHTML = subTools.map((subTool, index) => `
      <div class="tool-subtool-row" data-index="${index}" style="padding: 10px; border: 1px solid #dbe3ee; border-radius: 9px; background: #fff;">
        <div style="display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 8px;">
          <strong style="font-size: 12px; color: #334155;">الخيار ${index + 1}</strong>
          <button type="button" class="tool-subtool-remove btn-danger" data-index="${index}" style="font-size: 11px; padding: 4px 8px;">حذف</button>
        </div>
        <input type="hidden" class="tool-subtool-id" value="${escapeHtml(String(subTool.id || ''))}" />
        <div style="display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1fr); gap: 8px;">
          <input type="text" class="form-control tool-subtool-name" style="grid-column: 1 / -1; min-width: 0;" value="${escapeHtml(String(subTool.name || ''))}" required placeholder="اسم المقاس/الخيار" aria-label="اسم المقاس أو الخيار" />
          <input type="number" min="0.01" step="0.01" class="form-control tool-subtool-price" style="min-width: 0;" value="${escapeHtml(String(subTool.price ?? ''))}" required placeholder="السعر" aria-label="سعر الخيار" />
          <input type="number" min="0" step="1" class="form-control tool-subtool-quantity" style="min-width: 0;" value="${escapeHtml(String(subTool.quantity ?? 0))}" placeholder="الكمية" aria-label="كمية الخيار" />
        </div>
        <textarea class="form-control tool-subtool-description" rows="2" style="margin-top: 8px;" placeholder="وصف أو تفاصيل إضافية (اختياري)">${escapeHtml(String(subTool.description || ''))}</textarea>
      </div>
    `).join('');
  }

  function collectToolSubToolsEditorRows() {
    const list = document.getElementById('toolFormSubToolsList');
    if (!list) return [];
    return Array.from(list.querySelectorAll('.tool-subtool-row')).map(row => ({
      id: row.querySelector('.tool-subtool-id')?.value.trim() || '',
      name: row.querySelector('.tool-subtool-name')?.value.trim() || '',
      priceText: row.querySelector('.tool-subtool-price')?.value.trim() || '',
      quantityText: row.querySelector('.tool-subtool-quantity')?.value.trim() || '',
      description: row.querySelector('.tool-subtool-description')?.value.trim() || ''
    }));
  }

  function parseToolFormNumber(value) {
    if (window.ShatiriApi && typeof window.ShatiriApi.parseLocalizedNumber === 'function') {
      return window.ShatiriApi.parseLocalizedNumber(value);
    }
    const parsed = parseFloat(String(value || '').replace(',', '.'));
    return Number.isFinite(parsed) ? parsed : 0;
  }

  const toolSubToolsList = document.getElementById('toolFormSubToolsList');
  const toolSubToolsAddButton = document.getElementById('toolFormAddSubToolBtn');
  const toolMainPriceInput = document.getElementById('toolFormPrice');

  if (toolSubToolsAddButton) {
    toolSubToolsAddButton.addEventListener('click', () => {
      const rows = collectToolSubToolsEditorRows();
      rows.push({ id: '', name: '', priceText: '', quantityText: '0', description: '' });
      renderToolSubToolsEditor(rows.map(row => ({
        ...row,
        price: row.priceText,
        quantity: row.quantityText
      })));
      const addedRow = toolSubToolsList?.lastElementChild;
      addedRow?.querySelector('.tool-subtool-name')?.focus();
    });
  }

  if (toolSubToolsList) {
    toolSubToolsList.addEventListener('click', (event) => {
      const removeButton = event.target.closest('.tool-subtool-remove');
      if (!removeButton) return;
      const rows = collectToolSubToolsEditorRows();
      rows.splice(parseInt(removeButton.dataset.index, 10), 1);
      renderToolSubToolsEditor(rows.map(row => ({
        ...row,
        price: row.priceText,
        quantity: row.quantityText
      })));
      const firstPrice = toolSubToolsList.querySelector('.tool-subtool-price');
      if (firstPrice && toolMainPriceInput) toolMainPriceInput.value = firstPrice.value;
    });

    toolSubToolsList.addEventListener('input', (event) => {
      if (event.target.matches('.tool-subtool-price') && event.target.closest('.tool-subtool-row')?.dataset.index === '0' && toolMainPriceInput) {
        toolMainPriceInput.value = event.target.value;
      }
    });
  }

  if (toolMainPriceInput && toolSubToolsList) {
    toolMainPriceInput.addEventListener('input', () => {
      const firstPrice = toolSubToolsList.querySelector('.tool-subtool-row[data-index="0"] .tool-subtool-price');
      if (firstPrice) firstPrice.value = toolMainPriceInput.value;
    });
  }

  function openAddOrEditToolModal(tool = null) {
    editingToolId = tool ? tool.id : null;
    const formIdInput = document.getElementById('toolFormId');
    if (formIdInput) formIdInput.value = editingToolId || '';
    const modal = document.getElementById('adminToolModalBackdrop');
    const title = document.getElementById('adminToolModalTitle');
    const form = document.getElementById('adminToolForm');

    if (title) title.textContent = tool ? 'تعديل بيانات المنتج' : 'إضافة منتج جديد';

    // Smart Existing App Product Selector
    const existingGroup = document.getElementById('toolFormExistingSelectGroup');
    const existingSelect = document.getElementById('toolFormExistingSelect');
    const nameMatchNotice = document.getElementById('toolNameMatchNotice');

    if (nameMatchNotice) {
      nameMatchNotice.style.display = 'none';
      nameMatchNotice.innerHTML = '';
    }

    if (existingGroup && existingSelect) {
      if (!tool) {
        existingGroup.style.display = 'block';
        const sortedTools = [...state.tools].sort((a, b) => (a.name || '').localeCompare(b.name || '', 'ar'));
        let opts = '<option value="">-- أو ادخل بيانات صنف جديد تماماً بالأسفل --</option>';
        sortedTools.forEach(t => {
          opts += `<option value="${escapeHtml(t.id)}">${escapeHtml(t.name)} (${t.price} ر.س)</option>`;
        });
        existingSelect.innerHTML = opts;
        existingSelect.value = '';

        existingSelect.onchange = () => {
          const selectedId = existingSelect.value;
          if (selectedId) {
            const foundTool = state.tools.find(t => t.id === selectedId);
            if (foundTool) {
              openAddOrEditToolModal(foundTool);
              const notice = document.getElementById('toolNameMatchNotice');
              if (notice) {
                notice.style.display = 'block';
                notice.style.background = '#eff6ff';
                notice.style.color = '#1e40af';
                notice.style.border = '1px solid #bfdbfe';
                notice.innerHTML = `ℹ️ تم استيراد بيانات المنتج من التطبيق: سيتم تحديثه ونشره على الموقع دون تكراره في التطبيق.`;
              }
            }
          }
        };
      } else {
        existingGroup.style.display = 'none';
      }
    }

    const nameInput = document.getElementById('toolFormName');
    if (nameInput) {
      nameInput.oninput = () => {
        const val = nameInput.value.trim();
        if (!nameMatchNotice) return;
        if (!val || editingToolId) {
          nameMatchNotice.style.display = 'none';
          return;
        }
        const norm = normalizeArabicText(val);
        const match = state.tools.find(t => normalizeArabicText(t.name) === norm);
        if (match) {
          nameMatchNotice.style.display = 'block';
          nameMatchNotice.style.background = '#eff6ff';
          nameMatchNotice.style.color = '#1e40af';
          nameMatchNotice.style.border = '1px solid #bfdbfe';
          nameMatchNotice.innerHTML = `ℹ️ هذا المنتج مسجل بالفعل في التطبيق («<strong>${escapeHtml(match.name)}</strong>»). عند الحفظ سيتم تحديثه ونشره على الموقع فقط دون تكراره في التطبيق!`;
        } else {
          nameMatchNotice.style.display = 'block';
          nameMatchNotice.style.background = '#f0fdf4';
          nameMatchNotice.style.color = '#166534';
          nameMatchNotice.style.border = '1px solid #bbf7d0';
          nameMatchNotice.innerHTML = `✨ منتج جديد: غير مسجل في التطبيق، سيتم إضافته ونشره في التطبيق والموقع معاً.`;
        }
      };
    }

    // Populate Category Dropdown (main)
    const catSelect = document.getElementById('toolFormCategory');
    if (catSelect) {
      catSelect.innerHTML = state.categories.map(c => `
        <option value="${escapeHtml(c.id)}" data-name="${escapeHtml(c.name)}" data-image="${escapeHtml(c.image || '')}" ${tool && tool.category && tool.category.id === c.id ? 'selected' : ''}>
          ${escapeHtml(c.name)}
        </option>
      `).join('');
    }

    // Populate Extra Categories Checkboxes
    const extraCatsContainer = document.getElementById('toolFormExtraCategories');
    if (extraCatsContainer) {
      // extraCategories is stored as array of {id, name, image}
      const existingExtra = tool && Array.isArray(tool.extraCategories) ? tool.extraCategories.map(c => c.id) : [];
      const mainCatId = tool && tool.category ? tool.category.id : '';
      extraCatsContainer.innerHTML = state.categories.map(c => `
        <label style="display: flex; align-items: center; gap: 8px; cursor: pointer; padding: 3px 0;">
          <input type="checkbox"
            name="extraCategory"
            value="${escapeHtml(c.id)}"
            data-name="${escapeHtml(c.name)}"
            data-image="${escapeHtml(c.image || '')}"
            ${existingExtra.includes(c.id) ? 'checked' : ''}
            style="width:15px; height:15px; accent-color: var(--primary);"
          />
          <span style="font-size:14px;">${escapeHtml(c.name)}</span>
        </label>
      `).join('');
    }

    // Populate Fields
    document.getElementById('toolFormName').value = tool ? tool.name : '';
    const descField = document.getElementById('toolFormDescription');
    if (descField) {
      descField.value = tool ? (tool.description || tool.location || '') : '';
    }
    document.getElementById('toolFormPrice').value = tool ? tool.price : '';
    document.getElementById('toolFormCost').value = tool && tool.costPrice ? tool.costPrice : '';
    document.getElementById('toolFormQuantity').value = tool && tool.quantity != null ? tool.quantity : '';
    renderToolSubToolsEditor(tool && Array.isArray(tool.subTools) ? tool.subTools : []);
    const firstSubToolPrice = toolSubToolsList?.querySelector('.tool-subtool-price');
    if (firstSubToolPrice && toolMainPriceInput) toolMainPriceInput.value = firstSubToolPrice.value;
    
    // Populate Companies Dropdown
    const companySelect = document.getElementById('toolFormCompany');
    const companyCustomInput = document.getElementById('toolFormCompanyCustom');
    if (companySelect) {
      const BASE_KNOWN_COMPANIES = [
        "الخزف السعودي", "اوسكو", "شركة بيتومات السعودية",
        "شركة قوس قزح لمنتجات البيتومين", "كواليتي خلاطات مياه",
        "جروهي الألمانية", "شركة دي سي بي", "ويبر الفرنسيه",
        "مصنع انقئ", "مصنع الخياط للمنتجات الاسمنتيه",
        "شركة بيل كيم", "سي آي سي CIC", "دهانات ساب SAB",
        "شركة سابت لصناعة البيتومين", "أفياش ومفاتيح وهج",
        "جوتن السعودية", "شركة هنكل الالمانية", "دادكو للبتروكيميائيات",
        "ليات العايد", "فيجن استار", "شركة الفنار للكهرباء",
        "دهانات الجزيرة", "شركة فيتونيت السعودية",
        "شركة سيكا السويسرية", "منتجات باتكس الالمانيه",
        "الطيار للصناعات البلاستيكية", "اهرام المدينه",
        "شركة خالد سعد للادوات الصحيه", "رويال لزوايا الديكور",
        "دهانات ناشونال", "دهانات فليكس", "بيتوبيور",
        "دهانات سي فور C4", "شركة مابي الايطالية", "شركة الخليج العربي للصناعات",
        "شركة الفوسام المحدودة"
      ];

      const companiesSet = new Set(BASE_KNOWN_COMPANIES);
      if (Array.isArray(state.companies)) {
        state.companies.forEach(c => {
          if (c && c.name && c.name.trim()) companiesSet.add(c.name.trim());
        });
      }
      if (Array.isArray(state.tools)) {
        state.tools.forEach(t => {
          if (t && t.companyName && t.companyName.trim()) companiesSet.add(t.companyName.trim());
        });
      }

      const sortedCompanies = Array.from(companiesSet).sort((a, b) => a.localeCompare(b, 'ar'));

      let optionsHtml = '<option value="">-- بدون تحديد شركة (عامة) --</option>';
      sortedCompanies.forEach(comp => {
        optionsHtml += `<option value="${escapeHtml(comp)}">${escapeHtml(comp)}</option>`;
      });
      optionsHtml += '<option value="__custom__">➕ كتابة شركة / ماركة جديدة...</option>';
      companySelect.innerHTML = optionsHtml;

      const currentCompany = tool && tool.companyName ? tool.companyName.trim() : '';
      if (currentCompany) {
        if (sortedCompanies.includes(currentCompany)) {
          companySelect.value = currentCompany;
          if (companyCustomInput) {
            companyCustomInput.style.display = 'none';
            companyCustomInput.value = '';
          }
        } else {
          companySelect.value = '__custom__';
          if (companyCustomInput) {
            companyCustomInput.style.display = 'block';
            companyCustomInput.value = currentCompany;
          }
        }
      } else {
        companySelect.value = '';
        if (companyCustomInput) {
          companyCustomInput.style.display = 'none';
          companyCustomInput.value = '';
        }
      }
    }
    
    // Image Preview and Reset
    const existingImageUrl = tool && tool.images && tool.images.length > 0 ? tool.images[0] : '';
    document.getElementById('toolFormImageUrl').value = existingImageUrl;
    
    const previewContainer = document.getElementById('toolImagePreviewContainer');
    const promptContainer = document.getElementById('toolImagePrompt');
    const previewImg = document.getElementById('toolImagePreviewImg');
    const statusEl = document.getElementById('toolImageUploadStatus');
    const fileInput = document.getElementById('toolFormFileInput');

    if (fileInput) fileInput.value = '';
    if (statusEl) statusEl.textContent = '';

    if (existingImageUrl && existingImageUrl !== 'assets/images/logo.png') {
      if (previewImg) previewImg.src = existingImageUrl;
      if (previewContainer) previewContainer.style.display = 'flex';
      if (promptContainer) promptContainer.style.display = 'none';
    } else {
      if (previewContainer) previewContainer.style.display = 'none';
      if (promptContainer) promptContainer.style.display = 'block';
      if (previewImg) previewImg.src = '';
    }

    document.getElementById('toolFormBestSeller').checked = !!(tool && tool.bestSeller > 0);

    openModal(modal);
  }

  // Setup Image Upload Click & Change Handlers
  const toolDropArea = document.getElementById('toolImageDropArea');
  const toolFileInput = document.getElementById('toolFormFileInput');
  const toolChangeBtn = document.getElementById('toolImageChangeBtn');
  const toolRemoveBtn = document.getElementById('toolImageRemoveBtn');

  if (toolDropArea && toolFileInput) {
    toolDropArea.addEventListener('click', (e) => {
      // Don't trigger if clicked on change or remove button
      if (e.target.closest('#toolImageRemoveBtn') || e.target.closest('#toolImageChangeBtn')) return;
      toolFileInput.click();
    });
  }

  if (toolChangeBtn && toolFileInput) {
    toolChangeBtn.addEventListener('click', (e) => {
      e.stopPropagation();
      toolFileInput.click();
    });
  }

  if (toolRemoveBtn) {
    toolRemoveBtn.addEventListener('click', (e) => {
      e.stopPropagation();
      if (toolFileInput) toolFileInput.value = '';
      document.getElementById('toolFormImageUrl').value = '';
      const previewContainer = document.getElementById('toolImagePreviewContainer');
      const promptContainer = document.getElementById('toolImagePrompt');
      const previewImg = document.getElementById('toolImagePreviewImg');
      const statusEl = document.getElementById('toolImageUploadStatus');

      if (previewImg) previewImg.src = '';
      if (previewContainer) previewContainer.style.display = 'none';
      if (promptContainer) promptContainer.style.display = 'block';
      if (statusEl) statusEl.textContent = '';
    });
  }

  if (toolFileInput) {
    toolFileInput.addEventListener('change', async (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;

      const previewContainer = document.getElementById('toolImagePreviewContainer');
      const promptContainer = document.getElementById('toolImagePrompt');
      const previewImg = document.getElementById('toolImagePreviewImg');
      const statusEl = document.getElementById('toolImageUploadStatus');

      // Instant local preview
      const localUrl = URL.createObjectURL(file);
      if (previewImg) previewImg.src = localUrl;
      if (previewContainer) previewContainer.style.display = 'flex';
      if (promptContainer) promptContainer.style.display = 'none';
      if (statusEl) {
        statusEl.textContent = 'جارٍ رفع الصورة للسحابة... ⏳';
        statusEl.style.color = '#01417E';
      }

      try {
        const publicUrl = await window.ShatiriApi.uploadImage(file, 'images');
        document.getElementById('toolFormImageUrl').value = publicUrl;
        if (statusEl) {
          statusEl.textContent = 'تم رفع الصورة بنجاح ✅';
          statusEl.style.color = '#10b981';
        }
      } catch (err) {
        console.error('Image upload failed:', err);
        if (statusEl) {
          statusEl.textContent = 'تعذر رفع الصورة: ' + err.message;
          statusEl.style.color = '#ef4444';
        }
      }
    });
  }

  // Handle Company Dropdown change for custom company input
  const toolCompanySelect = document.getElementById('toolFormCompany');
  const toolCompanyCustomInput = document.getElementById('toolFormCompanyCustom');
  if (toolCompanySelect) {
    toolCompanySelect.addEventListener('change', () => {
      if (toolCompanySelect.value === '__custom__') {
        if (toolCompanyCustomInput) {
          toolCompanyCustomInput.style.display = 'block';
          toolCompanyCustomInput.focus();
        }
      } else {
        if (toolCompanyCustomInput) {
          toolCompanyCustomInput.style.display = 'none';
          toolCompanyCustomInput.value = '';
        }
      }
    });
  }

  const adminToolForm = document.getElementById('adminToolForm');
  if (adminToolForm) {
    adminToolForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const submitBtn = adminToolForm.querySelector('button[type="submit"]');
      submitBtn.disabled = true;
      submitBtn.textContent = 'جارٍ الحفظ…';

      try {
        const name = document.getElementById('toolFormName').value.trim();
        const descField = document.getElementById('toolFormDescription');
        const description = descField ? descField.value.trim() : '';
        let price = (window.ShatiriApi && typeof window.ShatiriApi.parseLocalizedNumber === 'function')
          ? window.ShatiriApi.parseLocalizedNumber(document.getElementById('toolFormPrice').value)
          : parseFloat(document.getElementById('toolFormPrice').value);
        const costVal = document.getElementById('toolFormCost').value;
        const costPrice = costVal ? ((window.ShatiriApi && typeof window.ShatiriApi.parseLocalizedNumber === 'function')
          ? window.ShatiriApi.parseLocalizedNumber(costVal)
          : parseFloat(costVal)) : null;
        const quantityVal = document.getElementById('toolFormQuantity').value;
        const quantity = quantityVal !== '' ? parseInt(quantityVal, 10) : null;

        const rawSubTools = collectToolSubToolsEditorRows();
        const subTools = rawSubTools.map((subTool, index) => {
          const subToolPrice = parseToolFormNumber(subTool.priceText);
          const parsedQuantity = subTool.quantityText === '' ? 0 : parseToolFormNumber(subTool.quantityText);
          if (!subTool.name) throw new Error(`أدخل اسم المقاس أو الخيار رقم ${index + 1}.`);
          if (!Number.isFinite(subToolPrice) || subToolPrice <= 0) throw new Error(`أدخل سعرًا صحيحًا للخيار رقم ${index + 1}.`);
          if (!Number.isInteger(parsedQuantity) || parsedQuantity < 0) throw new Error(`أدخل كمية صحيحة للخيار رقم ${index + 1}.`);
          return {
            id: subTool.id || `web-${Date.now()}-${index}-${Math.random().toString(36).slice(2, 8)}`,
            name: subTool.name,
            price: subToolPrice,
            description: subTool.description,
            quantity: parsedQuantity
          };
        });
        if (subTools.length > 0) {
          price = subTools[0].price;
          document.getElementById('toolFormPrice').value = price.toFixed(2);
        }
        
        let companyName = '';
        if (toolCompanySelect) {
          if (toolCompanySelect.value === '__custom__') {
            companyName = toolCompanyCustomInput ? toolCompanyCustomInput.value.trim() : '';
          } else {
            companyName = toolCompanySelect.value.trim();
          }
        }
        
        let imageUrl = document.getElementById('toolFormImageUrl').value.trim();
        const fileInput = document.getElementById('toolFormFileInput');

        // If file selected but not finished uploading yet or is blob URL
        if (fileInput && fileInput.files && fileInput.files[0] && (!imageUrl || imageUrl.startsWith('blob:'))) {
          submitBtn.textContent = 'جارٍ رفع الصورة للسحابة… ⏳';
          imageUrl = await window.ShatiriApi.uploadImage(fileInput.files[0], 'images');
          document.getElementById('toolFormImageUrl').value = imageUrl;
        }

        if (!imageUrl) {
          imageUrl = '/assets/images/logo.png';
        }

        const isBest = document.getElementById('toolFormBestSeller').checked ? 1 : 0;

        // Main category
        const catSelect = document.getElementById('toolFormCategory');
        const selectedOption = catSelect && catSelect.selectedIndex >= 0 ? catSelect.options[catSelect.selectedIndex] : null;
        const category = {
          id: catSelect ? catSelect.value : '',
          name: selectedOption ? selectedOption.getAttribute('data-name') : 'أدوات عامة',
          image: selectedOption ? (selectedOption.getAttribute('data-image') || '') : ''
        };

        // Extra categories (multi-select checkboxes)
        const extraChecks = document.querySelectorAll('#toolFormExtraCategories input[name="extraCategory"]:checked');
        const extraCategories = Array.from(extraChecks).map(cb => ({
          id: cb.value,
          name: cb.getAttribute('data-name') || '',
          image: cb.getAttribute('data-image') || ''
        })).filter(c => c.id !== category.id); // exclude main category

        const formIdInput = document.getElementById('toolFormId');
        let targetId = editingToolId || (formIdInput ? formIdInput.value.trim() : null);
        if (!targetId) {
          const norm = normalizeArabicText(name);
          const existingMatch = state.tools.find(t => normalizeArabicText(t.name) === norm);
          if (existingMatch) {
            targetId = existingMatch.id;
          }
        }

        const existingTool = targetId ? (state.tools.find(t => t.id === targetId) || {}) : null;
        let imagesToSave = [imageUrl];
        if (existingTool && Array.isArray(existingTool.images) && existingTool.images.length > 0) {
          if ((!fileInput || !fileInput.files || !fileInput.files.length) && existingTool.images[0] === imageUrl) {
            imagesToSave = existingTool.images;
          }
        }

        const payload = {
          name,
          description,
          location: description || 'جدة',
          price,
          costPrice,
          quantity,
          companyName,
          images: imagesToSave,
          category,
          extraCategories,
          subTools,
          bestSeller: isBest
        };

        let createdNewTool = null;
        if (targetId) {
          // Product exists in app/Firestore: update & publish to web and app
          const existingTool = state.tools.find(t => t.id === targetId) || {};
          const fullPayload = {
            ...existingTool,
            ...payload,
            id: targetId
          };

          const updated = await window.ShatiriApi.updateTool(targetId, fullPayload);
          const idx = state.tools.findIndex(t => t.id === targetId);
          if (idx > -1) {
            state.tools[idx] = { ...state.tools[idx], ...payload, ...(updated || {}), id: targetId };
          } else {
            state.tools.unshift({ ...payload, ...(updated || {}), id: targetId });
          }
          state.filteredTools = [...state.tools];
          showToast('تم تحديث سعر وبيانات المنتج فورياً وحفظها في الموقع والتطبيق بنجاح ✅', 'success');
        } else {
          // Completely new product: add to both Firestore (app + web)
          const created = await window.ShatiriApi.addTool(payload);
          const newTool = { ...payload, ...(created || {}), id: created?.id || ('new_' + Date.now()) };
          createdNewTool = newTool;
          state.tools.unshift(newTool);
          state.filteredTools = [...state.tools];
          showToast('تمت إضافة المنتج الجديد ونشره فورياً في التطبيق والموقع معاً بنجاح ✅', 'success');
        }

        if (window.ShatiriShare && typeof window.ShatiriShare.triggerRebuild === 'function') {
          window.ShatiriShare.triggerRebuild();
        }

        document.getElementById('adminToolModalBackdrop').classList.remove('open');

        // Direct DOM update for any cards on screen
        if (targetId) {
          document.querySelectorAll(`.flutter-product-card-wrap[data-id="${targetId}"] .tool-price-badge-pill, .product-item-card[data-id="${targetId}"] .product-card-price`).forEach(el => {
            if (el.classList.contains('product-card-price')) {
              el.innerHTML = `${parseFloat(payload.price).toFixed(2)} <small>ر.س</small>`;
            } else {
              el.textContent = `${parseFloat(payload.price).toFixed(2)} ر.س`;
            }
          });
          try {
            const lp = JSON.parse(localStorage.getItem('shatiri_live_prices') || '{}');
            lp[targetId] = payload.price;
            localStorage.setItem('shatiri_live_prices', JSON.stringify(lp));
          } catch (e) {}
        }

        renderAdminTools();
        renderBestSellers();
        renderRecentTools();
        renderHomeCategories();
        applyFiltersAndSort();

        if (createdNewTool) {
          openShareProductModal(createdNewTool);
        }

        // If product modal is open for this tool, update displayed price
        if (state.selectedTool && state.selectedTool.id === targetId) {
          state.selectedTool.price = payload.price;
          const modalPriceEl = document.querySelector('#productModalContent .detail-price, #productModalPrice');
          if (modalPriceEl) {
            modalPriceEl.innerHTML = `${parseFloat(payload.price).toFixed(2)} <span style="font-size:14px;font-weight:400;">ر.س</span>`;
          }
        }
      } catch (err) {
        console.error(err);
        showToast('فشل حفظ المنتج: ' + err.message, 'danger');
      } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = 'حفظ المنتج';
      }
    });
  }

  // Category Modal
  function openCategoryModal(cat = null) {
    editingCatId = cat ? cat.id : null;
    const modal = document.getElementById('adminCatModalBackdrop');
    document.getElementById('catFormName').value = cat ? cat.name : '';
    document.getElementById('catFormImage').value = cat ? cat.image : '';
    document.getElementById('catFormOrder').value = cat ? (cat.order || 1) : 1;
    const catStatus = document.getElementById('catImageUploadStatus');
    if (catStatus) catStatus.textContent = '';
    const catFileInput = document.getElementById('catFormFileInput');
    if (catFileInput) catFileInput.value = '';
    openModal(modal);
  }

  const catDropArea = document.getElementById('catImageDropArea');
  const catFileInput = document.getElementById('catFormFileInput');
  if (catDropArea && catFileInput) {
    catDropArea.addEventListener('click', () => catFileInput.click());
    catFileInput.addEventListener('change', async (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const catStatus = document.getElementById('catImageUploadStatus');
      if (catStatus) {
        catStatus.textContent = 'جارٍ الرفع... ⏳';
        catStatus.style.color = '#01417E';
      }
      try {
        const url = await window.ShatiriApi.uploadImage(file, 'categories');
        document.getElementById('catFormImage').value = url;
        if (catStatus) {
          catStatus.textContent = 'تم الرفع ✅';
          catStatus.style.color = '#10b981';
        }
      } catch (err) {
        if (catStatus) {
          catStatus.textContent = 'فشل الرفع ❌';
          catStatus.style.color = '#ef4444';
        }
      }
    });
  }

  const adminCatForm = document.getElementById('adminCatForm');
  if (adminCatForm) {
    adminCatForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const name = document.getElementById('catFormName').value.trim();
      let image = document.getElementById('catFormImage').value.trim();
      const fileInput = document.getElementById('catFormFileInput');
      if (fileInput && fileInput.files && fileInput.files[0] && (!image || image.startsWith('blob:'))) {
        try {
          image = await window.ShatiriApi.uploadImage(fileInput.files[0], 'categories');
          document.getElementById('catFormImage').value = image;
        } catch (err) {
          console.error(err);
        }
      }
      if (!image) image = 'assets/images/tools.png';
      const order = parseInt(document.getElementById('catFormOrder').value || 1, 10);

      try {
        if (editingCatId) {
          await window.ShatiriApi.updateCategory(editingCatId, { name, image, order });
          const idx = state.categories.findIndex(c => c.id === editingCatId);
          if (idx > -1) state.categories[idx] = { ...state.categories[idx], name, image, order };
          showToast('تم تحديث القسم بنجاح', 'success');
        } else {
          const created = await window.ShatiriApi.addCategory({ name, image, order });
          state.categories.push(created || { id: 'cat_' + Date.now(), name, image, order });
          showToast('تمت إضافة القسم بنجاح', 'success');
        }

        document.getElementById('adminCatModalBackdrop').classList.remove('open');
        renderAdminCategories();
        renderHomeCategories();
        renderCatalogCategories();
      } catch (err) {
        showToast('فشل حفظ القسم: ' + err.message, 'danger');
      }
    });
  }

  // ==========================================
  // COMPANY MODAL (ADD)
  // ==========================================
  function openCompanyModal() {
    const modal = document.getElementById('adminCompanyModalBackdrop');
    if (!modal) return;
    document.getElementById('companyFormName').value = '';
    document.getElementById('companyFormImage').value = '';
    document.getElementById('companyFormOrder').value = 1;
    const compStatus = document.getElementById('companyImageUploadStatus');
    if (compStatus) compStatus.textContent = '';
    const compFileInput = document.getElementById('companyFormFileInput');
    if (compFileInput) compFileInput.value = '';
    openModal(modal);
  }

  const compDropArea = document.getElementById('companyImageDropArea');
  const compFileInput = document.getElementById('companyFormFileInput');
  if (compDropArea && compFileInput) {
    compDropArea.addEventListener('click', () => compFileInput.click());
    compFileInput.addEventListener('change', async (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const compStatus = document.getElementById('companyImageUploadStatus');
      if (compStatus) {
        compStatus.textContent = 'جارٍ الرفع... ⏳';
        compStatus.style.color = '#01417E';
      }
      try {
        const url = await window.ShatiriApi.uploadImage(file, 'companies');
        document.getElementById('companyFormImage').value = url;
        if (compStatus) {
          compStatus.textContent = 'تم الرفع ✅';
          compStatus.style.color = '#10b981';
        }
      } catch (err) {
        if (compStatus) {
          compStatus.textContent = 'فشل الرفع ❌';
          compStatus.style.color = '#ef4444';
        }
      }
    });
  }

  const adminCompanyForm = document.getElementById('adminCompanyForm');
  if (adminCompanyForm) {
    adminCompanyForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const submitBtn = adminCompanyForm.querySelector('button[type="submit"]');
      submitBtn.disabled = true;
      submitBtn.textContent = 'جارٍ الحفظ…';

      const name = document.getElementById('companyFormName').value.trim();
      let image = document.getElementById('companyFormImage').value.trim();
      const fileInput = document.getElementById('companyFormFileInput');
      if (fileInput && fileInput.files && fileInput.files[0] && (!image || image.startsWith('blob:'))) {
        try {
          image = await window.ShatiriApi.uploadImage(fileInput.files[0], 'companies');
          document.getElementById('companyFormImage').value = image;
        } catch (err) {
          console.error(err);
        }
      }
      if (!image) image = 'assets/images/logo.png';
      const order = parseInt(document.getElementById('companyFormOrder').value || 1, 10);

      try {
        const created = await window.ShatiriApi.addCompany({ name, image, order });
        state.companies.push(created || { id: 'comp_' + Date.now(), name, image, order });
        showToast('تمت إضافة الشركة بنجاح', 'success');

        document.getElementById('adminCompanyModalBackdrop').classList.remove('open');
        renderAdminCompanies();
        renderHomeCompanies();
        populateCompanyDropdown();
      } catch (err) {
        showToast('فشل حفظ الشركة: ' + err.message, 'danger');
      } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = 'حفظ الشركة في النظام';
      }
    });
  }

  // ==========================================
  // POST / OFFER MODAL (ADD)
  // ==========================================
  function openPostModal() {
    const modal = document.getElementById('adminPostModalBackdrop');
    if (!modal) return;
    document.getElementById('postFormDescription').value = '';
    document.getElementById('postFormImageUrl').value = '';
    const postStatus = document.getElementById('postImageUploadStatus');
    if (postStatus) postStatus.textContent = '';
    const postFileInput = document.getElementById('postFormFileInput');
    if (postFileInput) postFileInput.value = '';

    // Populate Category Dropdown for Post
    const catSelect = document.getElementById('postFormCategory');
    if (catSelect) {
      catSelect.innerHTML = '<option value="">-- بدون قسم محدد (عرض عام) --</option>' +
        state.categories.map(c => `
          <option value="${escapeHtml(c.id)}" data-name="${escapeHtml(c.name)}" data-image="${escapeHtml(c.image || '')}">
            ${escapeHtml(c.name)}
          </option>
        `).join('');
    }

    openModal(modal);
  }

  const postDropArea = document.getElementById('postImageDropArea');
  const postFileInput = document.getElementById('postFormFileInput');
  if (postDropArea && postFileInput) {
    postDropArea.addEventListener('click', () => postFileInput.click());
    postFileInput.addEventListener('change', async (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const postStatus = document.getElementById('postImageUploadStatus');
      if (postStatus) {
        postStatus.textContent = 'جارٍ الرفع... ⏳';
        postStatus.style.color = '#01417E';
      }
      try {
        const url = await window.ShatiriApi.uploadImage(file, 'posts');
        document.getElementById('postFormImageUrl').value = url;
        if (postStatus) {
          postStatus.textContent = 'تم الرفع ✅';
          postStatus.style.color = '#10b981';
        }
      } catch (err) {
        if (postStatus) {
          postStatus.textContent = 'فشل الرفع ❌';
          postStatus.style.color = '#ef4444';
        }
      }
    });
  }

  const adminPostForm = document.getElementById('adminPostForm');
  if (adminPostForm) {
    adminPostForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const submitBtn = adminPostForm.querySelector('button[type="submit"]');
      submitBtn.disabled = true;
      submitBtn.textContent = 'جارٍ النشر…';

      const description = document.getElementById('postFormDescription').value.trim();
      let imageUrl = document.getElementById('postFormImageUrl').value.trim();
      const fileInput = document.getElementById('postFormFileInput');
      if (fileInput && fileInput.files && fileInput.files[0] && (!imageUrl || imageUrl.startsWith('blob:'))) {
        try {
          imageUrl = await window.ShatiriApi.uploadImage(fileInput.files[0], 'posts');
          document.getElementById('postFormImageUrl').value = imageUrl;
        } catch (err) {
          console.error(err);
        }
      }
      if (!imageUrl) imageUrl = 'assets/images/home_slide1.jpeg';

      const catSelect = document.getElementById('postFormCategory');
      const selectedOption = catSelect ? catSelect.options[catSelect.selectedIndex] : null;
      const category = (selectedOption && selectedOption.value) ? {
        id: selectedOption.value,
        name: selectedOption.getAttribute('data-name') || 'عرض خاص',
        image: selectedOption.getAttribute('data-image') || ''
      } : { id: '', name: 'عرض خاص', image: '' };

      try {
        const created = await window.ShatiriApi.addPost({ description, imageUrl, category });
        state.posts.unshift(created || { id: 'post_' + Date.now(), description, imageUrl, category, timestamp: new Date().toISOString() });
        showToast('تم نشر العرض بنجاح في التطبيق والموقع', 'success');

        document.getElementById('adminPostModalBackdrop').classList.remove('open');
        renderAdminPosts();
        renderHomePosts();
      } catch (err) {
        showToast('فشل نشر العرض: ' + err.message, 'danger');
      } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = 'نشر العرض في المتجر والتطبيق';
      }
    });
  }

  // ==========================================
  // SLIDER MODAL (ADD / EDIT)
  // ==========================================
  function openSlideModal(slide = null) {
    editingSlideId = slide ? slide.id : null;
    const modal = document.getElementById('adminSlideModalBackdrop');
    if (!modal) return;

    const titleEl = document.getElementById('adminSlideModalTitle');
    if (titleEl) {
      titleEl.textContent = slide ? 'تعديل شريحة العرض' : 'إضافة شريحة عرض جديدة (سلايدر)';
    }

    document.getElementById('slideFormId').value = slide ? slide.id : '';
    document.getElementById('slideFormTitle').value = slide ? (slide.title || '') : '';
    document.getElementById('slideFormDescription').value = slide ? (slide.description || '') : '';
    document.getElementById('slideFormImageUrl').value = slide ? (slide.imageUrl || '') : '';
    document.getElementById('slideFormLinkUrl').value = slide ? (slide.linkUrl || '') : '';
    document.getElementById('slideFormButtonText').value = slide ? (slide.buttonText || '') : '';
    document.getElementById('slideFormOrder').value = slide ? (Number(slide.order) || 1) : (state.sliderItems.length + 1);
    document.getElementById('slideFormIsActive').checked = slide ? (slide.isActive !== false) : true;
    document.getElementById('slideFormIsStoreLocation').checked = slide ? !!slide.isStoreLocation : false;

    const statusEl = document.getElementById('slideImageUploadStatus');
    if (statusEl) statusEl.textContent = '';
    const fileInput = document.getElementById('slideFormFileInput');
    if (fileInput) fileInput.value = '';

    openModal(modal);
  }

  // Google Maps Preset Button Handler
  const btnApplyStoreMapPreset = document.getElementById('btnApplyStoreMapPreset');
  const slideFormIsStoreLocation = document.getElementById('slideFormIsStoreLocation');
  function applyStoreLocationPreset() {
    document.getElementById('slideFormTitle').value = '📍 موقع المحل الرسمي بجدة على خرائط Google';
    document.getElementById('slideFormDescription').value = 'شركة علي الشاطري التجارية - جدة، مخطط الرياض. نسعد بزيارتكم لخدمتكم وتلبية كافة احتياجات المشاريع.';
    document.getElementById('slideFormLinkUrl').value = 'https://maps.app.goo.gl/mnc8YLazq9x212Zs5?g_st=aw';
    document.getElementById('slideFormButtonText').value = 'عرض موقع المحل على الخريطة 📍';
    document.getElementById('slideFormIsStoreLocation').checked = true;
    showToast('تم تعبئة بيانات موقع المحل ورابط خرائط Google بنجاح', 'info');
  }

  if (btnApplyStoreMapPreset) {
    btnApplyStoreMapPreset.addEventListener('click', applyStoreLocationPreset);
  }
  if (slideFormIsStoreLocation) {
    slideFormIsStoreLocation.addEventListener('change', (e) => {
      if (e.target.checked && !document.getElementById('slideFormLinkUrl').value) {
        applyStoreLocationPreset();
      }
    });
  }

  // Slide Image File Upload
  const slideDropArea = document.getElementById('slideImageDropArea');
  const slideFileInput = document.getElementById('slideFormFileInput');
  if (slideDropArea && slideFileInput) {
    slideDropArea.addEventListener('click', () => slideFileInput.click());
    slideFileInput.addEventListener('change', async (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const statusEl = document.getElementById('slideImageUploadStatus');
      if (statusEl) {
        statusEl.textContent = 'جارٍ الرفع... ⏳';
        statusEl.style.color = '#01417E';
      }
      try {
        const url = await window.ShatiriApi.uploadImage(file, 'slides');
        document.getElementById('slideFormImageUrl').value = url;
        if (statusEl) {
          statusEl.textContent = 'تم الرفع ✅';
          statusEl.style.color = '#10b981';
        }
      } catch (err) {
        if (statusEl) {
          statusEl.textContent = 'فشل الرفع ❌';
          statusEl.style.color = '#ef4444';
        }
      }
    });
  }

  // Slide Form Submit
  const adminSlideForm = document.getElementById('adminSlideForm');
  if (adminSlideForm) {
    adminSlideForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const submitBtn = adminSlideForm.querySelector('button[type="submit"]');
      submitBtn.disabled = true;
      submitBtn.textContent = 'جارٍ الحفظ…';

      const title = document.getElementById('slideFormTitle').value.trim();
      const description = document.getElementById('slideFormDescription').value.trim();
      let imageUrl = document.getElementById('slideFormImageUrl').value.trim();
      const linkUrl = document.getElementById('slideFormLinkUrl').value.trim();
      const buttonText = document.getElementById('slideFormButtonText').value.trim();
      const order = parseInt(document.getElementById('slideFormOrder').value || 1, 10);
      const isActive = document.getElementById('slideFormIsActive').checked;
      const isStoreLocation = document.getElementById('slideFormIsStoreLocation').checked;

      const fileInput = document.getElementById('slideFormFileInput');
      if (fileInput && fileInput.files && fileInput.files[0] && (!imageUrl || imageUrl.startsWith('blob:'))) {
        try {
          imageUrl = await window.ShatiriApi.uploadImage(fileInput.files[0], 'slides');
          document.getElementById('slideFormImageUrl').value = imageUrl;
        } catch (err) {
          console.error(err);
        }
      }
      if (!imageUrl) imageUrl = '/assets/images/home_slide1.jpeg';

      const slideData = {
        title,
        description,
        imageUrl,
        linkUrl,
        buttonText,
        order,
        isActive,
        isStoreLocation
      };

      try {
        if (editingSlideId) {
          await window.ShatiriApi.updateSliderItem(editingSlideId, slideData);
          const idx = state.sliderItems.findIndex(s => s.id === editingSlideId);
          if (idx > -1) {
            state.sliderItems[idx] = { ...state.sliderItems[idx], ...slideData };
          }
          showToast('تم تحديث شريحة العرض بنجاح', 'success');
        } else {
          const created = await window.ShatiriApi.addSliderItem(slideData);
          state.sliderItems.push(created || { id: 'slide_' + Date.now(), ...slideData });
          showToast('تمت إضافة شريحة العرض بنجاح', 'success');
        }

        closeModal('adminSlideModalBackdrop');
        renderAdminSlides();
        renderHomeImageSlider();
      } catch (err) {
        showToast('فشل حفظ الشريحة: ' + err.message, 'danger');
      } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = '💾 حفظ الشريحة في النظام';
      }
    });
  }

  // Interval Selector Change Listener
  const adminSliderIntervalSelect = document.getElementById('adminSliderSpeedSelect') || document.getElementById('adminSliderIntervalSelect');
  if (adminSliderIntervalSelect) {
    adminSliderIntervalSelect.addEventListener('change', (e) => {
      const val = e.target.value;
      localStorage.setItem('shatiri_slider_interval', val);
      renderHomeImageSlider();
      showToast('تم ضبط سرعة تقليب الصور في الموقع بنجاح', 'success');
    });
  }

  // Button to open Add Slide Modal
  const btnOpenAddSlideModal = document.getElementById('adminAddSlideBtn') || document.getElementById('btnOpenAddSlideModal');
  if (btnOpenAddSlideModal) {
    btnOpenAddSlideModal.addEventListener('click', () => openSlideModal(null));
  }

  // ==========================================
  // ORDER ACTION MODAL (CONFIRM / DELIVER & WHATSAPP)
  // Requirement 2: Full order details, items, quantities, WhatsApp share & customer alerts
  // ==========================================
  function openOrderActionModal(order) {
    activeOrderForAction = order;
    const modal = document.getElementById('adminOrderModalBackdrop');
    document.getElementById('orderActionTitle').textContent = `إدارة الطلب #${order.id ? order.id.substring(0, 8) : ''}`;
    document.getElementById('orderActionCustomer').textContent = `${order.customerName || 'عميل'} - ${order.customerPhone || order.customerLocation || 'بدون هاتف'}`;
    document.getElementById('orderActionStatusSelect').value = order.status || 'pending';
    document.getElementById('orderActionNote').value = order.confirmationNote || '';
    document.getElementById('orderActionReason').value = order.reasonForRejection || '';

    // Populate Order Items & Quantities List
    const itemsList = document.getElementById('orderActionItemsList');
    if (itemsList) {
      const items = Array.isArray(order.items) ? order.items : [];
      if (items.length === 0) {
        itemsList.innerHTML = '<div style="color: var(--text-muted); text-align: center;">لا توجد تفاصيل أصناف مخزنة لهذا الطلب</div>';
      } else {
        itemsList.innerHTML = `
          <div style="font-weight: 700; margin-bottom: 6px; color: var(--primary);">الأصناف المطلوبة (${items.length}):</div>
          ${items.map((it, idx) => {
            const itemName = it.name || it.productName || it.toolName || 'صنف';
            const colorLabel = Array.isArray(it.selectedColors) && it.selectedColors.length > 0
              ? it.selectedColors.join('، ')
              : (typeof it.selectedColor === 'string' ? it.selectedColor : (it.selectedColor && it.selectedColor.colorName ? it.selectedColor.colorName : ''));
            return `
            <div style="display: flex; justify-content: space-between; border-bottom: 1px dashed #cbd5e1; padding: 4px 0;">
              <span>${idx + 1}. ${escapeHtml(itemName)}${colorLabel ? ` (${escapeHtml(colorLabel)})` : ''}</span>
              <span style="font-weight: 600;">× ${it.quantity || 1} — ${((Number(it.price) || 0) * (Number(it.quantity) || 1)).toFixed(2)} ر.س</span>
            </div>
          `;
          }).join('')}
          <div style="margin-top: 6px; text-align: left; font-weight: 800; color: #16a34a;">
            الإجمالي: ${Number(order.total ?? order.totalPrice ?? 0).toFixed(2)} ر.س
          </div>
        `;
      }
    }

    openModal(modal);
  }

  // Admin WhatsApp Action Buttons
  const btnShareOrderToAdminWhatsapp = document.getElementById('btnShareOrderToAdminWhatsapp');
  if (btnShareOrderToAdminWhatsapp) {
    btnShareOrderToAdminWhatsapp.addEventListener('click', () => {
      if (!activeOrderForAction) return;
      const order = activeOrderForAction;
      const recipient = window.ShatiriApi.getAdminWhatsappNumber();
      const items = Array.isArray(order.items) ? order.items : [];
      const itemsText = items.map((it, i) => `${i + 1}. ${it.name || it.toolName || 'صنف'} (كمية: ${it.quantity || 1}) - ${((Number(it.price)||0)*(Number(it.quantity)||1)).toFixed(2)} ر.س`).join('\n');

      const msg = `*طلب جديد - شركة علي الشاطري التجارية*
رقم الطلب: #${order.id ? order.id.substring(0, 8) : ''}
العميل: ${order.customerName || 'غير محدد'}
الجوال: ${order.customerPhone || 'غير محدد'}
العنوان: ${order.address || order.city || 'غير محدد'}
طريقة الدفع: ${order.paymentMethod || 'الدفع عند الاستلام'}
الحالة: ${order.status || 'pending'}

*الأصناف المطلوبة:*
${itemsText || 'لا توجد أصناف'}

*الإجمالي:* ${Number(order.totalPrice || 0).toFixed(2)} ر.س
*الملاحظات:* ${order.notes || order.customerNotes || 'لا توجد ملاحظات'}`;

      let cleanPhone = recipient.replace(/[^0-9]/g, '');
      if (cleanPhone.startsWith('05')) cleanPhone = '966' + cleanPhone.substring(1);
      else if (cleanPhone.startsWith('5')) cleanPhone = '966' + cleanPhone;

      window.open(`https://wa.me/${cleanPhone}?text=${encodeURIComponent(msg)}`, '_blank');
    });
  }

  const btnSendStatusToCustomerWhatsapp = document.getElementById('btnSendStatusToCustomerWhatsapp');
  if (btnSendStatusToCustomerWhatsapp) {
    btnSendStatusToCustomerWhatsapp.addEventListener('click', () => {
      if (!activeOrderForAction) return;
      const order = activeOrderForAction;
      const custPhone = (order.customerPhone || '').replace(/[^0-9]/g, '');
      if (!custPhone) {
        showToast('لا يتوفر رقم هاتف مسجل لهذا العميل', 'danger');
        return;
      }
      let cleanPhone = custPhone;
      if (cleanPhone.startsWith('05')) cleanPhone = '966' + cleanPhone.substring(1);
      else if (cleanPhone.startsWith('5')) cleanPhone = '966' + cleanPhone;

      const currentStatus = document.getElementById('orderActionStatusSelect').value;
      const statusLabels = {
        'pending': 'قيد الانتظار والمراجعة ⏳',
        'confirmed': 'تم تأكيد طلبك وجارٍ التجهيز للشحن ✅',
        'delivered': 'تم التوصيل بنجاح 🚚',
        'cancelled': 'تم إلغاء الطلب ❌'
      };
      const note = document.getElementById('orderActionNote').value.trim() || order.confirmationNote || '';
      const reason = document.getElementById('orderActionReason').value.trim() || order.reasonForRejection || '';

      const msg = `مرحباً ${order.customerName || 'عميلنا العزيز'}،
بخصوص طلبك رقم #${order.id ? order.id.substring(0, 8) : ''} من شركة علي الشاطري التجارية:

*حالة الطلب:* ${statusLabels[currentStatus] || currentStatus}
${note ? `*ملاحظة الإدارة:* ${note}\n` : ''}${reason ? `*سبب الإلغاء:* ${reason}\n` : ''}
نسعد دائماً بخدمتكم وتوريد كافة مستلزماتكم!`;

      window.open(`https://wa.me/${cleanPhone}?text=${encodeURIComponent(msg)}`, '_blank');
    });
  }

  // Admin WhatsApp Recipient Input & Save
  const adminWhatsappRecipientInput = document.getElementById('adminWhatsappRecipientInput');
  const btnSaveAdminWhatsappRecipient = document.getElementById('btnSaveAdminWhatsappRecipient');
  if (adminWhatsappRecipientInput) {
    adminWhatsappRecipientInput.value = window.ShatiriApi.getAdminWhatsappNumber();
  }
  if (btnSaveAdminWhatsappRecipient && adminWhatsappRecipientInput) {
    btnSaveAdminWhatsappRecipient.addEventListener('click', () => {
      const val = adminWhatsappRecipientInput.value.trim();
      if (!val) {
        showToast('يرجى إدخال رقم واتساب صحيح', 'danger');
        return;
      }
      window.ShatiriApi.setAdminWhatsappNumber(val);
      showToast('تم حفظ رقم واتساب الإدارة المعتمد بنجاح', 'success');
    });
  }

  // Instant Share Proxy Configuration & Product Share Modal
  function refreshShareProxyUI() {
    const input = document.getElementById('adminShareProxyInput');
    const badge = document.getElementById('adminShareProxyStatus');
    const proxy = (window.ShatiriShare && window.ShatiriShare.getProxyBaseUrl()) || '';
    if (input && !input.value && proxy) {
      input.value = proxy;
    }
    if (badge) {
      if (proxy) {
        badge.textContent = 'مُفعّل ✅';
        badge.style.background = '#dcfce7';
        badge.style.color = '#15803d';
      } else {
        badge.textContent = 'غير مضبوط';
        badge.style.background = '#fef3c7';
        badge.style.color = '#b45309';
      }
    }
  }
  refreshShareProxyUI();

  const saveAdminShareProxyBtn = document.getElementById('saveAdminShareProxyBtn');
  const adminShareProxyInput = document.getElementById('adminShareProxyInput');
  if (saveAdminShareProxyBtn && adminShareProxyInput && window.ShatiriShare) {
    saveAdminShareProxyBtn.addEventListener('click', () => {
      const raw = adminShareProxyInput.value.trim();
      if (raw && !/^https?:\/\/.+/i.test(raw)) {
        showToast('يرجى إدخال رابط صحيح يبدأ بـ https://', 'danger');
        return;
      }
      window.ShatiriShare.setProxyBaseUrl(raw);
      refreshShareProxyUI();
      showToast(raw ? 'تم حفظ رابط وسيط المشاركة الفورية بنجاح ✅' : 'تم مسح رابط الوسيط', 'success');
    });
  }

  function openShareProductModal(tool) {
    if (!tool || !tool.id) return;
    const modal = document.getElementById('shareProductModalBackdrop');
    if (!modal) return;

    const shareUrl = window.ShatiriShare
      ? window.ShatiriShare.getCanonicalToolUrl(tool.id)
      : `https://alshatri.online/tool/${encodeURIComponent(tool.id)}/`;
    const price = parseFloat(tool.price || 0).toFixed(2);
    const rawImg = (tool.images && tool.images.length > 0 && tool.images[0]) ? String(tool.images[0]).trim() : '';
    const imgUrl = !rawImg
      ? '/assets/images/logo.png'
      : (/^https?:\/\//i.test(rawImg) || rawImg.startsWith('/') ? rawImg : '/' + rawImg);

    const imgEl = document.getElementById('shareModalImg');
    const nameEl = document.getElementById('shareModalName');
    const priceEl = document.getElementById('shareModalPrice');
    const urlInput = document.getElementById('shareModalUrlInput');
    const hintEl = document.getElementById('shareModalProxyHint');
    const waBtn = document.getElementById('shareModalWhatsappBtn');
    const copyBtn = document.getElementById('shareModalCopyBtn');
    const nativeBtn = document.getElementById('shareModalNativeBtn');

    if (imgEl) {
      imgEl.src = imgUrl;
      imgEl.onerror = function () { this.src = '/assets/images/logo.png'; };
    }
    if (nameEl) nameEl.textContent = tool.name || 'منتج من الشاطري';
    if (priceEl) priceEl.textContent = `${price} ر.س`;
    if (urlInput) urlInput.value = shareUrl;
    if (hintEl) hintEl.style.display = 'none';

    const shareText = `${tool.name || 'منتج'} - السعر: ${price} ر.س\nشركة علي الشاطري التجارية لمواد البناء\n${shareUrl}`;
    if (waBtn) {
      waBtn.href = `https://wa.me/?text=${encodeURIComponent(shareText)}`;
    }
    if (copyBtn) {
      copyBtn.onclick = () => {
        if (navigator.clipboard && navigator.clipboard.writeText) {
          navigator.clipboard.writeText(shareUrl).then(() => {
            showToast('تم نسخ رابط المشاركة ✅ الصقه الآن في واتساب', 'success');
          }).catch(() => {
            if (urlInput) { urlInput.select(); document.execCommand('copy'); }
            showToast('تم نسخ رابط المشاركة ✅', 'success');
          });
        } else if (urlInput) {
          urlInput.select();
          document.execCommand('copy');
          showToast('تم نسخ رابط المشاركة ✅', 'success');
        }
      };
    }
    if (nativeBtn) {
      if (navigator.share) {
        nativeBtn.style.display = 'inline-flex';
        nativeBtn.onclick = () => {
          navigator.share({
            title: `${tool.name || 'منتج'} | ${price} ر.س`,
            text: `${tool.name || 'منتج'} - السعر: ${price} ر.س من شركة علي الشاطري التجارية`,
            url: shareUrl
          }).catch(() => {});
        };
      } else {
        nativeBtn.style.display = 'none';
      }
    }

    openModal(modal);
  }

  const adminOrderActionForm = document.getElementById('adminOrderActionForm');
  if (adminOrderActionForm) {
    adminOrderActionForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      if (!activeOrderForAction) return;

      const newStatus = document.getElementById('orderActionStatusSelect').value;
      const note = document.getElementById('orderActionNote').value.trim();
      const reason = document.getElementById('orderActionReason').value.trim();

      try {
        await window.ShatiriApi.updateOrderStatus(activeOrderForAction.id, newStatus, note, reason);
        activeOrderForAction.status = newStatus;
        activeOrderForAction.confirmationNote = note;
        activeOrderForAction.reasonForRejection = reason;

        showToast('تم تحديث حالة الطلب بنجاح', 'success');
        closeModal('adminOrderModalBackdrop');
        renderAdminOrders();

        // Notify customer Flutter app about order status update
        try {
          const tok = await window.ShatiriApi.getAuthToken();
          fetch(NOTIFY_BACKEND_URL(), {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              ...(tok ? { Authorization: `Bearer ${tok}` } : {})
            },
            body: JSON.stringify({
              mode: 'status_update',
              orderId: activeOrderForAction.id,
              userId: activeOrderForAction.userId || '',
              status: newStatus,
              confirmationNote: note,
              reasonForRejection: reason
            })
          }).catch(() => {});
        } catch (_) {}
      } catch (err) {
        showToast('فشل تحديث حالة الطلب', 'danger');
      }
    });
  }

  // Checkout Form (From Cart)
  const checkoutForm = document.getElementById('checkoutForm');
  let isSubmittingOrder = false;
  if (checkoutForm) {
    checkoutForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      if (isSubmittingOrder) return;
      const name = document.getElementById('custName').value.trim();
      const phone = document.getElementById('custPhone').value.trim();
      const address = document.getElementById('custAddress').value.trim();
      const notes = document.getElementById('custNotes').value.trim();
      const paymentMethod = document.getElementById('paymentMethod').value;

      if (!name || !phone) {
        showToast('يرجى إدخال الاسم ورقم الجوال', 'danger');
        return;
      }

      localStorage.setItem('shatiri_customer_phone', phone);
      const customerInfo = { name, phone, address, notes, paymentMethod };
      const submitBtn = checkoutForm.querySelector('button[type="submit"]');
      isSubmittingOrder = true;
      submitBtn.disabled = true;
      submitBtn.textContent = 'جارٍ إرسال الطلب…';

      try {
        const orderData = window.ShatiriCart.prepareFirestoreOrderData(customerInfo);
        const waUrl = window.ShatiriCart.generateWhatsAppUrl({
          ...customerInfo,
          itemsSnapshot: window.ShatiriCart.getItems().slice(),
          totalSnapshot: window.ShatiriCart.getGrandTotal()
        });
        const savedOrder = await window.ShatiriApi.submitOrder(orderData);
        if (!savedOrder || !savedOrder.id) {
          throw new Error('لم يتم استلام تأكيد حفظ الطلب من قاعدة البيانات');
        }
        const finalWaUrl = window.ShatiriCart.generateWhatsAppUrl({
          ...customerInfo,
          itemsSnapshot: orderData.items.map(it => ({
            name: it.name,
            quantity: it.quantity,
            price: it.price,
            selectedSubTool: it.selectedSubToolName || '',
            selectedColor: it.selectedColor || ''
          })),
          totalSnapshot: orderData.total
        }, savedOrder.id) || waUrl;

        // 1. Trigger instant Push + Telegram Notification to store owner (awaited with short timeout + keepalive)
        try {
          const notifyBase = (window.ShatiriShare && window.ShatiriShare.getProxyBaseUrl()) || 'https://shatiri-share.vercel.app';
          const controller = typeof AbortController !== 'undefined' ? new AbortController() : null;
          const timer = controller ? setTimeout(() => controller.abort(), 2500) : null;
          await fetch(`${notifyBase}/api/notify-order`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            keepalive: true,
            signal: controller ? controller.signal : undefined,
            body: JSON.stringify({
              mode: 'new_order',
              orderId: savedOrder.id,
              customerName: customerInfo.name,
              customerPhone: customerInfo.phone,
              customerLocation: customerInfo.address,
              total: orderData.total,
              items: orderData.items
            })
          }).catch(() => {});
          if (timer) clearTimeout(timer);
        } catch (_) {}

        window.ShatiriCart.clearCart();
        document.getElementById('checkoutModalBackdrop').classList.remove('open');
        showToast('تم إرسال طلبك بنجاح وحفظه في النظام! جارٍ فتح واتساب المتجر…', 'success');

        renderCartPage();

        // 2. Open WhatsApp immediately with full order details for the store owner
        const opened = window.open(finalWaUrl, '_blank');
        if (!opened) {
          setTimeout(() => {
            if (confirm('تم حفظ طلبك بنجاح ✅ اضغط موافق لإرسال تفاصيل الطلب فوراً عبر واتساب المتجر:')) {
              window.location.href = finalWaUrl;
            }
          }, 200);
        }
      } catch (err) {
        console.error('Order submission error:', err);
        showToast('تعذر حفظ الطلب في النظام: ' + (err.message || 'يرجى التحقق من الاتصال والمحاولة مرة أخرى'), 'danger');
      } finally {
        isSubmittingOrder = false;
        submitBtn.disabled = false;
        submitBtn.textContent = 'تأكيد وإرسال الطلب';
      }
    });
  }

  // ==========================================
  // EVENT LISTENERS & MODAL CLOSES
  // ==========================================
  function setupEventListeners() {
    let debounce;

    // Header Search -> Navigates to Dedicated Standalone Search Page (/search?q=...)
    const headerSearch = document.getElementById('headerSearchInput');
    const headerSearchBtn = document.getElementById('headerSearchSubmitBtn');
    if (headerSearch) {
      headerSearch.addEventListener('keydown', (e) => {
        if (e.key === 'Enter') {
          e.preventDefault();
          const val = headerSearch.value.trim();
          openSearchPage(val, true);
        }
      });
      headerSearch.addEventListener('input', (e) => {
        clearTimeout(debounce);
        const val = e.target.value.trim();
        debounce = setTimeout(() => {
          if (val.length >= 2 || state.currentView === 'search') {
            openSearchPage(val, state.currentView !== 'search');
          }
        }, 320);
      });
    }
    if (headerSearchBtn) {
      headerSearchBtn.addEventListener('click', (e) => {
        e.preventDefault();
        const val = headerSearch ? headerSearch.value.trim() : '';
        openSearchPage(val, true);
      });
    }

    // Dedicated Standalone Search Page Controls
    const dedicatedInput = document.getElementById('dedicatedSearchInput');
    const dedicatedBtn = document.getElementById('dedicatedSearchBtn');
    const dedicatedClear = document.getElementById('dedicatedSearchClearBtn');
    const searchResetBtn = document.getElementById('searchResetBtn');
    const searchHomeLink = document.getElementById('searchBackHomeLink');

    if (dedicatedInput) {
      dedicatedInput.addEventListener('keydown', (e) => {
        if (e.key === 'Enter') {
          e.preventDefault();
          openSearchPage(dedicatedInput.value.trim(), true);
        }
      });
      dedicatedInput.addEventListener('input', (e) => {
        clearTimeout(debounce);
        const val = e.target.value.trim();
        if (dedicatedClear) dedicatedClear.style.display = val.length > 0 ? 'block' : 'none';
        debounce = setTimeout(() => {
          openSearchPage(val, false);
        }, 300);
      });
    }
    if (dedicatedBtn) {
      dedicatedBtn.addEventListener('click', (e) => {
        e.preventDefault();
        const val = dedicatedInput ? dedicatedInput.value.trim() : '';
        openSearchPage(val, true);
      });
    }
    if (dedicatedClear) {
      dedicatedClear.addEventListener('click', () => {
        if (dedicatedInput) dedicatedInput.value = '';
        if (headerSearch) headerSearch.value = '';
        dedicatedClear.style.display = 'none';
        openSearchPage('', false);
      });
    }
    if (searchResetBtn) {
      searchResetBtn.addEventListener('click', () => {
        if (dedicatedInput) dedicatedInput.value = '';
        if (headerSearch) headerSearch.value = '';
        openSearchPage('', true);
      });
    }
    if (searchHomeLink) {
      searchHomeLink.addEventListener('click', (e) => {
        e.preventDefault();
        switchView('home', true);
      });
    }

    // Dedicated Company Page Breadcrumbs Navigation
    const compHomeLink = document.getElementById('companyBackHomeLink');
    const compCatLink = document.getElementById('companyBackCategoriesLink');
    if (compHomeLink) {
      compHomeLink.addEventListener('click', (e) => {
        e.preventDefault();
        switchView('home', true);
      });
    }
    if (compCatLink) {
      compCatLink.addEventListener('click', (e) => {
        e.preventDefault();
        switchView('categories', true);
      });
    }

    // Preserve scroll position when clicking a product card from search or company pages
    document.addEventListener('click', (e) => {
      const cardLink = e.target.closest('.tool-card-link');
      if (cardLink) {
        try {
          const key = 'shatiri_scroll_' + window.location.pathname + window.location.search;
          sessionStorage.setItem(key, window.scrollY.toString());
        } catch (err) {}
      }
    });

    // Search in Catalog (when browsing inside Categories view)
    const searchInput = document.getElementById('catalogSearchInput');
    if (searchInput) {
      searchInput.addEventListener('input', (e) => {
        clearTimeout(debounce);
        debounce = setTimeout(() => {
          state.searchQuery = e.target.value;
          applyFiltersAndSort();
        }, 250);
      });
    }

    // Sort in Catalog
    const sortSelect = document.getElementById('catalogSortSelect');
    if (sortSelect) {
      sortSelect.addEventListener('change', (e) => {
        state.sortBy = e.target.value;
        applyFiltersAndSort();
      });
    }

    // Company Filter in Catalog
    const compFilter = document.getElementById('catalogCompanyFilter');
    if (compFilter) {
      compFilter.addEventListener('change', (e) => {
        state.selectedCompany = e.target.value;
        applyFiltersAndSort();
      });
    }

    // Header Cart Button -> Open Cart View
    const headerCartBtn = document.getElementById('headerCartBtn');
    if (headerCartBtn) {
      headerCartBtn.addEventListener('click', () => {
        switchView('cart');
      });
    }

    // Cart Checkout Button -> Open Modal
    const cartPageCheckoutBtn = document.getElementById('cartPageCheckoutBtn');
    if (cartPageCheckoutBtn) {
      cartPageCheckoutBtn.addEventListener('click', () => {
        openModal('checkoutModalBackdrop');
      });
    }

    // Cart WhatsApp Direct Button
    const cartPageWhatsAppBtn = document.getElementById('cartPageWhatsAppBtn');
    if (cartPageWhatsAppBtn) {
      cartPageWhatsAppBtn.addEventListener('click', () => {
        const phone = localStorage.getItem('shatiri_customer_phone') || '';
        const url = window.ShatiriCart.generateWhatsAppUrl({ phone });
        window.open(url, '_blank');
      });
    }

    // Search My Orders Button
    const myOrdersSearchBtn = document.getElementById('myOrdersSearchBtn');
    if (myOrdersSearchBtn) {
      myOrdersSearchBtn.addEventListener('click', () => {
        loadMyOrders();
      });
    }

    // Admin Add New Tool Button
    const adminAddToolBtn = document.getElementById('adminAddToolBtn');
    if (adminAddToolBtn) {
      adminAddToolBtn.addEventListener('click', () => {
        openAddOrEditToolModal(null);
      });
    }

    // Admin Add New Category Button
    const adminAddCatBtn = document.getElementById('adminAddCatBtn');
    if (adminAddCatBtn) {
      adminAddCatBtn.addEventListener('click', () => {
        openCategoryModal(null);
      });
    }

    // Admin Add New Company Button
    const adminAddCompanyBtn = document.getElementById('adminAddCompanyBtn');
    if (adminAddCompanyBtn) {
      adminAddCompanyBtn.addEventListener('click', () => {
        openCompanyModal();
      });
    }

    // Admin Add New Post Button
    const adminAddPostBtn = document.getElementById('adminAddPostBtn');
    if (adminAddPostBtn) {
      adminAddPostBtn.addEventListener('click', () => {
        openPostModal();
      });
    }

    // Copy IBAN Buttons
    document.querySelectorAll('.copy-iban-btn').forEach(btn => {
      btn.addEventListener('click', () => {
        const iban = btn.getAttribute('data-iban');
        navigator.clipboard.writeText(iban).then(() => {
          showToast('تم نسخ رقم الآيبان إلى الحافظة', 'success');
        });
      });
    });

    // Close Modals
    document.querySelectorAll('.modal-close, .modal-backdrop').forEach(closer => {
      closer.addEventListener('click', (e) => {
        if (e.target === closer || e.target.classList.contains('modal-close')) {
          const openModals = document.querySelectorAll('.modal-backdrop.open');
          if (openModals.length > 0) {
            openModals.forEach(m => m.classList.remove('open'));
            if (window.history.state && window.history.state.modalOpen) {
              history.back();
            }
          }
        }
      });
    });

    // Category Breadcrumbs and navigation events
    setupCategoryBreadcrumbs();
  }

  // Toast Helper
  function showToast(message, type = 'info') {
    let container = document.getElementById('toastContainer');
    if (!container) {
      container = document.createElement('div');
      container.id = 'toastContainer';
      container.className = 'toast-container';
      document.body.appendChild(container);
    }

    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    toast.innerHTML = `<span>${escapeHtml(message)}</span>`;
    container.appendChild(toast);

    setTimeout(() => toast.classList.add('show'), 50);
    setTimeout(() => {
      toast.classList.remove('show');
      setTimeout(() => toast.remove(), 300);
    }, 4000);
  }

  function escapeHtml(str) {
    if (typeof str !== 'string') return str || '';
    return str
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#039;');
  }
});

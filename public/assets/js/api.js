/**
 * API layer for Al-Shatiri Store and Unified Admin Dashboard
 * Connects directly to Firebase Firestore & Storage for project: building-equipment
 */

(function () {
  const BASE_URL = window.ShatiriFirebase
    ? window.ShatiriFirebase.restBaseUrl
    : 'https://firestore.googleapis.com/v1/projects/building-equipment/databases/(default)/documents';

  const STORAGE_BUCKET = window.ShatiriFirebase && window.ShatiriFirebase.config
    ? window.ShatiriFirebase.config.storageBucket
    : 'building-equipment.firebasestorage.app';

  const API_KEY = window.ShatiriFirebase && window.ShatiriFirebase.config
    ? window.ShatiriFirebase.config.apiKey
    : 'AIzaSyAZgVsbZfRi0Kp6TENLAj_iQiVegBpTiKE';

  // ==========================================
  // FIREBASE AUTHENTICATION (Admin Email/Password + Anonymous fallback)
  // Admin account has Firestore write permissions
  // ==========================================
  let cachedIdToken = null;
  let tokenExpiresAt = 0;

  // Admin credentials for Firestore write access
  const ADMIN_EMAIL = 'admin@shatiri.sa';
  const ADMIN_PASS  = 'shatiri2026';

  async function getAuthToken(forceRefresh = false) {
    // Return cached token if valid for at least 3 more minutes
    if (!forceRefresh && cachedIdToken && Date.now() < (tokenExpiresAt - 180000)) {
      return cachedIdToken;
    }

    // 1. Try Email/Password Sign-In (admin account with write permissions)
    try {
      const url = `https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${API_KEY}`;
      const res = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: ADMIN_EMAIL, password: ADMIN_PASS, returnSecureToken: true })
      });
      if (res.ok) {
        const data = await res.json();
        if (data.idToken) {
          cachedIdToken = data.idToken;
          const expiresInSec = parseInt(data.expiresIn || '3600', 10);
          tokenExpiresAt = Date.now() + (expiresInSec * 1000);
          return cachedIdToken;
        }
      }
    } catch (err) {
      console.warn('Admin email sign-in failed, trying anonymous:', err);
    }

    // 2. Fallback: Anonymous Sign-In (read-only)
    try {
      const url = `https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=${API_KEY}`;
      const res = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ returnSecureToken: true })
      });
      if (res.ok) {
        const data = await res.json();
        cachedIdToken = data.idToken;
        const expiresInSec = parseInt(data.expiresIn || '3600', 10);
        tokenExpiresAt = Date.now() + (expiresInSec * 1000);
        return cachedIdToken;
      }
    } catch (err) {
      console.warn('Anonymous auth also failed:', err);
    }

    return null;
  }

  /**
   * Authorized fetch wrapper for Firestore and Firebase Storage
   * Injects Bearer token and retries once on 401/403 permission error
   */
  async function authorizedFetch(url, options = {}) {
    const token = await getAuthToken();
    const headers = new Headers(options.headers || {});

    if (token) {
      headers.set('Authorization', `Bearer ${token}`);
    }

    let response = await fetch(url, { ...options, headers });

    // If 401 or 403, force token refresh and retry once
    if (response.status === 401 || response.status === 403) {
      console.warn(`Encountered ${response.status} from Firebase, refreshing auth token and retrying...`);
      const freshToken = await getAuthToken(true);
      if (freshToken) {
        headers.set('Authorization', `Bearer ${freshToken}`);
        response = await fetch(url, { ...options, headers });
      }
    }

    return response;
  }

  // ==========================================
  // IMAGE COMPRESSION & UPLOAD TO FIREBASE STORAGE
  // ==========================================
  function compressImage(file, maxWidth = 1200, maxHeight = 1200, quality = 0.82) {
    return new Promise((resolve) => {
      // If SVG or small file, don't compress
      if (file.type === 'image/svg+xml' || file.size < 80 * 1024) {
        return resolve(file);
      }

      const reader = new FileReader();
      reader.onload = (e) => {
        const img = new Image();
        img.onload = () => {
          let { width, height } = img;
          if (width > maxWidth || height > maxHeight) {
            if (width / height > maxWidth / maxHeight) {
              height = Math.round((height * maxWidth) / width);
              width = maxWidth;
            } else {
              width = Math.round((width * maxHeight) / height);
              height = maxHeight;
            }
          }

          const canvas = document.createElement('canvas');
          canvas.width = width;
          canvas.height = height;
          const ctx = canvas.getContext('2d');
          ctx.drawImage(img, 0, 0, width, height);

          canvas.toBlob(
            (blob) => {
              if (blob && blob.size < file.size) {
                resolve(blob);
              } else {
                resolve(file);
              }
            },
            'image/jpeg',
            quality
          );
        };
        img.onerror = () => resolve(file);
        img.src = e.target.result;
      };
      reader.onerror = () => resolve(file);
      reader.readAsDataURL(file);
    });
  }

  /**
   * Upload an image file directly to Firebase Storage
   * Returns direct public download URL with permanent token
   */
  async function uploadImage(file, folder = 'images') {
    if (!file) throw new Error('يرجى تحديد ملف صورة صالح');

    const compressedBlob = await compressImage(file);
    const token = await getAuthToken();

    const timestamp = Date.now();
    const cleanName = (file.name || 'image.jpg').replace(/[^a-zA-Z0-9._-]/g, '_');
    const storagePath = `${folder}/${timestamp}_${cleanName}`;
    const encodedPath = encodeURIComponent(storagePath);

    const uploadUrl = `https://firebasestorage.googleapis.com/v0/b/${STORAGE_BUCKET}/o?uploadType=media&name=${encodedPath}`;
    const headers = {
      'Content-Type': compressedBlob.type || 'image/jpeg'
    };
    if (token) {
      headers['Authorization'] = `Bearer ${token}`;
    }

    const res = await authorizedFetch(uploadUrl, {
      method: 'POST',
      headers,
      body: compressedBlob
    });

    if (!res.ok) {
      const errText = await res.text();
      throw new Error(`فشل رفع الصورة للتخزين: ${errText}`);
    }

    const data = await res.json();
    const downloadToken = data.downloadTokens || '';
    const publicUrl = `https://firebasestorage.googleapis.com/v0/b/${STORAGE_BUCKET}/o/${encodeURIComponent(data.name)}?alt=media${downloadToken ? `&token=${downloadToken}` : ''}`;
    return publicUrl;
  }

  /**
   * Helper to parse Firestore REST API document format to clean JS object
   */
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
    if (doc.fields) {
      for (const key in doc.fields) {
        data[key] = parseFirestoreField(doc.fields[key]);
      }
    }
    return data;
  }

  /**
   * Convert JS value to Firestore REST field format
   */
  function toFirestoreField(val) {
    if (val === null || val === undefined) return { nullValue: null };
    if (typeof val === 'string') return { stringValue: val };
    if (typeof val === 'boolean') return { booleanValue: val };
    if (typeof val === 'number') {
      if (Number.isInteger(val)) return { integerValue: val.toString() };
      return { doubleValue: val };
    }
    if (Array.isArray(val)) {
      return { arrayValue: { values: val.map(toFirestoreField) } };
    }
    if (typeof val === 'object') {
      const fields = {};
      for (const k in val) {
        fields[k] = toFirestoreField(val[k]);
      }
      return { mapValue: { fields } };
    }
    return { stringValue: String(val) };
  }

  function toFirestoreDocument(data) {
    const fields = {};
    for (const key in data) {
      if (key === 'id') continue;
      fields[key] = toFirestoreField(data[key]);
    }
    return { fields };
  }

  // ==========================================
  // CATEGORIES API
  // ==========================================
  async function getCategories() {
    try {
      const res = await fetch(`${BASE_URL}/categories?pageSize=100`);
      if (!res.ok) throw new Error(`Categories fetch failed: ${res.statusText}`);
      const json = await res.json();
      const docs = json.documents || [];
      const categories = docs.map(parseDocument).filter(Boolean);
      categories.sort((a, b) => (a.order || 0) - (b.order || 0));
      return categories;
    } catch (err) {
      console.error('Error fetching categories:', err);
      return [];
    }
  }

  async function addCategory(categoryData) {
    const doc = toFirestoreDocument({
      name: categoryData.name || '',
      image: categoryData.image || '',
      order: parseInt(categoryData.order || 1, 10),
      parentCategoryId: categoryData.parentCategoryId || null,
      ownerId: categoryData.ownerId || 'admin_web'
    });

    const res = await authorizedFetch(`${BASE_URL}/categories`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(doc)
    });
    if (!res.ok) throw new Error(`Add category failed: ${await res.text()}`);
    return parseDocument(await res.json());
  }

  async function updateCategory(id, categoryData) {
    const doc = toFirestoreDocument({
      name: categoryData.name,
      image: categoryData.image,
      order: parseInt(categoryData.order || 1, 10),
      parentCategoryId: categoryData.parentCategoryId || null,
      ownerId: categoryData.ownerId || 'admin_web'
    });

    const res = await authorizedFetch(`${BASE_URL}/categories/${encodeURIComponent(id)}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(doc)
    });
    if (!res.ok) throw new Error(`Update category failed: ${await res.text()}`);
    return parseDocument(await res.json());
  }

  async function deleteCategory(id) {
    const res = await authorizedFetch(`${BASE_URL}/categories/${encodeURIComponent(id)}`, {
      method: 'DELETE'
    });
    if (!res.ok) throw new Error(`Delete category failed: ${await res.text()}`);
    return true;
  }

  // ==========================================
  // FAST STATIC CATALOG CACHE API
  // ==========================================
  async function getCatalog() {
    try {
      const res = await fetch('/data/catalog.json?v=' + Date.now(), { cache: 'no-cache' });
      if (res.ok) {
        const data = await res.json();
        const deletedIds = getDeletedToolIds();
        if (deletedIds.length > 0 && Array.isArray(data.tools)) {
          data.tools = data.tools.filter(t => !deletedIds.includes(t.id));
        }
        return data;
      }
    } catch (e) {
      console.warn('Fast catalog fetch failed, will use live REST API:', e);
    }
    return null;
  }

  // ==========================================
  // TOOLS (PRODUCTS) API
  // ==========================================
  async function getTools() {
    try {
      const allDocs = [];
      let pageToken = '';
      do {
        const url = `${BASE_URL}/buildingTools?pageSize=300${pageToken ? '&pageToken=' + encodeURIComponent(pageToken) : ''}`;
        const res = await fetch(url, {
          cache: 'no-store',
          headers: { 'Cache-Control': 'no-cache, no-store' }
        });
        if (!res.ok) throw new Error(`Tools fetch failed: ${res.statusText}`);
        const json = await res.json();
        const docs = json.documents || [];
        allDocs.push(...docs.map(parseDocument).filter(Boolean));
        pageToken = json.nextPageToken || '';
      } while (pageToken);
      return allDocs;
    } catch (err) {
      console.error('Error fetching tools:', err);
      return [];
    }
  }

  async function getToolById(toolId) {
    try {
      const url = `${BASE_URL}/buildingTools/${encodeURIComponent(toolId)}`;
      const res = await fetch(url, {
        cache: 'no-store',
        headers: { 'Cache-Control': 'no-cache, no-store' }
      });
      if (!res.ok) throw new Error(`Tool fetch failed: ${res.statusText}`);
      const doc = await res.json();
      return parseDocument(doc);
    } catch (err) {
      console.error('Error fetching tool by ID:', err);
      return null;
    }
  }

  function buildSearchKeywords(name) {
    if (!name) return [];
    const keywords = [];
    const words = name.toLowerCase().split(/\s+/).filter(Boolean);
    words.forEach(word => {
      let current = '';
      for (let i = 0; i < word.length; i++) {
        current += word[i];
        if (current.length >= 2 && !keywords.includes(current)) {
          keywords.push(current);
        }
      }
    });
    keywords.push(name.toLowerCase());
    return keywords;
  }

  async function addTool(toolData) {
    const keywords = buildSearchKeywords(toolData.name);
    const description = String(toolData.description ?? toolData.location ?? '').trim();
    const docPayload = {
      name: toolData.name || '',
      description,
      price: parseFloat(toolData.price || 0),
      costPrice: toolData.costPrice != null && toolData.costPrice !== '' ? parseFloat(toolData.costPrice) : null,
      images: Array.isArray(toolData.images) ? toolData.images : (toolData.image ? [toolData.image] : []),
      category: toolData.category || { id: '', name: 'أدوات عامة', image: '' },
      extraCategories: Array.isArray(toolData.extraCategories) ? toolData.extraCategories : [],
      companyName: toolData.companyName || '',
      bestSeller: parseInt(toolData.bestSeller || 0, 10),
      location: description || 'جدة',
      currencyType: 'sar',
      order: parseInt(toolData.order || 1, 10),
      ownerId: toolData.ownerId || 'mRVxBBKLaZVFsGb3Ne5ykZYJEWr1',
      timestamp: new Date().toISOString(),
      keywords: keywords,
      colors: Array.isArray(toolData.colors) ? toolData.colors : [],
      subTools: Array.isArray(toolData.subTools) ? toolData.subTools : []
    };

    if (toolData.quantity != null && toolData.quantity !== '') {
      docPayload.quantity = parseInt(toolData.quantity, 10);
    }

    const doc = toFirestoreDocument(docPayload);
    const res = await authorizedFetch(`${BASE_URL}/buildingTools`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(doc)
    });

    if (!res.ok) {
      const errText = await res.text();
      console.error('Firestore addTool error:', errText);
      throw new Error(`تعذر حفظ المنتج الجديد في Firebase (${res.status}): ${errText}`);
    }

    const created = parseDocument(await res.json());
    const finalItem = { ...created, ...docPayload, id: created.id };
    syncLocalToolOverride(finalItem);
    return finalItem;
  }

  function parseLocalizedNumber(val) {
    if (val === null || val === undefined) return 0;
    let s = String(val).trim();
    const arabicDigits = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
    for (let i = 0; i < 10; i++) {
      s = s.split(arabicDigits[i]).join(String(i));
    }
    s = s.replace(/,/g, '.');
    const num = parseFloat(s);
    return isNaN(num) ? 0 : Math.round(num * 100) / 100;
  }

  async function updateToolPrice(id, newPrice) {
    if (!id) throw new Error('معرف المنتج مطلوب');
    const numericPrice = parseLocalizedNumber(newPrice);
    if (numericPrice <= 0) {
      throw new Error('يرجى إدخال سعر صحيح أكبر من الصفر');
    }

    // Check existing tool in state or cache to preserve/update subTools
    let existingDoc = null;
    try {
      existingDoc = await getToolById(id);
    } catch (e) {
      console.warn('Could not fetch existing tool before price update:', e);
    }

    const fields = {
      price: toFirestoreField(numericPrice)
    };
    const updateMasks = ['updateMask.fieldPaths=price'];

    let updatedSubTools = null;
    if (existingDoc && Array.isArray(existingDoc.subTools) && existingDoc.subTools.length > 0) {
      // The main price represents the first option; preserve prices for the remaining options.
      updatedSubTools = existingDoc.subTools.map((st, index) => index === 0
        ? { ...st, price: numericPrice }
        : st);
      fields.subTools = toFirestoreField(updatedSubTools);
      updateMasks.push('updateMask.fieldPaths=subTools');
    }

    const url = `${BASE_URL}/buildingTools/${encodeURIComponent(id)}?${updateMasks.join('&')}`;
    const res = await authorizedFetch(url, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ fields })
    });

    if (!res.ok) {
      const errText = await res.text();
      console.error(`Firestore price update failed (${res.status}):`, errText);
      throw new Error(`تعذر حفظ السعر في Firebase (${res.status}): ${errText}`);
    }

    const updated = parseDocument(await res.json());

    const overridePayload = {
      id,
      price: numericPrice,
      ...(existingDoc && existingDoc.name ? { name: existingDoc.name } : {}),
      ...(existingDoc && Array.isArray(existingDoc.images) && existingDoc.images.length > 0 ? { images: existingDoc.images } : {}),
      ...(existingDoc && existingDoc.category ? { category: existingDoc.category } : {}),
      ...(existingDoc && existingDoc.companyName ? { companyName: existingDoc.companyName } : {}),
      ...(existingDoc && existingDoc.location ? { location: existingDoc.location } : {}),
      ...(updatedSubTools ? { subTools: updatedSubTools } : {})
    };
    syncLocalToolOverride(overridePayload);

    return {
      id,
      price: numericPrice,
      subTools: updatedSubTools,
      updatedDoc: updated
    };
  }

  async function updateTool(id, toolData) {
    const keywords = buildSearchKeywords(toolData.name);
    const numericPrice = parseLocalizedNumber(toolData.price);
    const numericCost = toolData.costPrice != null && toolData.costPrice !== '' ? parseLocalizedNumber(toolData.costPrice) : null;
    const description = String(toolData.description ?? toolData.location ?? '').trim();

    let subToolsList = Array.isArray(toolData.subTools) ? toolData.subTools : [];
    if (subToolsList.length > 0) {
      // Keep subTools synchronized with the updated base price
      subToolsList = subToolsList.map((st, idx) => ({
        ...st,
        price: idx === 0 ? numericPrice : parseLocalizedNumber(st.price || numericPrice)
      }));
    }

    const docPayload = {
      name: toolData.name || '',
      description,
      price: numericPrice,
      costPrice: numericCost,
      images: Array.isArray(toolData.images) && toolData.images.length > 0 ? toolData.images : (toolData.image ? [toolData.image] : []),
      category: toolData.category || { id: '', name: 'أدوات عامة', image: '' },
      extraCategories: Array.isArray(toolData.extraCategories) ? toolData.extraCategories : [],
      companyName: toolData.companyName || '',
      bestSeller: parseInt(toolData.bestSeller || 0, 10),
      location: description || 'جدة',
      currencyType: toolData.currencyType || 'sar',
      order: parseInt(toolData.order || 1, 10),
      ownerId: toolData.ownerId || 'mRVxBBKLaZVFsGb3Ne5ykZYJEWr1',
      keywords: keywords
    };

    if (toolData.timestamp) {
      docPayload.timestamp = toolData.timestamp;
    } else {
      docPayload.timestamp = new Date().toISOString();
    }
    if (toolData.quantity != null && toolData.quantity !== '') {
      docPayload.quantity = parseInt(toolData.quantity, 10);
    } else {
      docPayload.quantity = null;
    }
    if (Array.isArray(toolData.colors)) {
      docPayload.colors = toolData.colors;
    }
    // Include an empty array when the admin intentionally removes all options.
    if (Array.isArray(toolData.subTools)) {
      docPayload.subTools = subToolsList;
    }

    // Build updateMask for Firestore REST API
    const maskFields = Object.keys(docPayload).filter(k => docPayload[k] !== undefined);
    const maskQuery = maskFields.map(f => `updateMask.fieldPaths=${encodeURIComponent(f)}`).join('&');
    const updateUrl = `${BASE_URL}/buildingTools/${encodeURIComponent(id)}${maskQuery ? '?' + maskQuery : ''}`;

    const doc = toFirestoreDocument(docPayload);
    let updatedDoc = null;

    const res = await authorizedFetch(updateUrl, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(doc)
    });

    if (!res.ok) {
      const errText = await res.text();
      console.error(`Firestore updateTool warning (${res.status}): ${errText}`);
      throw new Error(`تعذر تحديث المنتج في Firebase (${res.status}): ${errText}`);
    }

    updatedDoc = parseDocument(await res.json());

    const finalItem = { id, ...(updatedDoc || docPayload) };
    syncLocalToolOverride(finalItem);
    return finalItem;
  }

  async function deleteTool(id) {
    if (!id) throw new Error('معرف المنتج غير محدد');

    // Force fresh admin auth token before performing destructive Firestore DELETE
    const token = await getAuthToken();
    if (!token) {
      throw new Error('غير مصرح. يرجى تسجيل الدخول للوحة التحكم أولاً.');
    }

    const res = await authorizedFetch(`${BASE_URL}/buildingTools/${encodeURIComponent(id)}`, {
      method: 'DELETE'
    });

    if (!res.ok && res.status !== 404) {
      const errText = await res.text().catch(() => '');
      throw new Error(`فشل حذف المنتج من السيرفر (كود: ${res.status}) ${errText}`);
    }

    // Permanently record deletion in client storage to prevent catalog.json from reviving it
    recordDeletedTool(id);
    removeLocalToolOverride(id);
    return true;
  }

  async function toggleToolBestSeller(id, currentBestSeller) {
    const newBestSeller = currentBestSeller > 0 ? 0 : 1;
    const doc = {
      fields: {
        bestSeller: { integerValue: newBestSeller.toString() }
      }
    };
    const res = await authorizedFetch(`${BASE_URL}/buildingTools/${encodeURIComponent(id)}?updateMask.fieldPaths=bestSeller`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(doc)
    });
    if (!res.ok) throw new Error(`Toggle best seller failed: ${await res.text()}`);
    return newBestSeller;
  }

  // ==========================================
  // ORDERS API
  // ==========================================
  async function getAllOrders() {
    try {
      const allDocs = [];
      let pageToken = '';
      do {
        const url = `${BASE_URL}/orders?pageSize=300${pageToken ? '&pageToken=' + encodeURIComponent(pageToken) : ''}`;
        const res = await authorizedFetch(url, {
          cache: 'no-store',
          headers: { 'Cache-Control': 'no-cache, no-store' }
        });
        if (!res.ok) throw new Error(`Orders fetch failed: ${res.status} ${res.statusText}`);
        const json = await res.json();
        const docs = json.documents || [];
        for (const doc of docs) {
          const parsed = parseDocument(doc);
          if (parsed) {
            if (!parsed.timestamp && doc.createTime) parsed.timestamp = doc.createTime;
            allDocs.push(parsed);
          }
        }
        pageToken = json.nextPageToken || '';
      } while (pageToken);

      allDocs.sort((a, b) => new Date(b.timestamp || 0) - new Date(a.timestamp || 0));
      return allDocs;
    } catch (err) {
      console.error('Error fetching orders:', err);
      throw err;
    }
  }

  async function submitOrder(orderData) {
    try {
      const fields = {};
      for (const key in orderData) {
        fields[key] = toFirestoreField(orderData[key]);
      }
      const res = await authorizedFetch(`${BASE_URL}/orders`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ fields })
      });
      if (!res.ok) {
        const errorText = await res.text();
        throw new Error(`Order submission failed: ${res.status} ${errorText}`);
      }
      const createdDoc = await res.json();
      return parseDocument(createdDoc);
    } catch (err) {
      console.error('Error submitting order to Firestore:', err);
      throw err;
    }
  }

  async function updateOrderStatus(orderId, status, confirmationNote = null, reasonForRejection = null) {
    const fields = {
      status: { stringValue: status }
    };
    const updateMasks = ['updateMask.fieldPaths=status'];

    if (confirmationNote !== null) {
      fields.confirmationNote = { stringValue: confirmationNote };
      updateMasks.push('updateMask.fieldPaths=confirmationNote');
    }
    if (reasonForRejection !== null) {
      fields.reasonForRejection = { stringValue: reasonForRejection };
      updateMasks.push('updateMask.fieldPaths=reasonForRejection');
    }

    const url = `${BASE_URL}/orders/${encodeURIComponent(orderId)}?${updateMasks.join('&')}`;
    const res = await authorizedFetch(url, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ fields })
    });
    if (!res.ok) throw new Error(`Update order status failed: ${await res.text()}`);
    return parseDocument(await res.json());
  }

  async function deleteOrder(id) {
    const res = await authorizedFetch(`${BASE_URL}/orders/${encodeURIComponent(id)}`, {
      method: 'DELETE'
    });
    if (!res.ok) throw new Error(`Delete order failed: ${await res.text()}`);
    return true;
  }

  // ==========================================
  // POSTS & OFFERS API
  // ==========================================
  async function getPosts() {
    try {
      const res = await fetch(`${BASE_URL}/posts?pageSize=30`);
      if (!res.ok) throw new Error(`Posts fetch failed: ${res.statusText}`);
      const json = await res.json();
      const docs = json.documents || [];
      const posts = docs.map(parseDocument).filter(Boolean);
      posts.sort((a, b) => new Date(b.timestamp || 0) - new Date(a.timestamp || 0));
      return posts;
    } catch (err) {
      console.error('Error fetching posts:', err);
      return [];
    }
  }

  async function addPost(postData) {
    const docPayload = {
      description: postData.description || '',
      imageUrl: postData.imageUrl || '',
      likes: 0,
      likedBy: [],
      userId: 'admin_web',
      username: 'إدارة الشاطري لمواد البناء',
      userImage: 'assets/images/logo.png',
      timestamp: new Date().toISOString(),
      category: postData.category || { id: '', name: 'عرض خاص', image: '' }
    };

    const doc = toFirestoreDocument(docPayload);
    const res = await authorizedFetch(`${BASE_URL}/posts`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(doc)
    });
    if (!res.ok) throw new Error(`Add post failed: ${await res.text()}`);
    return parseDocument(await res.json());
  }

  async function deletePost(id) {
    const res = await authorizedFetch(`${BASE_URL}/posts/${encodeURIComponent(id)}`, {
      method: 'DELETE'
    });
    if (!res.ok) throw new Error(`Delete post failed: ${await res.text()}`);
    return true;
  }

  // ==========================================
  // COMPANIES API
  // ==========================================
  async function getCompanies() {
    try {
      const res = await fetch(`${BASE_URL}/companies?pageSize=50`);
      if (!res.ok) throw new Error(`Companies fetch failed: ${res.statusText}`);
      const json = await res.json();
      const docs = json.documents || [];
      const companies = docs.map(parseDocument).filter(Boolean);
      companies.sort((a, b) => (a.order || 0) - (b.order || 0));
      return companies;
    } catch (err) {
      console.error('Error fetching companies:', err);
      return [];
    }
  }

  async function addCompany(companyData) {
    const docPayload = {
      name: companyData.name || '',
      image: companyData.image || '',
      order: parseInt(companyData.order || 0, 10),
      ownerId: 'admin_web'
    };
    const doc = toFirestoreDocument(docPayload);
    const res = await authorizedFetch(`${BASE_URL}/companies`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(doc)
    });
    if (!res.ok) throw new Error(`Add company failed: ${await res.text()}`);
    return parseDocument(await res.json());
  }

  async function deleteCompany(id) {
    const res = await authorizedFetch(`${BASE_URL}/companies/${encodeURIComponent(id)}`, {
      method: 'DELETE'
    });
    if (!res.ok) throw new Error(`Delete company failed: ${await res.text()}`);
    return true;
  }

  // ==========================================
  // SERVICES API
  // ==========================================
  async function getServices() {
    try {
      const res = await fetch(`${BASE_URL}/services?pageSize=20`);
      if (!res.ok) throw new Error(`Services fetch failed: ${res.statusText}`);
      const json = await res.json();
      const docs = json.documents || [];
      return docs.map(parseDocument).filter(Boolean);
    } catch (err) {
      console.error('Error fetching services:', err);
      return [];
    }
  }

  // ==========================================
  // HERO SLIDER / CAROUSEL API (إدارة صور العرض المتحركة وموقع المحل)
  // ==========================================
  const DEFAULT_SLIDES = [
    {
      id: 'default_store_location',
      title: 'موقع المحل على خرائط Google',
      description: 'شركة علي الشاطري التجارية — رواد الديكورات والدهانات ومواد البناء والعوازل بجدة',
      imageUrl: '/assets/images/home_slide1.jpeg',
      linkUrl: 'https://maps.app.goo.gl/mnc8YLazq9x212Zs5?g_st=aw',
      buttonText: 'موقع المحل على خرائط Google 📍',
      order: 1,
      active: true,
      isStoreLocation: true
    },
    {
      id: 'default_slide_2',
      title: 'عوازل ومواد بناء الشاطري',
      description: 'توريد كافة مواد البناء والتشييد والعوازل بأفضل الأسعار بالجملة والتجزئة',
      imageUrl: '/assets/images/home_slide2.jpeg',
      linkUrl: 'https://wa.me/966573166318?text=مرحباً%20شركة%20الشاطري،%20أود%20طلب%20تسعيرة%20لمشروعي',
      buttonText: 'طلب تسعيرة واتساب',
      order: 2,
      active: true,
      isStoreLocation: false
    },
    {
      id: 'default_slide_3',
      title: 'عروض شركة الشاطري الحصرية',
      description: 'أحدث العروض والخصومات على مواد البناء والعوازل والدهانات',
      imageUrl: '/assets/images/home_slide3.jpeg',
      linkUrl: 'https://wa.me/966573166318?text=مرحباً%20شركة%20الشاطري،%20أود%20معرفة%20أحدث%20العروض',
      buttonText: 'تصفح العروض',
      order: 3,
      active: true,
      isStoreLocation: false
    }
  ];

  async function getSliderItems() {
    try {
      const res = await fetch(`${BASE_URL}/slider_items?pageSize=50`);
      if (res.ok) {
        const json = await res.json();
        const docs = json.documents || [];
        if (docs.length > 0) {
          const items = docs.map(parseDocument).filter(Boolean);
          items.sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
          return items;
        }
      }
    } catch (err) {
      console.warn('Slider fetch from Firestore failed, using defaults:', err);
    }
    // Fallback to local storage or defaults
    try {
      const stored = localStorage.getItem('shatiri_custom_slides_v1');
      if (stored) {
        const parsed = JSON.parse(stored);
        if (Array.isArray(parsed) && parsed.length > 0) {
          parsed.sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
          return parsed;
        }
      }
    } catch (e) {}

    return [...DEFAULT_SLIDES];
  }

  async function addSliderItem(slideData) {
    const docPayload = {
      title: slideData.title || '',
      description: slideData.description || '',
      imageUrl: slideData.imageUrl || '/assets/images/home_slide1.jpeg',
      linkUrl: slideData.linkUrl || '',
      buttonText: slideData.buttonText || 'اعرف المزيد',
      order: parseInt(slideData.order || 1, 10),
      active: slideData.active !== false,
      isStoreLocation: !!slideData.isStoreLocation,
      ownerId: 'admin_web',
      timestamp: new Date().toISOString()
    };

    try {
      const doc = toFirestoreDocument(docPayload);
      const res = await authorizedFetch(`${BASE_URL}/slider_items`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(doc)
      });
      if (res.ok) {
        const created = parseDocument(await res.json());
        syncLocalSlides(created, 'add');
        return created;
      }
    } catch (e) {
      console.warn('Firestore add slider item failed, saving locally:', e);
    }

    // Local fallback
    const localId = 'slide_' + Date.now();
    const localSlide = { id: localId, ...docPayload };
    syncLocalSlides(localSlide, 'add');
    return localSlide;
  }

  async function updateSliderItem(id, slideData) {
    const docPayload = {
      title: slideData.title || '',
      description: slideData.description || '',
      imageUrl: slideData.imageUrl || '',
      linkUrl: slideData.linkUrl || '',
      buttonText: slideData.buttonText || 'اعرف المزيد',
      order: parseInt(slideData.order || 1, 10),
      active: slideData.active !== false,
      isStoreLocation: !!slideData.isStoreLocation,
      timestamp: new Date().toISOString()
    };

    try {
      const doc = toFirestoreDocument(docPayload);
      const res = await authorizedFetch(`${BASE_URL}/slider_items/${encodeURIComponent(id)}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(doc)
      });
      if (res.ok) {
        const updated = parseDocument(await res.json());
        syncLocalSlides(updated, 'update');
        return updated;
      }
    } catch (e) {
      console.warn('Firestore update slider item failed, updating locally:', e);
    }

    const localSlide = { id, ...docPayload };
    syncLocalSlides(localSlide, 'update');
    return localSlide;
  }

  async function deleteSliderItem(id) {
    try {
      await authorizedFetch(`${BASE_URL}/slider_items/${encodeURIComponent(id)}`, {
        method: 'DELETE'
      });
    } catch (e) {
      console.warn('Firestore delete slider item failed, removing locally:', e);
    }
    syncLocalSlides({ id }, 'delete');
    return true;
  }

  function syncLocalSlides(item, action) {
    try {
      let list = [];
      const stored = localStorage.getItem('shatiri_custom_slides_v1');
      if (stored) list = JSON.parse(stored);
      if (!Array.isArray(list) || list.length === 0) list = [...DEFAULT_SLIDES];

      if (action === 'add') {
        list.push(item);
      } else if (action === 'update') {
        const idx = list.findIndex(s => s.id === item.id);
        if (idx !== -1) list[idx] = { ...list[idx], ...item };
        else list.push(item);
      } else if (action === 'delete') {
        list = list.filter(s => s.id !== item.id);
      }
      list.sort((a, b) => (Number(a.order) || 0) - (Number(b.order) || 0));
      localStorage.setItem('shatiri_custom_slides_v1', JSON.stringify(list));
    } catch (e) {}
  }

  // Tool Overrides (Instant sync for price & data edits)
  function syncLocalToolOverride(tool) {
    if (!tool || !tool.id) return;
    try {
      let overrides = {};
      const stored = localStorage.getItem('shatiri_tool_overrides_v1');
      if (stored) {
        try { overrides = JSON.parse(stored); } catch (e) {}
      }
      const existing = overrides[tool.id] || {};

      const existingImages = Array.isArray(existing.images) && existing.images.length > 0 ? existing.images : [];
      let newImages = existingImages;
      if (Array.isArray(tool.images) && tool.images.length > 0) {
        newImages = tool.images;
      } else if (tool.image) {
        newImages = [tool.image];
      }

      overrides[tool.id] = {
        ...existing,
        id: tool.id,
        name: tool.name || existing.name || '',
        price: (tool.price !== undefined && tool.price !== null) ? parseFloat(tool.price || 0) : (existing.price || 0),
        costPrice: tool.costPrice !== undefined ? (tool.costPrice != null && tool.costPrice !== '' ? parseFloat(tool.costPrice) : null) : existing.costPrice,
        description: tool.description !== undefined ? tool.description : (existing.description || ''),
        companyName: tool.companyName !== undefined ? tool.companyName : (existing.companyName || ''),
        images: newImages,
        category: tool.category || existing.category || null,
        extraCategories: Array.isArray(tool.extraCategories) ? tool.extraCategories : (existing.extraCategories || []),
        quantity: tool.quantity !== undefined ? (tool.quantity != null && tool.quantity !== '' ? parseInt(tool.quantity, 10) : null) : existing.quantity,
        bestSeller: tool.bestSeller !== undefined ? parseInt(tool.bestSeller || 0, 10) : (existing.bestSeller || 0),
        order: tool.order !== undefined ? parseInt(tool.order || 1, 10) : (existing.order || 1),
        subTools: Array.isArray(tool.subTools) && tool.subTools.length > 0 ? tool.subTools : (existing.subTools || []),
        colors: Array.isArray(tool.colors) && tool.colors.length > 0 ? tool.colors : (existing.colors || []),
        updatedAt: Date.now()
      };
      localStorage.setItem('shatiri_tool_overrides_v1', JSON.stringify(overrides));
      localStorage.setItem('shatiri_local_overrides', JSON.stringify(overrides));
    } catch (e) {
      console.warn('Could not sync tool override locally:', e);
    }
  }

  function getLocalToolOverrides() {
    try {
      const stored = localStorage.getItem('shatiri_tool_overrides_v1');
      return stored ? JSON.parse(stored) : {};
    } catch (e) {
      return {};
    }
  }

  function removeLocalToolOverride(id) {
    if (!id) return;
    try {
      const stored = localStorage.getItem('shatiri_tool_overrides_v1');
      if (stored) {
        const overrides = JSON.parse(stored);
        delete overrides[id];
        localStorage.setItem('shatiri_tool_overrides_v1', JSON.stringify(overrides));
      }
    } catch (e) {}
  }

  // Persistent Deleted Tools Tracking (Guarantees deleted products never reappear on reload)
  const DELETED_TOOLS_STORAGE_KEY = 'shatiri_deleted_tools_v1';

  function getDeletedToolIds() {
    try {
      const stored = localStorage.getItem(DELETED_TOOLS_STORAGE_KEY);
      if (stored) {
        const arr = JSON.parse(stored);
        if (Array.isArray(arr)) return arr;
      }
    } catch (e) {}
    return [];
  }

  function recordDeletedTool(id) {
    if (!id) return;
    try {
      const ids = getDeletedToolIds();
      if (!ids.includes(id)) {
        ids.push(id);
        localStorage.setItem(DELETED_TOOLS_STORAGE_KEY, JSON.stringify(ids));
      }
    } catch (e) {}
  }

  function unrecordDeletedTool(id) {
    if (!id) return;
    try {
      const ids = getDeletedToolIds().filter(x => x !== id);
      localStorage.setItem(DELETED_TOOLS_STORAGE_KEY, JSON.stringify(ids));
    } catch (e) {}
  }

  // Admin WhatsApp Settings
  function getAdminWhatsappNumber() {
    return localStorage.getItem('shatiri_admin_whatsapp_recipient') || '+966573166318';
  }

  function setAdminWhatsappNumber(num) {
    if (!num) return;
    const clean = num.toString().trim();
    localStorage.setItem('shatiri_admin_whatsapp_recipient', clean);
    return clean;
  }

  window.ShatiriApi = {
    // Fast Catalog Cache
    getCatalog,
    // Tool Overrides (Instant Live Price Updates)
    syncLocalToolOverride,
    getLocalToolOverrides,
    removeLocalToolOverride,
    // Deleted Tools Tracking
    getDeletedToolIds,
    recordDeletedTool,
    unrecordDeletedTool,
    // Auth & Storage
    getAuthToken,
    uploadImage,
    // Categories
    getCategories,
    addCategory,
    updateCategory,
    deleteCategory,
    // Tools
    getTools,
    getToolById,
    addTool,
    updateTool,
    updateToolPrice,
    parseLocalizedNumber,
    deleteTool,
    toggleToolBestSeller,
    // Orders
    getAllOrders,
    submitOrder,
    updateOrderStatus,
    deleteOrder,
    // Posts
    getPosts,
    addPost,
    deletePost,
    // Companies
    getCompanies,
    addCompany,
    deleteCompany,
    // Services
    getServices,
    // Slider API
    DEFAULT_SLIDES,
    getSliderItems,
    addSliderItem,
    updateSliderItem,
    deleteSliderItem,
    // WhatsApp Settings
    getAdminWhatsappNumber,
    setAdminWhatsappNumber
  };
})();

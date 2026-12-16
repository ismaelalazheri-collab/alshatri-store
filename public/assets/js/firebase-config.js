/**
 * Firebase Web Configuration for Al-Shatiri Building Materials
 * Project ID: building-equipment
 */

const FIREBASE_CONFIG = {
  apiKey: "AIzaSyAZgVsbZfRi0Kp6TENLAj_iQiVegBpTiKE",
  authDomain: "building-equipment.firebaseapp.com",
  projectId: "building-equipment",
  storageBucket: "building-equipment.firebasestorage.app",
  messagingSenderId: "308594910412",
  appId: "1:308594910412:web:alshatiri_store"
};

const REST_BASE_URL = `https://firestore.googleapis.com/v1/projects/${FIREBASE_CONFIG.projectId}/databases/(default)/documents`;

window.ShatiriFirebase = {
  config: FIREBASE_CONFIG,
  restBaseUrl: REST_BASE_URL
};

window.ShatiriWebPush = {
  vapidPublicKey: 'BIg-Fst-AftXzV6ImLfm_NvlaV1Brf2vefc7N7omNIABcrHQ2KFlcZ1THu3TUzFlSKhZijloynfgg88yuKiwfFE'
};

// Official Canonical Origin — all product & share links use https://alshatri.online exclusively
const DEFAULT_SHARE_PROXY_URL = '';
const SHARE_PROXY_STORAGE_KEY = 'shatiri_share_proxy_url_v1';

window.ShatiriShare = {
  SITE_ORIGIN: 'https://alshatri.online',
  extractToolId: function (input) {
    if (!input) return '';
    const str = String(input).trim();
    const matches = str.match(/\/tool\/([^\/?#]+)/g);
    if (matches && matches.length > 0) {
      return decodeURIComponent(matches[matches.length - 1].replace(/^\/tool\//, '')).replace(/\/+$/, '');
    }
    return str.replace(/^\/+|\/+$/g, '');
  },
  getCanonicalToolUrl: function (toolId) {
    const cleanId = this.extractToolId(toolId);
    if (!cleanId) return `${this.SITE_ORIGIN}/`;
    return `${this.SITE_ORIGIN}/tool/${encodeURIComponent(cleanId)}/`;
  },
  getProxyBaseUrl: function () {
    return '';
  },
  setProxyBaseUrl: function () {
    try { localStorage.removeItem(SHARE_PROXY_STORAGE_KEY); } catch (e) {}
    return '';
  },
  getToolShareUrl: function (toolId) {
    return this.getCanonicalToolUrl(toolId);
  },
  getPostShareUrl: function (postId) {
    const cleanId = String(postId || '').trim().replace(/^\/+|\/+$/g, '');
    if (!cleanId) return `${this.SITE_ORIGIN}/`;
    return `${this.SITE_ORIGIN}/post/${encodeURIComponent(cleanId)}/`;
  },
  triggerRebuild: function () {
    return fetch('https://shatiri-share.vercel.app/api/rebuild', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ source: 'admin-panel', ts: Date.now() })
    })
      .then(function (r) { return r.ok; })
      .catch(function () { return false; });
  }
};

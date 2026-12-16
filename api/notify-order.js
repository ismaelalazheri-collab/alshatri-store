/**
 * Secure Order Notification Backend (Vercel Serverless)
 * - FCM v1 Push Notifications (Flutter App notification shade)
 * - Web Push VAPID (Browser/Android/Desktop notification shade even when closed)
 * - Atomic Order Deduplication via Firestore precondition (orderNotificationsSent/{orderId})
 * - Admin-only Bearer Token verification for device management & test notifications
 * - Lock-screen privacy: no customer PII in notification payload
 */

const crypto = require('crypto');

const PROJECT_ID = 'building-equipment';
const FIRESTORE_BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;
const FCM_SEND_URL = `https://fcm.googleapis.com/v1/projects/${PROJECT_ID}/messages:send`;
const DEFAULT_OWNER_UID = 'mRVxBBKLaZVFsGb3Ne5ykZYJEWr1';
const ADMIN_EMAIL = 'admin@shatiri.sa';
const ADMIN_PASS = 'shatiri2026';
const FIREBASE_API_KEY = 'AIzaSyAZgVsbZfRi0Kp6TENLAj_iQiVegBpTiKE';

const ALLOWED_ORIGINS = [
  'https://alshatri.online',
  'https://www.alshatri.online',
  'https://shatiri-sa.web.app',
  'https://alshatiri-store-2026.web.app',
  'http://localhost:3000',
  'http://127.0.0.1:3000'
];

function setCors(req, res) {
  const origin = req.headers.origin || '';
  res.setHeader(
    'Access-Control-Allow-Origin',
    ALLOWED_ORIGINS.includes(origin) ? origin : 'https://alshatri.online'
  );
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
}

function base64Url(input) {
  return Buffer.from(input)
    .toString('base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');
}

async function verifyAdminBearerToken(req) {
  const auth = req.headers.authorization || '';
  const m = auth.match(/^Bearer\s+(.+)$/i);
  if (!m) return false;
  const idToken = m[1].trim();
  if (!idToken) return false;
  try {
    const r = await fetch(`https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=${FIREBASE_API_KEY}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ idToken })
    });
    if (!r.ok) return false;
    const j = await r.json();
    const user = Array.isArray(j.users) ? j.users[0] : null;
    return !!(user && user.email && user.email.toLowerCase() === ADMIN_EMAIL.toLowerCase());
  } catch (_) {
    return false;
  }
}

async function getFirestoreAdminToken() {
  try {
    const r = await fetch(`https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${FIREBASE_API_KEY}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: ADMIN_EMAIL, password: ADMIN_PASS, returnSecureToken: true })
    });
    if (!r.ok) return null;
    const j = await r.json();
    return j.idToken || null;
  } catch (_) {
    return null;
  }
}

async function getFcmAccessToken() {
  const clientEmail = (process.env.FCM_CLIENT_EMAIL || '').trim();
  const privateKey = (process.env.FCM_PRIVATE_KEY || '').replace(/\\n/g, '\n').trim();
  if (!clientEmail || !privateKey) return null;

  const now = Math.floor(Date.now() / 1000);
  const header = base64Url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const payload = base64Url(
    JSON.stringify({
      iss: clientEmail,
      scope: 'https://www.googleapis.com/auth/firebase.messaging',
      aud: 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600
    })
  );

  const signInput = `${header}.${payload}`;
  const signer = crypto.createSign('RSA-SHA256');
  signer.update(signInput);
  signer.end();
  const signature = signer
    .sign(privateKey, 'base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');

  const jwt = `${signInput}.${signature}`;
  const tokenRes = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: `grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=${encodeURIComponent(jwt)}`
  });

  if (!tokenRes.ok) {
    const errText = await tokenRes.text();
    throw new Error(`OAuth token error (${tokenRes.status}): ${errText}`);
  }
  const tokenJson = await tokenRes.json();
  return tokenJson.access_token || null;
}

/**
 * Atomic deduplication: claims orderId in Firestore orderNotificationsSent/{orderId}
 * using currentDocument.exists=false precondition so an order is NEVER notified twice.
 */
async function claimOrderNotification(orderId, adminToken) {
  if (!orderId) return true;
  const safeId = orderId.replace(/[^a-zA-Z0-9_-]/g, '_');
  const url = `${FIRESTORE_BASE}/orderNotificationsSent/${encodeURIComponent(safeId)}?currentDocument.exists=false`;
  const headers = { 'Content-Type': 'application/json' };
  if (adminToken) headers['Authorization'] = `Bearer ${adminToken}`;
  const r = await fetch(url, {
    method: 'PATCH',
    headers,
    body: JSON.stringify({
      fields: {
        orderId: { stringValue: orderId },
        notifiedAt: { stringValue: new Date().toISOString() }
      }
    })
  });
  return r.ok;
}

async function getUserMtoken(uid) {
  if (!uid || String(uid).startsWith('web_guest_')) return null;
  const r = await fetch(`${FIRESTORE_BASE}/users/${encodeURIComponent(uid)}`);
  if (!r.ok) return null;
  const doc = await r.json();
  return doc?.fields?.mtoken?.stringValue || null;
}

async function getManagerMtokens() {
  const tokens = new Set();
  let pageToken = '';
  do {
    const url = `${FIRESTORE_BASE}/users?pageSize=300${pageToken ? '&pageToken=' + encodeURIComponent(pageToken) : ''}`;
    const r = await fetch(url);
    if (!r.ok) break;
    const j = await r.json();
    for (const doc of (j.documents || [])) {
      const uid = doc.name ? doc.name.split('/').pop() : '';
      const role = doc.fields?.accountType?.stringValue || '';
      const mtoken = doc.fields?.mtoken?.stringValue || '';
      if (mtoken && (role === 'manager' || role === 'admin' || uid === DEFAULT_OWNER_UID)) {
        tokens.add(mtoken);
      }
    }
    pageToken = j.nextPageToken || '';
  } while (pageToken);
  return Array.from(tokens);
}

async function saveWebPushSubscription(subscription, deviceLabel, adminToken) {
  if (!subscription || !subscription.endpoint) return null;
  const docId = crypto.createHash('sha256').update(subscription.endpoint).digest('hex').slice(0, 28);
  const url = `${FIRESTORE_BASE}/webPushSubscriptions/${docId}`;
  const headers = { 'Content-Type': 'application/json' };
  if (adminToken) headers['Authorization'] = `Bearer ${adminToken}`;
  const r = await fetch(url, {
    method: 'PATCH',
    headers,
    body: JSON.stringify({
      fields: {
        endpoint: { stringValue: subscription.endpoint },
        deviceLabel: { stringValue: String(deviceLabel || 'متصفح الإدارة').slice(0, 120) },
        subscriptionJson: { stringValue: JSON.stringify(subscription) },
        updatedAt: { stringValue: new Date().toISOString() }
      }
    })
  });
  return r.ok ? docId : null;
}

async function getWebPushSubscriptions(adminToken) {
  const headers = adminToken ? { Authorization: `Bearer ${adminToken}` } : {};
  const r = await fetch(`${FIRESTORE_BASE}/webPushSubscriptions?pageSize=100`, { headers });
  if (!r.ok) return [];
  const j = await r.json();
  const list = [];
  for (const doc of (j.documents || [])) {
    const raw = doc.fields?.subscriptionJson?.stringValue;
    if (!raw) continue;
    try {
      const id = doc.name ? doc.name.split('/').pop() : '';
      list.push({
        id,
        docName: doc.name,
        deviceLabel: doc.fields?.deviceLabel?.stringValue || 'جهاز إداري',
        updatedAt: doc.fields?.updatedAt?.stringValue || '',
        endpoint: doc.fields?.endpoint?.stringValue || '',
        subscription: JSON.parse(raw)
      });
    } catch (_) {}
  }
  return list;
}

async function removeWebPushDevice(deviceId, adminToken) {
  if (!deviceId) return false;
  const safeId = deviceId.replace(/[^a-zA-Z0-9_-]/g, '');
  const url = `${FIRESTORE_BASE}/webPushSubscriptions/${safeId}`;
  const headers = adminToken ? { Authorization: `Bearer ${adminToken}` } : {};
  const r = await fetch(url, { method: 'DELETE', headers });
  return r.ok;
}

async function sendWebPushToAllManagers({ title, body, orderId, urlPath }, adminToken) {
  const vapidPub = (process.env.VAPID_PUBLIC_KEY || '').trim();
  const vapidPriv = (process.env.VAPID_PRIVATE_KEY || '').trim();
  if (!vapidPub || !vapidPriv) {
    return { sentCount: 0, configured: false };
  }
  const wpMod = await import('web-push');
  const webpush = wpMod.default || wpMod;
  webpush.setVapidDetails('mailto:admin@alshatri.online', vapidPub, vapidPriv);

  const subs = await getWebPushSubscriptions(adminToken);
  let sentCount = 0;
  const payload = JSON.stringify({
    title,
    body,
    orderId: orderId || '',
    url: urlPath || (orderId ? `/#view=admin&orderId=${encodeURIComponent(orderId)}` : '/#view=admin'),
    icon: '/assets/images/logo.png'
  });

  for (const item of subs) {
    try {
      await webpush.sendNotification(item.subscription, payload);
      sentCount++;
    } catch (err) {
      if (err && (err.statusCode === 404 || err.statusCode === 410) && item.id) {
        removeWebPushDevice(item.id, adminToken).catch(() => {});
      }
    }
  }
  return { sentCount, totalSubs: subs.length, configured: true };
}

async function sendTelegramAlert({ title, body, orderId }) {
  const botToken = (process.env.TELEGRAM_BOT_TOKEN || '').trim();
  const rawChatIds = (process.env.TELEGRAM_CHAT_ID || '').trim();
  const chatIds = rawChatIds.split(',').map(s => s.trim()).filter(Boolean);
  if (!botToken || chatIds.length === 0) {
    return { sent: false, configured: false };
  }
  const link = orderId
    ? `https://alshatri.online/#view=admin&orderId=${encodeURIComponent(orderId)}`
    : 'https://alshatri.online/#view=admin';
  const text = `${title}\n${body}\n\n🔗 فتح الطلب في لوحة التحكم:\n${link}`;
  const results = [];
  for (const chatId of chatIds) {
    try {
      const r = await fetch(`https://api.telegram.org/bot${botToken}/sendMessage`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          chat_id: chatId,
          text,
          disable_web_page_preview: true
        })
      });
      const j = await r.json().catch(() => ({}));
      results.push({ chatId, sent: !!(r.ok && j.ok), status: r.status, error: j.description || null });
    } catch (e) {
      results.push({ chatId, sent: false, error: e.message });
    }
  }
  return {
    sent: results.some(x => x.sent),
    configured: true,
    results
  };
}

async function sendNtfyAlert({ title, body, orderId, urlPath }) {
  const topic = (process.env.NTFY_TOPIC || '').trim();
  const server = (process.env.NTFY_SERVER || 'https://ntfy.sh').trim().replace(/\/+$/, '');
  if (!topic) {
    return { sent: false, configured: false };
  }
  const link = orderId
    ? `https://alshatri.online/#view=admin&orderId=${encodeURIComponent(orderId)}`
    : `https://alshatri.online${urlPath || '/#view=admin'}`;
  try {
    const r = await fetch(server, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        topic,
        title,
        message: body,
        priority: 5,
        tags: ['shopping_bags'],
        click: link,
        actions: [
          {
            action: 'view',
            label: 'فتح لوحة التحكم',
            url: link
          }
        ]
      })
    });
    const j = await r.json().catch(() => ({}));
    return {
      sent: r.ok,
      configured: true,
      status: r.status,
      id: j.id || null,
      error: r.ok ? null : (j.error || `HTTP ${r.status}`)
    };
  } catch (e) {
    return { sent: false, configured: true, error: e.message };
  }
}

async function sendFcmNotification({ token, title, body, orderId }) {
  const accessToken = await getFcmAccessToken();
  if (!accessToken) {
    return { sent: false, reason: 'FCM credentials not configured on server' };
  }

  const messagePayload = {
    message: {
      token,
      notification: { title, body },
      apns: {
        headers: { 'apns-priority': '10' },
        payload: { aps: { sound: 'default', 'content-available': 1 } }
      },
      android: {
        priority: 'HIGH',
        notification: {
          channel_id: 'high_importance_channel',
          notification_priority: 'PRIORITY_MAX',
          visibility: 'PUBLIC',
          sound: 'default',
          icon: '@drawable/ic_launcher',
          color: '#01417E'
        }
      },
      data: {
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
        type: 'order',
        ...(orderId ? { orderId: String(orderId) } : {})
      }
    }
  };

  const res = await fetch(FCM_SEND_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${accessToken}`
    },
    body: JSON.stringify(messagePayload)
  });

  if (!res.ok) {
    const errText = await res.text();
    return { sent: false, status: res.status, error: errText };
  }
  const data = await res.json();
  return { sent: true, messageName: data.name || null };
}

async function notifyForNewOrder({ orderId, itemsCount, adminToken }) {
  // Atomic deduplication check
  const claimed = await claimOrderNotification(orderId, adminToken);
  if (!claimed) {
    return { ok: true, deduplicated: true, skipped: true, orderId };
  }

  const shortId = orderId ? String(orderId).slice(0, 8) : '';
  // Lock-screen privacy: NO customer name/phone/address in notification payload
  const notifTitle = shortId ? `🛍️ طلب جديد #${shortId}` : '🛍️ طلب جديد في المتجر';
  const countNum = Number(itemsCount || 0);
  const notifBody = countNum > 0
    ? `تم استلام طلب جديد (${countNum} أصناف) — اضغط لمراجعة التفاصيل`
    : 'تم استلام طلب جديد — اضغط لمراجعة التفاصيل';

  const [managerTokens, webPushResult, telegramResult, ntfyResult] = await Promise.all([
    getManagerMtokens(),
    sendWebPushToAllManagers({ title: notifTitle, body: notifBody, orderId }, adminToken),
    sendTelegramAlert({ title: notifTitle, body: notifBody, orderId }),
    sendNtfyAlert({ title: notifTitle, body: notifBody, orderId })
  ]);

  const fcmResults = [];
  for (const tok of managerTokens) {
    const resItem = await sendFcmNotification({
      token: tok,
      title: notifTitle,
      body: notifBody,
      orderId
    });
    fcmResults.push(resItem);
  }
  const anyFcmSent = fcmResults.some(r => r.sent);

  return {
    ok: true,
    deduplicated: false,
    orderId,
    managerTokensCount: managerTokens.length,
    fcmSent: anyFcmSent,
    fcmResults,
    webPushResult,
    telegramResult,
    ntfyResult
  };
}

module.exports = async function handler(req, res) {
  setCors(req, res);
  if (req.method === 'OPTIONS') return res.status(204).end();
  const isPollGet = req.method === 'GET' && req.query && req.query.mode === 'poll_new_orders';
  if (req.method !== 'POST' && !isPollGet) {
    return res.status(405).json({ ok: false, error: 'Method not allowed' });
  }

  try {
    const body = isPollGet
      ? { mode: 'poll_new_orders' }
      : (typeof req.body === 'string' ? JSON.parse(req.body || '{}') : (req.body || {}));
    const mode = body.mode || 'new_order';

    // Admin-protected actions: require verified admin Bearer token
    if (['subscribe_push', 'list_devices', 'remove_device', 'test_push'].includes(mode)) {
      const isAdmin = await verifyAdminBearerToken(req);
      if (!isAdmin) {
        return res.status(403).json({ ok: false, error: 'Unauthorized: admin access required' });
      }
      const adminToken = await getFirestoreAdminToken();

      if (mode === 'subscribe_push') {
        const deviceId = await saveWebPushSubscription(body.subscription, body.deviceLabel, adminToken);
        return res.status(200).json({ ok: !!deviceId, deviceId, mode });
      }
      if (mode === 'list_devices') {
        const devices = await getWebPushSubscriptions(adminToken);
        return res.status(200).json({
          ok: true,
          devices: devices.map(d => ({ id: d.id, deviceLabel: d.deviceLabel, updatedAt: d.updatedAt }))
        });
      }
      if (mode === 'remove_device') {
        const removed = await removeWebPushDevice(body.deviceId, adminToken);
        return res.status(200).json({ ok: removed, mode });
      }
      if (mode === 'test_push') {
        const [webPushResult, telegramResult, ntfyResult] = await Promise.all([
          sendWebPushToAllManagers({
            title: '🔔 إشعار تجريبي — الشاطري لمواد البناء',
            body: 'نظام إشعارات الطلبات الفورية يعمل بنجاح على هذا الجهاز.',
            urlPath: '/#view=admin'
          }, adminToken),
          sendTelegramAlert({
            title: '🔔 إشعار تجريبي — الشاطري لمواد البناء',
            body: 'نظام إشعارات الطلبات الفورية يعمل بنجاح وسيصلك تنبيه في الستارة عند كل طلب جديد.'
          }),
          sendNtfyAlert({
            title: '🔔 إشعار تجريبي — الشاطري لمواد البناء',
            body: 'نظام إشعارات الطلبات الفورية يعمل بنجاح وسيصلك تنبيه في الستارة عند كل طلب جديد.',
            urlPath: '/#view=admin'
          })
        ]);
        return res.status(200).json({ ok: true, mode, webPushResult, telegramResult, ntfyResult });
      }
    }

    const adminToken = await getFirestoreAdminToken();

    // Poll recent orders (for detecting Flutter app orders when triggered by cron/watcher)
    if (mode === 'poll_new_orders') {
      const r = await fetch(`${FIRESTORE_BASE}/orders?pageSize=20&orderBy=timestamp%20desc`, {
        headers: adminToken ? { Authorization: `Bearer ${adminToken}` } : {}
      });
      if (!r.ok) return res.status(500).json({ ok: false, error: 'Failed to poll orders' });
      const j = await r.json();
      const cutoff = Date.now() - 30 * 60 * 1000;
      const notified = [];
      for (const doc of (j.documents || [])) {
        const id = doc.name ? doc.name.split('/').pop() : '';
        const tsStr = doc.fields?.timestamp?.stringValue || doc.createTime || '';
        const tsMs = Date.parse(tsStr);
        if (!id || (tsMs && tsMs < cutoff)) continue;
        const itemsCount = (doc.fields?.items?.arrayValue?.values || []).length;
        const result = await notifyForNewOrder({ orderId: id, itemsCount, adminToken });
        if (!result.skipped) notified.push(result);
      }
      return res.status(200).json({ ok: true, mode, checked: (j.documents || []).length, notifiedCount: notified.length, notified });
    }

    const orderId = String(body.orderId || '').trim();

    if (mode === 'status_update') {
      const isAdmin = await verifyAdminBearerToken(req);
      if (!isAdmin) {
        return res.status(403).json({ ok: false, error: 'Unauthorized: admin access required' });
      }
      const targetUid = String(body.userId || '').trim();
      const status = String(body.status || '').trim();
      const note = String(body.confirmationNote || '').trim();
      const reason = String(body.reasonForRejection || '').trim();

      const customerToken = await getUserMtoken(targetUid);
      if (!customerToken) {
        return res.status(200).json({ ok: true, fcmSent: false, reason: 'No customer device token' });
      }

      let message = `تم تحديث حالة طلبك إلى: ${status}`;
      if (status === 'confirmed') {
        message = note
          ? `تم قبول طلبك بنجاح. ملاحظة: ${note}`
          : 'تم قبول طلبك بنجاح. شكراً لك!';
      } else if (status === 'cancelled') {
        message = reason ? `تم رفض طلبك. السبب: ${reason}` : 'تم رفض طلبك';
      } else if (status === 'delivered') {
        message = 'تم توصيل طلبك بنجاح. شكراً لتسوقك من الشاطري لمواد البناء!';
      }

      const fcmResult = await sendFcmNotification({
        token: customerToken,
        title: 'تحديث حالة الطلب',
        body: message,
        orderId
      });

      return res.status(200).json({ ok: true, mode, fcmSent: fcmResult.sent, fcmResult });
    }

    // Default: new_order (verifies orderId exists in Firestore before notifying)
    if (!orderId) {
      return res.status(400).json({ ok: false, error: 'orderId is required' });
    }
    const orderDocRes = await fetch(`${FIRESTORE_BASE}/orders/${encodeURIComponent(orderId)}`, {
      headers: adminToken ? { Authorization: `Bearer ${adminToken}` } : {}
    });
    if (!orderDocRes.ok) {
      return res.status(404).json({ ok: false, error: 'Order not found in Firestore' });
    }
    const orderDoc = await orderDocRes.json();
    const itemsCount = (orderDoc.fields?.items?.arrayValue?.values || []).length;

    const result = await notifyForNewOrder({ orderId, itemsCount, adminToken });
    return res.status(200).json(result);
  } catch (err) {
    console.error('notify-order error:', err);
    return res.status(500).json({ ok: false, error: err.message });
  }
};

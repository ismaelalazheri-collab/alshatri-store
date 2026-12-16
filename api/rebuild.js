/**
 * Optional Auto-Rebuild Webhook for GitHub Actions
 * When called by the Admin Dashboard after adding/editing a product,
 * dispatches the auto-seo-deploy.yml workflow so shatiri-sa.web.app
 * updates static product pages and sitemap.xml automatically.
 *
 * Requires env var GITHUB_TOKEN (Personal Access Token with workflow scope) in Vercel.
 */

const ALLOWED_ORIGINS = [
  'https://alshatri.online',
  'https://shatiri-sa.web.app',
  'https://alshatiri-store-2026.web.app',
  'http://localhost:3000',
  'http://127.0.0.1:3000'
];

const GITHUB_OWNER = process.env.GITHUB_OWNER || 'najeebaslan';
const GITHUB_REPO = process.env.GITHUB_REPO || 'building_materials';
const WORKFLOW_FILE = process.env.GITHUB_WORKFLOW || 'auto-seo-deploy.yml';
const GITHUB_BRANCH = process.env.GITHUB_BRANCH || 'main';

module.exports = async function handler(req, res) {
  const origin = req.headers.origin || '';
  if (ALLOWED_ORIGINS.includes(origin)) {
    res.setHeader('Access-Control-Allow-Origin', origin);
  } else {
    res.setHeader('Access-Control-Allow-Origin', 'https://alshatri.online');
  }
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    return res.status(204).end();
  }

  if (req.method !== 'POST') {
    return res.status(405).json({ ok: false, error: 'Method not allowed' });
  }

  const token = process.env.GITHUB_TOKEN;
  if (!token) {
    return res.status(200).json({
      ok: false,
      configured: false,
      message: 'GITHUB_TOKEN not set in Vercel environment; scheduled GitHub Action will still sync periodically.'
    });
  }

  try {
    const apiUrl = `https://api.github.com/repos/${GITHUB_OWNER}/${GITHUB_REPO}/actions/workflows/${WORKFLOW_FILE}/dispatches`;
    const ghRes = await fetch(apiUrl, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        Accept: 'application/vnd.github+json',
        'User-Agent': 'Shatiri-Share-Proxy',
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({ ref: GITHUB_BRANCH })
    });

    if (!ghRes.ok) {
      const errText = await ghRes.text();
      return res.status(ghRes.status).json({ ok: false, error: errText });
    }

    return res.status(200).json({ ok: true, dispatched: true });
  } catch (err) {
    return res.status(500).json({ ok: false, error: err.message });
  }
};

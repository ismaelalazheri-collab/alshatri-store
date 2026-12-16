// Script to generate sitemap.xml for all Firestore tools
import fs from 'fs';
import path from 'path';

const BASE_URL = 'https://firestore.googleapis.com/v1/projects/building-equipment/databases/(default)/documents/buildingTools';
const CANONICAL_DOMAIN = 'https://alshatri.online';

async function fetchAllTools() {
  let allTools = [];
  let pageToken = '';
  let page = 1;

  console.log('Fetching all tools from Firestore...');

  do {
    const url = new URL(BASE_URL);
    url.searchParams.set('pageSize', '300');
    if (pageToken) {
      url.searchParams.set('pageToken', pageToken);
    }

    const res = await fetch(url.toString());
    if (!res.ok) {
      throw new Error(`Failed to fetch page ${page}: ${res.status} ${res.statusText}`);
    }

    const data = await res.json();
    const docs = data.documents || [];
    console.log(`Page ${page}: received ${docs.length} tools`);

    docs.forEach(doc => {
      const parts = doc.name.split('/');
      const id = parts[parts.length - 1];
      const updateTime = doc.updateTime ? doc.updateTime.split('T')[0] : new Date().toISOString().split('T')[0];
      allTools.push({ id, updateTime });
    });

    pageToken = data.nextPageToken || '';
    page++;
  } while (pageToken);

  console.log(`Total tools fetched: ${allTools.length}`);
  return allTools;
}

async function generate() {
  const tools = await fetchAllTools();
  const today = new Date().toISOString().split('T')[0];

  let xml = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"
        xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
        xsi:schemaLocation="http://www.sitemaps.org/schemas/sitemap/0.9
        http://www.sitemaps.org/schemas/sitemap/0.9/sitemap.xsd">
  <!-- الصفحة الرئيسية للمتجر -->
  <url>
    <loc>${CANONICAL_DOMAIN}/</loc>
    <lastmod>${today}</lastmod>
    <changefreq>daily</changefreq>
    <priority>1.0</priority>
  </url>
`;

  tools.forEach(tool => {
    xml += `  <url>
    <loc>${CANONICAL_DOMAIN}/tool/${encodeURIComponent(tool.id)}/</loc>
    <lastmod>${tool.updateTime || today}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.8</priority>
  </url>
`;
  });

  xml += `</urlset>\n`;

  const outputPath = path.resolve('public/sitemap.xml');
  fs.writeFileSync(outputPath, xml, 'utf8');
  console.log(`Successfully generated ${outputPath} with ${tools.length + 1} URLs!`);
}

generate().catch(err => {
  console.error('Error generating sitemap:', err);
  process.exit(1);
});

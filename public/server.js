/**
 * Fast Local Development Server for Al-Shatiri Store
 * Run using: bun run public/server.js
 */

const port = process.env.PORT || 3000;
const publicDir = import.meta.dir;

console.log(`\n🚀 Starting Al-Shatiri Store local server...`);

Bun.serve({
  port,
  async fetch(req) {
    const url = new URL(req.url);
    let pathname = url.pathname;

    if (pathname === '/') {
      pathname = '/index.html';
    }

    // Handle deep links rewrites matching firebase.json
    if (pathname.startsWith('/tool/')) {
      pathname = '/tool/index.html';
    } else if (pathname.startsWith('/post/')) {
      pathname = '/post/index.html';
    }

    const filePath = `${publicDir}${pathname}`;
    const file = Bun.file(filePath);

    if (await file.exists()) {
      return new Response(file);
    }

    // Fallback to index.html for SPA routing
    const indexFile = Bun.file(`${publicDir}/index.html`);
    if (await indexFile.exists()) {
      return new Response(indexFile);
    }

    return new Response('Not Found', { status: 404 });
  }
});

console.log(`🌐 الموقع يعمل محلياً على الرابط: http://localhost:${port}`);
console.log(`📦 اضغط Ctrl+C لإيقاف الخادم عند الانتهاء.\n`);

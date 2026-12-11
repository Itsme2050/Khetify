const http = require('http');
const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');

const PORT = process.env.PORT || 3000;
const WEB_DIR = path.join(__dirname, 'web');

// Load .env.local if present (for local development)
const envLocalPath = path.join(__dirname, '.env.local');
if (fs.existsSync(envLocalPath)) {
  fs.readFileSync(envLocalPath, 'utf8').split(/\r?\n/).forEach(line => {
    const match = line.match(/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$/);
    if (match && !process.env[match[1]]) {
      process.env[match[1]] = match[2].replace(/^['"]|['"]$/g, '');
    }
  });
}

const MIME_TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.ttf': 'font/ttf'
};

const server = http.createServer((req, res) => {
  console.log(`[${new Date().toLocaleTimeString()}] ${req.method} ${req.url}`);

  // Handle Gemini API Proxy
  if (req.url === '/api/chat' && req.method === 'POST') {
    let body = '';
    req.on('data', chunk => { body += chunk; });
    req.on('end', () => {
      try {
        const payload = JSON.parse(body);
        const apiKey = process.env.GEMINI_API_KEY || process.env.GOOGLE_API_KEY || payload.apiKey;
        
        if (!apiKey) {
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ error: 'API key not configured' }));
          return;
        }
        
        const https = require('https');
        // Primary and fallback Gemini models
        const modelsToTry = ['gemini-1.5-flash', 'gemini-2.0-flash', 'gemini-1.5-pro'];
        
        function tryModel(modelIndex) {
          if (modelIndex >= modelsToTry.length) {
            res.writeHead(500, { 'Content-Type': 'application/json' });
            res.end(JSON.stringify({ error: 'All Gemini models failed or key is invalid' }));
            return;
          }

          const model = modelsToTry[modelIndex];
          const geminiUrl = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`;
          
          const geminiPayload = { contents: payload.contents };
          if (payload.systemInstruction) {
            geminiPayload.systemInstruction = {
              parts: [{ text: payload.systemInstruction }]
            };
          }

          const apiReq = https.request(geminiUrl, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' }
          }, apiRes => {
            const chunks = [];
            apiRes.on('data', c => { chunks.push(c); });
            apiRes.on('end', () => {
              const apiData = Buffer.concat(chunks).toString('utf-8');
              console.log(`[Proxy Response] Model: ${model}, Status: ${apiRes.statusCode}`);
              if (apiRes.statusCode === 200) {
                res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
                res.end(apiData);
              } else if ((apiRes.statusCode === 404 || apiRes.statusCode === 400) && modelIndex < modelsToTry.length - 1) {
                console.log(`[Proxy Response] Trying next fallback model...`);
                tryModel(modelIndex + 1);
              } else {
                res.writeHead(apiRes.statusCode, { 'Content-Type': 'application/json; charset=utf-8' });
                res.end(apiData);
              }
            });
          });

          apiReq.on('error', e => {
            if (modelIndex < modelsToTry.length - 1) {
              tryModel(modelIndex + 1);
            } else {
              res.writeHead(500, { 'Content-Type': 'application/json' });
              res.end(JSON.stringify({ error: 'Failed to contact Gemini API' }));
            }
          });

          apiReq.write(JSON.stringify(geminiPayload));
          apiReq.end();
        }

        tryModel(0);
      } catch (err) {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: 'Invalid payload' }));
      }
    });
    return;
  }

  let filePath = path.join(WEB_DIR, req.url === '/' ? 'index.html' : req.url);

  // Prevent directory traversal
  if (!filePath.startsWith(WEB_DIR)) {
    res.writeHead(403, { 'Content-Type': 'text/plain' });
    res.end('403 Forbidden');
    return;
  }

  fs.stat(filePath, (err, stats) => {
    if (err || !stats.isFile()) {
      // Fallback to index.html for SPA routing
      filePath = path.join(WEB_DIR, 'index.html');
    }

    const ext = path.extname(filePath).toLowerCase();
    const contentType = MIME_TYPES[ext] || 'application/octet-stream';

    fs.readFile(filePath, (err, data) => {
      if (err) {
        res.writeHead(500, { 'Content-Type': 'text/plain' });
        res.end('500 Internal Server Error');
        return;
      }
      res.writeHead(200, { 'Content-Type': contentType });
      res.end(data);
    });
  });
});

server.listen(PORT, () => {
  const url = `http://localhost:${PORT}`;
  console.log('\n==================================================');
  console.log(`🌾  KHETIFY Smart Farming Web App is running!`);
  console.log(`🚀  URL: ${url}`);
  console.log('==================================================\n');

  // Open browser automatically on Windows
  if (process.platform === 'win32') {
    exec(`start ${url}`);
  } else if (process.platform === 'darwin') {
    exec(`open ${url}`);
  } else {
    exec(`xdg-open ${url}`);
  }
});

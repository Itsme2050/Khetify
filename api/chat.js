const https = require('https');

const UNOROUTER_MODELS = [
  'gemini-2.5-flash:free',
  'gemini-2.5-flash-lite:free',
  'gpt-4o-mini:free',
  'llama-3.1-8b:free'
];
const GEMINI_MODELS = ['gemini-1.5-flash', 'gemini-2.0-flash', 'gemini-1.5-pro'];

function httpsJsonPost(url, headers, bodyObj) {
  return new Promise((resolve, reject) => {
    const bodyStr = JSON.stringify(bodyObj);
    const req = https.request(
      url,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Content-Length': Buffer.byteLength(bodyStr),
          ...headers
        }
      },
      res => {
        const chunks = [];
        res.on('data', c => chunks.push(c));
        res.on('end', () => {
          resolve({
            statusCode: res.statusCode,
            body: Buffer.concat(chunks).toString('utf-8')
          });
        });
      }
    );
    req.on('error', reject);
    req.write(bodyStr);
    req.end();
  });
}

function toOpenAIMessages(payload) {
  const messages = [];
  if (payload.systemInstruction) {
    messages.push({ role: 'system', content: payload.systemInstruction });
  }
  const contents = Array.isArray(payload.contents) ? payload.contents : [];
  for (const msg of contents) {
    const text = (msg.parts || []).map(p => p.text || '').join('\n').trim();
    if (!text) continue;
    messages.push({
      role: msg.role === 'model' ? 'assistant' : 'user',
      content: text
    });
  }
  return messages;
}

module.exports = async (req, res) => {
  if (req.method === 'OPTIONS') {
    res.status(204).end();
    return;
  }

  if (req.method !== 'POST') {
    res.status(405).json({ error: 'Method not allowed' });
    return;
  }

  try {
    const payload = typeof req.body === 'string' ? JSON.parse(req.body) : (req.body || {});
    const userKey = payload.apiKey && typeof payload.apiKey === 'string' ? payload.apiKey.trim() : '';
    const unoKey = process.env.UNOROUTER_API_KEY || (userKey.startsWith('sk-') ? userKey : '');
    const geminiKey = process.env.GEMINI_API_KEY || process.env.GOOGLE_API_KEY || (!userKey.startsWith('sk-') ? userKey : '');

    if (!unoKey && !geminiKey) {
      res.status(400).json({ error: 'API key not configured' });
      return;
    }

    if (unoKey) {
      const messages = toOpenAIMessages(payload);
      for (let i = 0; i < UNOROUTER_MODELS.length; i++) {
        const model = UNOROUTER_MODELS[i];
        try {
          const result = await httpsJsonPost(
            'https://api.unorouter.com/v1/chat/completions',
            { Authorization: `Bearer ${unoKey}` },
            { model, messages }
          );

          if (result.statusCode === 200) {
            const parsed = JSON.parse(result.body);
            const text = parsed.choices?.[0]?.message?.content;
            if (text) {
              res.status(200).json({
                candidates: [{ content: { parts: [{ text }] } }]
              });
              return;
            }
          }
          if (i < UNOROUTER_MODELS.length - 1) continue;
          res.status(result.statusCode || 500).setHeader('Content-Type', 'application/json; charset=utf-8').send(result.body);
          return;
        } catch (err) {
          if (i === UNOROUTER_MODELS.length - 1) {
            res.status(500).json({ error: 'Failed to contact UnoRouter API' });
            return;
          }
        }
      }
    }

    for (let i = 0; i < GEMINI_MODELS.length; i++) {
      const model = GEMINI_MODELS[i];
      try {
        const geminiUrl = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${geminiKey}`;
        const geminiPayload = { contents: payload.contents };
        if (payload.systemInstruction) {
          geminiPayload.systemInstruction = { parts: [{ text: payload.systemInstruction }] };
        }
        const result = await httpsJsonPost(geminiUrl, {}, geminiPayload);
        if (result.statusCode === 200) {
          res.status(200).setHeader('Content-Type', 'application/json; charset=utf-8').send(result.body);
          return;
        }
        if ((result.statusCode === 404 || result.statusCode === 400) && i < GEMINI_MODELS.length - 1) {
          continue;
        }
        res.status(result.statusCode).setHeader('Content-Type', 'application/json; charset=utf-8').send(result.body);
        return;
      } catch (err) {
        if (i === GEMINI_MODELS.length - 1) {
          res.status(500).json({ error: 'Failed to contact Gemini API' });
          return;
        }
      }
    }
  } catch (err) {
    res.status(400).json({ error: 'Invalid payload' });
  }
};

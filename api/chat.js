const https = require('https');

const MODELS_TO_TRY = ['gemini-1.5-flash', 'gemini-2.0-flash', 'gemini-1.5-pro'];

function callGemini(model, apiKey, payload) {
  return new Promise((resolve, reject) => {
    const geminiUrl = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`;
    const geminiPayload = { contents: payload.contents };
    if (payload.systemInstruction) {
      geminiPayload.systemInstruction = {
        parts: [{ text: payload.systemInstruction }]
      };
    }

    const bodyStr = JSON.stringify(geminiPayload);
    const apiReq = https.request(
      geminiUrl,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Content-Length': Buffer.byteLength(bodyStr)
        }
      },
      apiRes => {
        const chunks = [];
        apiRes.on('data', c => chunks.push(c));
        apiRes.on('end', () => {
          resolve({
            statusCode: apiRes.statusCode,
            body: Buffer.concat(chunks).toString('utf-8')
          });
        });
      }
    );

    apiReq.on('error', reject);
    apiReq.write(bodyStr);
    apiReq.end();
  });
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
    const apiKey =
      process.env.GEMINI_API_KEY ||
      process.env.GOOGLE_API_KEY ||
      payload.apiKey;

    if (!apiKey) {
      res.status(400).json({ error: 'API key not configured' });
      return;
    }

    for (let i = 0; i < MODELS_TO_TRY.length; i++) {
      const model = MODELS_TO_TRY[i];
      try {
        const result = await callGemini(model, apiKey, payload);
        if (result.statusCode === 200) {
          res.status(200).setHeader('Content-Type', 'application/json; charset=utf-8').send(result.body);
          return;
        }
        if ((result.statusCode === 404 || result.statusCode === 400) && i < MODELS_TO_TRY.length - 1) {
          continue;
        }
        res.status(result.statusCode).setHeader('Content-Type', 'application/json; charset=utf-8').send(result.body);
        return;
      } catch (err) {
        if (i === MODELS_TO_TRY.length - 1) {
          res.status(500).json({ error: 'Failed to contact Gemini API' });
          return;
        }
      }
    }

    res.status(500).json({ error: 'All Gemini models failed or key is invalid' });
  } catch (err) {
    res.status(400).json({ error: 'Invalid payload' });
  }
};

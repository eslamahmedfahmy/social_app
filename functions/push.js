'use strict';

// Topics a client may send to. Anything else is rejected.
const ALLOWED_TOPICS = new Set(['notification']);

function clip(value, max) {
  return typeof value === 'string' ? value.slice(0, max) : '';
}

// Builds an FCM HTTP v1 message from the request body, or returns an error.
function buildMessage(body) {
  if (!body || typeof body !== 'object') {
    return { error: 'invalid body' };
  }
  const topic = clip(body.topic, 64);
  if (!ALLOWED_TOPICS.has(topic)) {
    return { error: 'topic not allowed' };
  }
  const title = clip(body.title, 100);
  const text = clip(body.body, 200);
  if (!title || !text) {
    return { error: 'title and body are required' };
  }
  const data = body.data && typeof body.data === 'object' ? body.data : {};
  return {
    message: {
      topic,
      notification: { title, body: text },
      android: { priority: 'high' },
      data: {
        type: clip(data.type, 32),
        id: clip(data.id, 128),
        name: clip(data.name, 100),
        image: clip(data.image, 500),
      },
    },
  };
}

// Core handler. `admin` is injected so it can be tested without Firebase.
async function handlePush(req, res, admin) {
  if (req.method !== 'POST') {
    res.status(405).json({ error: 'method not allowed' });
    return;
  }
  const header = req.get('Authorization') || '';
  const match = /^Bearer (.+)$/.exec(header);
  if (!match) {
    res.status(401).json({ error: 'missing token' });
    return;
  }
  try {
    await admin.auth().verifyIdToken(match[1]);
  } catch (e) {
    res.status(401).json({ error: 'invalid token' });
    return;
  }
  const built = buildMessage(req.body);
  if (built.error) {
    res.status(400).json({ error: built.error });
    return;
  }
  try {
    const id = await admin.messaging().send(built.message);
    res.status(200).json({ id });
  } catch (e) {
    res.status(500).json({ error: 'send failed' });
  }
}

module.exports = { buildMessage, handlePush, ALLOWED_TOPICS };

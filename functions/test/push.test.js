'use strict';

const test = require('node:test');
const assert = require('node:assert');
const { buildMessage, handlePush } = require('../push');

function fakeRes() {
  return {
    code: null,
    payload: null,
    status(c) { this.code = c; return this; },
    json(p) { this.payload = p; return this; },
  };
}

function fakeReq({ method = 'POST', auth, body } = {}) {
  return { method, body, get: (h) => (h === 'Authorization' ? auth : undefined) };
}

function fakeAdmin({ validToken = 'good', sendFails = false } = {}) {
  const sent = [];
  return {
    sent,
    auth: () => ({
      verifyIdToken: async (t) => {
        if (t !== validToken) throw new Error('bad token');
        return { uid: 'u1' };
      },
    }),
    messaging: () => ({
      send: async (m) => {
        if (sendFails) throw new Error('fcm down');
        sent.push(m);
        return 'projects/p/messages/1';
      },
    }),
  };
}

const goodBody = {
  topic: 'notification',
  title: 'Published a new Post',
  body: 'hello',
  data: { type: 'post', id: 'u1', name: 'Eslam', image: 'https://x/y.png' },
};

test('buildMessage accepts the allowed topic and builds a v1 message', () => {
  const r = buildMessage(goodBody);
  assert.strictEqual(r.error, undefined);
  assert.strictEqual(r.message.topic, 'notification');
  assert.strictEqual(r.message.notification.title, 'Published a new Post');
  assert.strictEqual(r.message.data.name, 'Eslam');
});

test('buildMessage rejects other topics and empty text', () => {
  assert.ok(buildMessage({ ...goodBody, topic: 'admins' }).error);
  assert.ok(buildMessage({ ...goodBody, title: '' }).error);
  assert.ok(buildMessage(null).error);
});

test('buildMessage clips long values', () => {
  const r = buildMessage({ ...goodBody, body: 'x'.repeat(500) });
  assert.strictEqual(r.message.notification.body.length, 200);
});

test('rejects non-POST', async () => {
  const res = fakeRes();
  await handlePush(fakeReq({ method: 'GET' }), res, fakeAdmin());
  assert.strictEqual(res.code, 405);
});

test('rejects missing and invalid tokens, sends nothing', async () => {
  const admin = fakeAdmin();
  let res = fakeRes();
  await handlePush(fakeReq({ body: goodBody }), res, admin);
  assert.strictEqual(res.code, 401);
  res = fakeRes();
  await handlePush(fakeReq({ auth: 'Bearer nope', body: goodBody }), res, admin);
  assert.strictEqual(res.code, 401);
  assert.strictEqual(admin.sent.length, 0);
});

test('sends for a valid token', async () => {
  const admin = fakeAdmin();
  const res = fakeRes();
  await handlePush(fakeReq({ auth: 'Bearer good', body: goodBody }), res, admin);
  assert.strictEqual(res.code, 200);
  assert.strictEqual(admin.sent.length, 1);
});

test('returns 400 for a bad topic and 500 when FCM fails', async () => {
  let res = fakeRes();
  await handlePush(fakeReq({ auth: 'Bearer good', body: { ...goodBody, topic: 'x' } }), res, fakeAdmin());
  assert.strictEqual(res.code, 400);
  res = fakeRes();
  await handlePush(fakeReq({ auth: 'Bearer good', body: goodBody }), res, fakeAdmin({ sendFails: true }));
  assert.strictEqual(res.code, 500);
});

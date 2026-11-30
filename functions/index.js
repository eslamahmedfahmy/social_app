'use strict';

const admin = require('firebase-admin');
const { onRequest } = require('firebase-functions/v2/https');
const { handlePush } = require('./push');

admin.initializeApp();

// POST with `Authorization: Bearer <Firebase ID token>`.
// Sends a push to an allowed topic using FCM HTTP v1 (service account).
exports.sendPush = onRequest({ cors: false }, (req, res) =>
  handlePush(req, res, admin)
);

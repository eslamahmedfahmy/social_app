import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// URL of the deployed `sendPush` Cloud Function.
///
/// Pass it at build time, it is not stored in the repo:
/// `flutter run --dart-define=PUSH_FUNCTION_URL=https://<region>-<project>.cloudfunctions.net/sendPush`
const String pushFunctionUrl = String.fromEnvironment('PUSH_FUNCTION_URL');

/// Returns the current user's Firebase ID token, or null when signed out.
typedef IdTokenProvider = Future<String?> Function();

Future<String?> _firebaseIdToken() async =>
    FirebaseAuth.instance.currentUser?.getIdToken();

/// Asks the Cloud Function to push a notification to the `notification` topic.
///
/// The app holds no FCM server key. The function checks the caller's Firebase
/// ID token and sends the message with the Admin SDK (FCM HTTP v1).
/// Returns true when the function accepted the request.
Future<bool> sendNotify({
  required String to,
  required String title,
  required String message,
  required String userId,
  required String name,
  required String image,
  http.Client? client,
  IdTokenProvider? idToken,
  String? url,
}) async {
  final endpoint = url ?? pushFunctionUrl;
  if (endpoint.isEmpty) {
    debugPrint('Push skipped: PUSH_FUNCTION_URL is not set.');
    return false;
  }
  final token = await (idToken ?? _firebaseIdToken)();
  if (token == null) {
    debugPrint('Push skipped: no signed-in user.');
    return false;
  }
  final httpClient = client ?? http.Client();
  try {
    final response = await httpClient.post(
      Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'topic': to.replaceFirst('/topics/', ''),
        'title': title,
        'body': message,
        'data': {
          'type': 'post',
          'id': userId,
          'name': name,
          'image': image,
        },
      }),
    );
    final ok = response.statusCode >= 200 && response.statusCode < 300;
    if (!ok) debugPrint('Push request failed: ${response.statusCode}');
    return ok;
  } catch (e) {
    debugPrint('Push request error: $e');
    return false;
  } finally {
    if (client == null) httpClient.close();
  }
}

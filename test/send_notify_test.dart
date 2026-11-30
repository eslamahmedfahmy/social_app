import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:social_app/shared/network/remote/sen_notify.dart';

Future<bool> call({
  required http.Client client,
  Future<String?> Function()? token,
  String? url = 'https://example.test/sendPush',
}) =>
    sendNotify(
      to: '/topics/notification',
      title: 'Published a new Post',
      message: 'hello',
      userId: 'u1',
      name: 'Eslam',
      image: 'img',
      client: client,
      idToken: token ?? () async => 'id-token',
      url: url,
    );

void main() {
  test('posts to the function with a bearer ID token and no server key',
      () async {
    late http.Request seen;
    final client = MockClient((request) async {
      seen = request;
      return http.Response('{"id":"1"}', 200);
    });
    expect(await call(client: client), isTrue);
    expect(seen.url.toString(), 'https://example.test/sendPush');
    expect(seen.headers['Authorization'], 'Bearer id-token');
    final body = jsonDecode(seen.body) as Map<String, dynamic>;
    expect(body['topic'], 'notification');
    expect(body['title'], 'Published a new Post');
    expect((body['data'] as Map)['name'], 'Eslam');
    expect(seen.body.contains('AAAA'), isFalse);
  });

  test('returns false on a server error', () async {
    final client = MockClient((_) async => http.Response('nope', 500));
    expect(await call(client: client), isFalse);
  });

  test('returns false and sends nothing when the URL is not set', () async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return http.Response('', 200);
    });
    expect(await call(client: client, url: ''), isFalse);
    expect(calls, 0);
  });

  test('returns false and sends nothing when signed out', () async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return http.Response('', 200);
    });
    expect(await call(client: client, token: () async => null), isFalse);
    expect(calls, 0);
  });

  test('returns false when the network call throws', () async {
    final client = MockClient((_) async => throw Exception('offline'));
    expect(await call(client: client), isFalse);
  });
}

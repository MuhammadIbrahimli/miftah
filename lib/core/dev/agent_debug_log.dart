import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Временный debug-логер сессии 9dbf20. Не логирует секреты.
void agentDebugLog({
  required String location,
  required String message,
  required String hypothesisId,
  Map<String, Object?> data = const {},
}) {
  // #region agent log
  final payload = jsonEncode({
    'sessionId': '9dbf20',
    'runId': 'run1',
    'hypothesisId': hypothesisId,
    'location': location,
    'message': message,
    'data': data,
    'timestamp': DateTime.now().millisecondsSinceEpoch,
  });
  debugPrint('AGENT_DEBUG $payload');
  unawaited(_postAgentDebugLog(payload));
  // #endregion
}

Future<void> _postAgentDebugLog(String payload) async {
  const urls = <String>[
    'http://127.0.0.1:7844/ingest/a4101917-affa-448d-a4e8-b1f1f6066565',
    'http://192.168.100.71:7844/ingest/a4101917-affa-448d-a4e8-b1f1f6066565',
  ];
  final bytes = utf8.encode(payload);
  for (final url in urls) {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
      final request = await client.postUrl(Uri.parse(url));
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set('X-Debug-Session-Id', '9dbf20');
      request.add(bytes);
      await request.close().timeout(const Duration(seconds: 2));
    } catch (_) {
      // Телефон может не достучаться до ingest — UI всё равно покажет ошибку.
    } finally {
      client?.close(force: true);
    }
  }
}

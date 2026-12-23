import 'dart:convert';

import 'package:universal_html/html.dart' as html;

/// Which room this browser tab is in, and the secret that lets it come back.
class RoomSession {
  final String joinId;
  final int userId;
  final String token;

  const RoomSession({required this.joinId, required this.userId, required this.token});

  factory RoomSession.fromJson(Map<String, dynamic> json) =>
      RoomSession(joinId: json['joinId'], userId: json['userId'], token: json['token']);

  Map<String, dynamic> toJson() => {'joinId': joinId, 'userId': userId, 'token': token};
}

/// Kept in session storage: it survives a refresh, and each tab has its own.
class SessionStore {
  static const _key = 'room_session';

  static RoomSession? read() {
    final saved = html.window.sessionStorage[_key];
    if (saved == null) return null;
    try {
      return RoomSession.fromJson(jsonDecode(saved));
    } catch (_) {
      clear();
      return null;
    }
  }

  static void save(RoomSession session) => html.window.sessionStorage[_key] = jsonEncode(session.toJson());

  static void clear() => html.window.sessionStorage.remove(_key);
}

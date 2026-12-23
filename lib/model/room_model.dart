class RoomModel {
  final String roomName;
  final String joinId;
  final List<String> links;
  final String linkRound;
  final int round;
  final bool revealCard;
  final Awards? awards;
  final List<User> users;

  const RoomModel({
    required this.roomName,
    required this.joinId,
    required this.links,
    required this.linkRound,
    required this.round,
    required this.revealCard,
    required this.awards,
    required this.users,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      roomName: json['roomName'] ?? '',
      joinId: json['joinId'],
      links: List<String>.from(json['links']),
      linkRound: json['linkRound'] ?? '',
      round: json['round'],
      revealCard: json['revealCard'],
      awards: json['awards'] == null ? null : Awards.fromJson(Map<String, dynamic>.from(json['awards'])),
      users: [for (final user in json['users']) User.fromJson(Map<String, dynamic>.from(user))],
    );
  }

  User? userById(int? id) {
    for (final user in users) {
      if (user.userId == id) return user;
    }
    return null;
  }
}

/// Given after the reveal: the first person to settle on a number, and
/// whoever is closest to the average.
class Awards {
  final int fastest;
  final List<int> closest;

  const Awards({required this.fastest, required this.closest});

  factory Awards.fromJson(Map<String, dynamic> json) =>
      Awards(fastest: json['fastest'], closest: List<int>.from(json['closest']));
}

class User {
  final int userId;
  final String userName;
  final String position;

  /// "-" before voting. The server hides the real vote until the reveal.
  final String vote;
  final String imgSelect;
  final bool online;

  const User({
    required this.userId,
    required this.userName,
    required this.position,
    required this.vote,
    required this.imgSelect,
    this.online = true,
  });

  bool get isHost => position == 'host';
  bool get hasVoted => vote != '-';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'],
      userName: json['userName'] ?? '',
      position: json['position'],
      vote: json['vote'],
      imgSelect: json['imgSelect'] ?? '',
      online: json['online'] ?? true,
    );
  }
}

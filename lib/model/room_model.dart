class RoomModel {
  String roomName;
  String joinId;
  List<String> links;
  String linkRound;
  int round;
  bool revealCard;
  List<User> users;

  RoomModel({
    required this.roomName,
    required this.joinId,
    required this.links,
    required this.linkRound,
    required this.round,
    required this.revealCard,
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
      users: List<User>.from(json['users'].map((user) => User.fromJson(user))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomName': roomName,
      'joinId': joinId,
      'links': links,
      'linkRound': linkRound,
      'round': round,
      'revealCard': revealCard,
      'users': users.map((user) => user.toJson()).toList(),
    };
  }
}

class User {
  int userId;
  String userName;
  String position;
  String vote;
  String imgSelect;

  User({
    required this.userId,
    required this.userName,
    required this.position,
    required this.vote,
    required this.imgSelect,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'],
      userName: json['userName'] ?? '',
      position: json['position'],
      vote: json['vote'],
      imgSelect: json['imgSelect'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'position': position,
      'vote': vote,
      'imgSelect': imgSelect,
    };
  }
}

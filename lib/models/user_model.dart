import 'package:chat/utils/constants.dart';

class UserModel {
  String uid;
  String name;
  String phoneNumber;
  String image;
  String token;
  String aboutMe;
  String lastSeen;
  String createdAt;
  bool isOnline;
  List<String> friendsUIDS;
  List<String> friendsRequestsUIDS;
  List<String> sentFriendRequestsUIDs;
  UserModel({
    required this.uid,
    required this.name,
    required this.phoneNumber,
    required this.image,
    required this.token,
    required this.aboutMe,
    required this.lastSeen,
    required this.createdAt,
    required this.isOnline,
    required this.friendsUIDS,
    required this.friendsRequestsUIDS,
    required this.sentFriendRequestsUIDs,
  });
// from map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map[Constants.uid] ?? '',
      name: map[Constants.name] ?? '',
      phoneNumber: map[Constants.phoneNumber] ?? '',
      image: map[Constants.image] ?? '',
      token: map[Constants.token] ?? '',
      aboutMe: map[Constants.aboutMe] ?? '',
      lastSeen: map[Constants.lastSeen] ?? '',
      createdAt: map[Constants.createdAt] ?? '',
      isOnline: map[Constants.isOnline] ?? false,
      friendsUIDS: List<String>.from(map[Constants.friendsUIDs] ?? []),
      friendsRequestsUIDS:
          List<String>.from(map[Constants.friendRequestsUIDs] ?? []),
      sentFriendRequestsUIDs:
          List<String>.from(map[Constants.sentFriendRequestsUIDs] ?? []),
    );
  }
// to map
  Map<String, dynamic> toMap() {
    return {
      Constants.uid: uid,
      Constants.name: name,
      Constants.phoneNumber: phoneNumber,
      Constants.image: image,
      Constants.token: token,
      Constants.aboutMe: aboutMe,
      Constants.lastSeen: lastSeen,
      Constants.createdAt: createdAt,
      Constants.isOnline: isOnline,
      Constants.friendsUIDs: friendsUIDS,
      Constants.friendRequestsUIDs: friendsRequestsUIDS,
      Constants.sentFriendRequestsUIDs: sentFriendRequestsUIDs,
    };
  }
}

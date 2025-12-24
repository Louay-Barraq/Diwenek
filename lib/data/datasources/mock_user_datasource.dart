import 'dart:math';
import '../../../domain/entities/user_entity.dart';

// Mock data store
final Map<String, UserEntity> _usersDb = {
  'user1': const UserEntity(
    id: 'user1',
    name: 'أحمد الشاعر',
    handle: 'ahmed_poet',
    totalLikes: 128,
    totalCollections: 5,
    totalCards: 24,
  ),
};

abstract class UserDataSource {
  Future<UserEntity> getUserProfile(String userId);
  Future<void> updateUserProfile(UserEntity user);
}

class MockUserDataSource implements UserDataSource {
  final _random = Random();

  @override
  Future<UserEntity> getUserProfile(String userId) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    final user = _usersDb[userId];
    if (user == null) {
      throw Exception('User not found');
    }
    return user;
  }

  @override
  Future<void> updateUserProfile(UserEntity user) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    if (!_usersDb.containsKey(user.id)) {
      throw Exception('User not found for update');
    }
    _usersDb[user.id] = user;
  }
}

// Add copyWith method to UserEntity
extension UserEntityCopyWith on UserEntity {
  UserEntity copyWith({
    String? id,
    String? name,
    String? handle,
    int? totalLikes,
    int? totalCollections,
    int? totalCards,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      handle: handle ?? this.handle,
      totalLikes: totalLikes ?? this.totalLikes,
      totalCollections: totalCollections ?? this.totalCollections,
      totalCards: totalCards ?? this.totalCards,
    );
  }
}

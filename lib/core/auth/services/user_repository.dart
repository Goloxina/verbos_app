import '../models/access_grant.dart';
import '../models/user_profile.dart';

abstract class UserRepository {
  Future<UserProfile?> loadProfile(String uid);

  Future<void> createProfile(UserProfile profile);

  Future<void> updateProfile(UserProfile profile);

  Future<List<UserProfile>> loadProfiles();
}

abstract class AccessGrantRepository {
  Future<AccessGrant?> loadAccessGrant(String uid);
}

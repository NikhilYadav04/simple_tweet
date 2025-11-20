class AppwriteConstants {
  static const String databaseId = '691dd7550039147ee15b';
  static const String projectId = '691d9d9f00181574ba1a';
  static const String endPoint = 'http://10.0.2.2/v1';
  static const String imageEndPoint = 'http://localhost/v1';

  static const String usersCollection = 'users';
  static const String tweetsCollection = 'tweets';
  static const String notificationsCollection = 'notifications';

  static const String imagesBucket = '691ea64d000196a34ff2';

  static String imageUrl(String imageId) =>
      '$endPoint/storage/buckets/$imagesBucket/files/$imageId/view?project=$projectId&mode=admin';
}

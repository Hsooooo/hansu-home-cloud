/// App-wide constants and configuration
class AppConfig {
  // Replace with your actual PocketBase server URL
  // During development, use localhost. After setting up Cloudflare Tunnel,
  // replace with your domain (e.g., https://cloud.yourdomain.com)
  static const String pocketbaseUrl = 'http://127.0.0.1:8090';

  // Collection names in PocketBase
  static const String photosCollection = 'photos';
  static const String usersCollection = 'users';
}

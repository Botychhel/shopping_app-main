class AppConstants {
  static const String appName = 'Shopping App';
  static const String appVersion = '1.0.0';
  
  // Colors
  static const primaryColor = 0xFFfd6f3e;
  static const backgroundColor = 0xfff2f2f2;
  static const textColor = 0xFF000000;
  static const secondaryTextColor = 0xFF666666;
  
  // Firebase Collections
  static const usersCollection = 'users';
  static const productsCollection = 'products';
  static const ordersCollection = 'orders';
  static const adminCollection = 'Admin';
  
  
  // Image Service
  static const imageServiceBaseUrl = 'http://10.0.2.2:5001/api';
  
  // Shared Preferences Keys
  static const userIdKey = 'USERKEY';
  static const userNameKey = 'USERNAMEKEY';
  static const userEmailKey = 'USEREMAILKEY';
  static const userImageKey = 'USERIMAGEKEY';
  static const isAdminKey = 'isAdmin';
  static const adminNameKey = 'adminName';
  static const isLoggedInKey = 'isLoggedIn';
}
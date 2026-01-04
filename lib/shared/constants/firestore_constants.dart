class FirestoreConstants {
  static const users = 'users';
  static const products = 'products';
  static const orders = 'orders';
  static const admin = 'Admin';
  static const categories = 'categories';
  
  // User fields
  static const userName = 'name';
  static const userEmail = 'email';
  static const userPhone = 'phone';
  static const userAddress = 'address';
  static const userImage = 'imageUrl';
  static const userCreatedAt = 'createdAt';
  static const userUpdatedAt = 'updatedAt';
  
  // Product fields
  static const productName = 'name';
  static const productPrice = 'price';
  static const productDescription = 'description';
  static const productCategory = 'category';
  static const productImage = 'imageUrl';
  static const productStatus = 'status';
  static const productCreatedAt = 'createdAt';
  static const productUpdatedAt = 'updatedAt';
  static const productAddedBy = 'addedBy';
  static const productHasImages = 'hasImages';
  
  // Order fields
  static const orderUserId = 'userId';
  static const orderItems = 'items';
  static const orderTotal = 'totalAmount';
  static const orderDate = 'orderDate';
  static const orderStatus = 'status';
  static const orderShippingAddress = 'shippingAddress';
  static const orderPaymentMethod = 'paymentMethod';
}
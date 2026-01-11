class StockImagesService {
  static const List<String> beautyProductImages = [
    'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1564424224827-cd24b8915874?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1571781926291-c477ebfd024b?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1535585209827-a15fcdbc4c2d?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1583394838336-acd977736f90?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1487174244970-cd18784bb4a4?w=400&h=400&fit=crop',
    'https://images.unsplash.com/photo-1586495777744-4413f21062fa?w=400&h=400&fit=crop',
  ];

  static const List<String> salonImages = [
    'https://images.unsplash.com/photo-1562322140-8baeececf3df?w=600&h=400&fit=crop',
    'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=600&h=400&fit=crop',
    'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=600&h=400&fit=crop',
    'https://images.unsplash.com/photo-1633681926022-84c23e8cb2d6?w=600&h=400&fit=crop',
    'https://images.unsplash.com/photo-1607779097040-26e80aa78e66?w=600&h=400&fit=crop',
    'https://images.unsplash.com/photo-1600948836101-f9ffda59d250?w=600&h=400&fit=crop',
    'https://images.unsplash.com/photo-1522337660859-02fbefca4702?w=600&h=400&fit=crop',
    'https://images.unsplash.com/photo-1590736969955-71cc94901144?w=600&h=400&fit=crop',
  ];

  static const List<String> profileImages = [
    'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=200&h=200&fit=crop',
    'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200&h=200&fit=crop',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&h=200&fit=crop',
    'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200&h=200&fit=crop',
    'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=200&h=200&fit=crop',
    'https://images.unsplash.com/photo-1554151228-14d9def656e4?w=200&h=200&fit=crop',
  ];

  /// Get a stock image URL for a product based on index
  static String getProductImage(int index) {
    return beautyProductImages[index % beautyProductImages.length];
  }

  /// Get a stock image URL for a salon based on index
  static String getSalonImage(int index) {
    return salonImages[index % salonImages.length];
  }

  /// Get a stock image URL for a profile based on index
  static String getProfileImage(int index) {
    return profileImages[index % profileImages.length];
  }

  /// Get a random product image
  static String getRandomProductImage() {
    return (beautyProductImages..shuffle()).first;
  }

  /// Get a random salon image
  static String getRandomSalonImage() {
    return (salonImages..shuffle()).first;
  }

  /// Get a random profile image
  static String getRandomProfileImage() {
    return (profileImages..shuffle()).first;
  }
}
/// Local, in-memory product repository used by the offline demo.
///
/// Its public API mirrors the former backend provider so the GetX controllers
/// and existing product-management UI do not need to know whether a backend is
/// available.
class AdminProductProvider {
  static final List<Map<String, dynamic>> _products = [
    _product(
      id: 1,
      name: 'Phone ( 4a )',
      description: 'High performance smartphone with transparent back design.',
      category: 'Phones',
      price: 299.0,
      stockQuantity: 100,
      sku: 'PHONE-4A',
      imageUrls: ['assets/images/phone_4a.png'],
    ),
    _product(
      id: 2,
      name: 'Phone ( 4b )',
      description: 'Flagship smartphone with advanced camera setup.',
      category: 'Phones',
      price: 499.0,
      stockQuantity: 50,
      sku: 'PHONE-4B',
      imageUrls: ['assets/images/phone_4b.png'],
    ),
    _product(
      id: 3,
      name: 'CMF Watch 3 Pro',
      description: 'Smartwatch with AMOLED display, GPS, and health tracking.',
      category: 'Accessories',
      price: 99.0,
      stockQuantity: 60,
      sku: 'CMF-WATCH-3PRO',
      imageUrls: ['assets/images/phone_4a_pro.png'],
    ),
    _product(
      id: 4,
      name: 'CMF Headphone Pro',
      description: 'Active noise cancelling wireless over-ear headphones.',
      category: 'Audios',
      price: 79.0,
      stockQuantity: 45,
      sku: 'CMF-HEADPHONE-PRO',
      imageUrls: ['assets/images/phone_3a_lite.png'],
    ),
    _product(
      id: 5,
      name: 'Phone ( 4a ) Pro',
      description: 'Pro tier smartphone with peak performance.',
      category: 'Phones',
      price: 519.0,
      stockQuantity: 30,
      sku: 'PHONE-4APRO',
      imageUrls: ['assets/images/phone_4a_pro.png'],
    ),
    _product(
      id: 6,
      name: 'Phone ( 3a ) Lite',
      description: 'Lightweight smartphone with essential features.',
      category: 'Phones',
      price: 199.0,
      stockQuantity: 80,
      sku: 'PHONE-3ALITE',
      imageUrls: ['assets/images/phone_3a_lite.png'],
    ),
  ];

  static int _nextId = 7;

  static Map<String, dynamic> _product({
    required int id,
    required String name,
    required String description,
    required String category,
    required double price,
    required int stockQuantity,
    required String sku,
    required List<String> imageUrls,
  }) => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'price': price,
    'stockQuantity': stockQuantity,
    'sku': sku,
    'imageUrls': imageUrls,
    'status': 'active',
  };

  Future<dynamic> getProducts() async => _copyList();
  Future<dynamic> getProduct(int id) async => _copy(_byId(id));

  Future<dynamic> createProduct(Map<String, dynamic> data) async {
    final product = <String, dynamic>{
      ...data,
      'id': _nextId++,
      'status': data['status'] ?? 'active',
      'imageUrls': List<String>.from(data['imageUrls'] as List? ?? const []),
    };
    _products.add(product);
    return _copy(product);
  }

  Future<dynamic> updateProduct(int id, Map<String, dynamic> data) async {
    final product = _byId(id);
    product.addAll(data);
    if (data['imageUrls'] is List) {
      product['imageUrls'] = List<String>.from(data['imageUrls'] as List);
    }
    return _copy(product);
  }

  Future<void> deleteProduct(int id) async {
    _products.removeWhere((product) => product['id'] == id);
  }

  Future<dynamic> addProductImage({
    required int id,
    required List<int> fileBytes,
    required String filename,
    int sortOrder = 0,
  }) async {
    final product = _byId(id);
    final images = List<String>.from(product['imageUrls'] as List? ?? const []);
    // The demo does not upload file bytes; a bundled image keeps the UI filled.
    images.add('assets/images/phone_4a.png');
    product['imageUrls'] = images;
    return {'imageUrl': images.last};
  }

  Future<void> deleteImage(int id, int imageId) async {
    final product = _byId(id);
    final images = List<String>.from(product['imageUrls'] as List? ?? const []);
    if (images.length > 1) {
      images.removeLast();
    }
    product['imageUrls'] = images;
  }

  Future<dynamic> addVariant(int id, Map<String, dynamic> data) async => data;
  Future<dynamic> updateVariant(
    int id,
    int variantId,
    Map<String, dynamic> data,
  ) async => data;

  Future<dynamic> updateStatus(int id, Map<String, dynamic> data) async {
    final product = _byId(id);
    product['status'] = data['status'] ?? product['status'];
    return _copy(product);
  }

  Map<String, dynamic> _byId(int id) => _products.firstWhere(
    (product) => product['id'] == id,
    orElse: () => throw StateError('Mock product $id was not found'),
  );

  Map<String, dynamic> _copy(Map<String, dynamic> product) => {
    ...product,
    'imageUrls': List<String>.from(product['imageUrls'] as List? ?? const []),
  };

  List<Map<String, dynamic>> _copyList() => _products.map(_copy).toList();
}

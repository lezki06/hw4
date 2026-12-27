class Product {
  final String barcodeNo;
  final String productName;
  final String category;
  final double unitPrice;
  final int taxRate;
  final double price;
  final int? stockInfo;

  const Product({
    required this.barcodeNo,
    required this.productName,
    required this.category,
    required this.unitPrice,
    required this.taxRate,
    required this.price,
    this.stockInfo,
  });

  /// Calculates total price from [unitPrice] and [taxRate] percentage,
  /// rounded to 2 decimal places.
  static double calculatePrice(double unitPrice, int taxRate) {
    final raw = unitPrice * (1 + (taxRate / 100.0));
    return double.parse(raw.toStringAsFixed(2));
  }

  Map<String, Object?> toMap() {
    return {
      'BarcodeNo': barcodeNo.trim(),
      'ProductName': productName.trim(),
      'Category': category.trim(),
      'UnitPrice': unitPrice,
      'TaxRate': taxRate,
      'Price': price,
      'StockInfo': stockInfo,
    };
  }

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      barcodeNo: map['BarcodeNo'] as String,
      productName: map['ProductName'] as String,
      category: map['Category'] as String,
      unitPrice: (map['UnitPrice'] as num).toDouble(),
      taxRate: (map['TaxRate'] as num).toInt(),
      price: (map['Price'] as num).toDouble(),
      stockInfo: map['StockInfo'] == null
          ? null
          : (map['StockInfo'] as num).toInt(),
    );
  }

  Product copyWith({
    String? barcodeNo,
    String? productName,
    String? category,
    double? unitPrice,
    int? taxRate,
    double? price,
    int? stockInfo,
    bool clearStockInfo = false,
  }) {
    return Product(
      barcodeNo: barcodeNo ?? this.barcodeNo,
      productName: productName ?? this.productName,
      category: category ?? this.category,
      unitPrice: unitPrice ?? this.unitPrice,
      taxRate: taxRate ?? this.taxRate,
      price: price ?? this.price,
      stockInfo: clearStockInfo ? null : (stockInfo ?? this.stockInfo),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product &&
        other.barcodeNo == barcodeNo &&
        other.productName == productName &&
        other.category == category &&
        other.unitPrice == unitPrice &&
        other.taxRate == taxRate &&
        other.price == price &&
        other.stockInfo == stockInfo;
  }

  @override
  int get hashCode => Object.hash(
        barcodeNo,
        productName,
        category,
        unitPrice,
        taxRate,
        price,
        stockInfo,
      );

  @override
  String toString() {
    return 'Product(barcodeNo: $barcodeNo, productName: $productName, '
        'category: $category, unitPrice: $unitPrice, taxRate: $taxRate, '
        'price: $price, stockInfo: $stockInfo)';
  }
}

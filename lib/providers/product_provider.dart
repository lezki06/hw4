import 'package:flutter/foundation.dart';

import '../database/product_dao.dart';
import '../models/product.dart';

class ProductValidationException implements Exception {
  final String message;

  const ProductValidationException(this.message);

  @override
  String toString() => message;
}

class ProductProvider extends ChangeNotifier {
  final ProductDao _dao;

  ProductProvider({ProductDao? dao}) : _dao = dao ?? ProductDao();

  List<Product> _products = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _highlightedBarcode;
  String? _activeSearchBarcode;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get highlightedBarcode => _highlightedBarcode;
  String? get activeSearchBarcode => _activeSearchBarcode;

  Product? get highlightedProduct {
    if (_highlightedBarcode == null) return null;
    for (final product in _products) {
      if (product.barcodeNo == _highlightedBarcode) {
        return product;
      }
    }
    return null;
  }

  /// Returns products for the grid, placing any highlighted search match first
  /// so it is immediately visible at the top without scrolling.
  List<Product> get displayedProducts {
    if (_highlightedBarcode == null) {
      return products;
    }
    final matched = <Product>[];
    final others = <Product>[];
    for (final product in _products) {
      if (product.barcodeNo == _highlightedBarcode) {
        matched.add(product);
      } else {
        others.add(product);
      }
    }
    return List.unmodifiable([...matched, ...others]);
  }

  /// Loads all persisted products from SQLite `ProductTable`.
  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _dao.getAllProducts();
    } catch (e) {
      _errorMessage = 'Failed to load products: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Queries the database for [barcodeNo].
  /// - If found: highlights the matching product in the grid and returns it.
  /// - If not found: clears highlight and returns `null` so the UI can ask to add it.
  Future<Product?> searchByBarcode(String barcodeNo) async {
    final trimmed = barcodeNo.trim();
    if (trimmed.isEmpty) {
      clearSearch();
      return null;
    }

    _errorMessage = null;
    _activeSearchBarcode = trimmed;

    final found = await _dao.getProductByBarcode(trimmed);
    _products = await _dao.getAllProducts();

    if (found != null) {
      _highlightedBarcode = found.barcodeNo;
    } else {
      _highlightedBarcode = null;
    }

    notifyListeners();
    return found;
  }

  /// Clears active barcode search and row highlight.
  void clearSearch() {
    _highlightedBarcode = null;
    _activeSearchBarcode = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Validates and inserts a new [product], then refreshes state.
  /// Throws [DuplicateBarcodeException] if the barcode already exists, or
  /// [ProductValidationException] if fields violate constraints.
  Future<void> addProduct(Product product) async {
    _validateProduct(product);
    _errorMessage = null;

    await _dao.insertProduct(product);
    _products = await _dao.getAllProducts();
    _highlightedBarcode = product.barcodeNo.trim();
    notifyListeners();
  }

  /// Validates and updates an existing [product], then refreshes state.
  Future<void> updateProduct(Product product) async {
    _validateProduct(product);
    _errorMessage = null;

    await _dao.updateProduct(product);
    _products = await _dao.getAllProducts();
    _highlightedBarcode = product.barcodeNo.trim();
    notifyListeners();
  }

  /// Deletes the product with [barcodeNo] and refreshes state.
  Future<void> deleteProduct(String barcodeNo) async {
    final trimmed = barcodeNo.trim();
    _errorMessage = null;

    await _dao.deleteProduct(trimmed);
    if (_highlightedBarcode == trimmed) {
      _highlightedBarcode = null;
    }
    if (_activeSearchBarcode == trimmed) {
      _activeSearchBarcode = null;
    }
    _products = await _dao.getAllProducts();
    notifyListeners();
  }

  void _validateProduct(Product product) {
    if (product.barcodeNo.trim().isEmpty) {
      throw const ProductValidationException('Barcode number cannot be empty.');
    }
    if (product.productName.trim().isEmpty) {
      throw const ProductValidationException('Product name cannot be empty.');
    }
    if (product.category.trim().isEmpty) {
      throw const ProductValidationException('Category cannot be empty.');
    }
    if (product.unitPrice < 0) {
      throw const ProductValidationException('Unit price cannot be negative.');
    }
    if (product.taxRate < 0) {
      throw const ProductValidationException('Tax rate cannot be negative.');
    }
    if (product.price < 0) {
      throw const ProductValidationException('Price cannot be negative.');
    }
    if (product.stockInfo != null && product.stockInfo! < 0) {
      throw const ProductValidationException('Stock info cannot be negative.');
    }
  }
}

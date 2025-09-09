import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  // Base URL de tu API (ajústalo si cambia el puerto)
  final String baseUrl = "https://localhost:7059/Product";

  /// Obtener todos los productos
  Future<List<Product>> getProducts() async {
    final response = await http.get(Uri.parse('$baseUrl/GetProducts'));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar productos: ${response.statusCode}');
    }
  }

  /// Obtener productos filtrados por parámetro
  Future<List<Product>> getProductsByParameter(String param) async {
    final response = await http.get(
      Uri.parse('$baseUrl/GetProductsByParameter?param=$param'),
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Error al filtrar productos: ${response.statusCode}');
    }
  }

  /// Crear un nuevo producto
  Future<void> createProduct(Product product) async {
    final response = await http.post(
      Uri.parse('$baseUrl/CreateProduct'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al crear producto: ${response.statusCode}');
    }
  }

  /// Actualizar un producto
  Future<void> updateProduct(Product product) async {
    final response = await http.post(
      Uri.parse('$baseUrl/UpdateProduct'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al actualizar producto: ${response.statusCode}');
    }
  }

  /// Eliminar un producto por id
  Future<void> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Error al eliminar producto: ${response.statusCode}');
    }
  }
}

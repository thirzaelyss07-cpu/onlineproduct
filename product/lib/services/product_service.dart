import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductService {
  // URL utama dari API
  static const String apiUrl = 'https://fakestoreapi.com/products';

  // Method untuk mengambil data pengguna dari API
  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      // Mengecek apakah request berhasil
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);

        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        // Jika gagal (status bukan 200), tampilkan pesan error
        throw Exception('Gagal mengambil data produk');
      }
    } catch (e) {
      // Menangani kesalahan lain (misalnya koneksi internet terputus)
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}

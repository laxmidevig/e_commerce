// import 'dart:convert';
// import 'package:e_commerce/model/product_model.dart';
// import 'package:e_commerce/model/review_model.dart';
// import 'package:e_commerce/model/seller_model.dart';
// import 'package:http/http.dart' as http;
//
// class ApiService {
//   static const baseUrl = "https://jsonplaceholder.typicode.com";
//
//   static Future<List<Product>> fetchProducts({int start = 0, int limit = 10}) async {
//     final response = await http.get(Uri.parse("$baseUrl/posts?_start=$start&_limit=$limit"));
//     print('fff');
//     if (response.statusCode == 200) {
//       final List data = jsonDecode(response.body);
// print('data${data}');
//       return data.map((e) => Product.fromJson(e)).toList();
//     } else {
//       throw Exception("Failed to load products");
//     }
//   }
//
//   static Future<List<Seller>> fetchSellers() async {
//     final response = await http.get(Uri.parse("$baseUrl/users"));
//     if (response.statusCode == 200) {
//       final List data = jsonDecode(response.body);
//       return data.map((e) => Seller.fromJson(e)).toList();
//     } else {
//       throw Exception("Failed to load sellers");
//     }
//   }
//
//   static Future<List<Review>> fetchReviews(int productId) async {
//     final response = await http.get(Uri.parse("$baseUrl/comments?postId=$productId"));
//     if (response.statusCode == 200) {
//       final List data = jsonDecode(response.body);
//       return data.map((e) => Review.fromJson(e)).toList();
//     } else {
//       throw Exception("Failed to load reviews");
//     }
//   }
// }
import 'dart:convert';
import 'package:e_commerce/model/product_model.dart';
import 'package:e_commerce/model/seller_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const baseUrl = 'https://jsonplaceholder.typicode.com';

  static Future<List<Product>> fetchProducts({int? start , int? limit}) async {
    final uri = Uri.parse('$baseUrl/posts?_start=$start&_limit=$limit');
    print('📡 GET $uri');

    final resp = await http.get(
      uri,
      headers: {
        "Accept": "application/json",
        "User-Agent": "FlutterApp",
      },
    );

    print('➡ status ${resp.statusCode}');
    if (resp.statusCode == 200) {
      final List data = jsonDecode(resp.body) as List;
      return data.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load products: ${resp.statusCode}');
    }
  }

  static Future<List<Seller>> fetchSellers() async {
    final uri = Uri.parse('$baseUrl/users');
    print('📡 GET $uri');
    //final resp = await http.get(uri);
    final resp = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "User-Agent": "FlutterApp",
        },);
    print('➡ status ${resp.statusCode}');
    if (resp.statusCode == 200) {
      final List data = jsonDecode(resp.body) as List;
      return data.map((e) => Seller.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load sellers: ${resp.statusCode}');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchReviews(int postId) async {
    final uri = Uri.parse('$baseUrl/comments?postId=$postId');
    //final resp = await http.get(uri);
    final resp = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "User-Agent": "FlutterApp",
        }, );
    if (resp.statusCode == 200) {
      final List data = jsonDecode(resp.body) as List;
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load comments');
    }
  }
  static const String favKey = "favourite_products";

  static Future<void> saveFavourites(List<Product> favourites) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList =
    favourites.map((product) => jsonEncode(product.toJson())).toList();
    await prefs.setStringList(favKey, jsonList);
  }

  /// Load favourites from local storage
  static Future<List<Product>> loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(favKey) ?? [];
    return jsonList
        .map((jsonStr) => Product.fromJson(jsonDecode(jsonStr)))
        .toList();
  }

}

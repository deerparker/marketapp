import 'dart:convert';
import 'package:http/http.dart' as http;
import '../lib/core/constants.dart';

void main() async {
  final url = Uri.parse(
    '${AppConstants.apiBaseUrl}/store/products?fields=+seller,variants.*,images.*,options.*',
  );
  print('Fetching $url...');
  try {
    final response = await http.get(
      url,
      headers: {'x-publishable-api-key': AppConstants.publishableApiKey},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final products = data['products'] as List;
      if (products.isNotEmpty) {
        print('Found ${products.length} products.');
        bool foundSeller = false;
        for (var p in products) {
          if (p.containsKey('seller') && p['seller'] != null) {
            print('Found product with seller: ${p['title']}');
            JsonEncoder encoder = JsonEncoder.withIndent('  ');
            print(encoder.convert(p['seller']));
            foundSeller = true;
            break;
          }
        }
        if (!foundSeller) {
          print('No products with seller field found in the first batch.');
          // Print keys of the first product to be sure
          print('First product keys: ${products.first.keys.toList()}');
        }
      } else {
        print('No products found.');
      }
    } else {
      print('Error: ${response.statusCode}');
      print(response.body);
    }
  } catch (e) {
    print('Exception: $e');
  }
}

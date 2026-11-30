import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product_info.dart';

class LookupException implements Exception {
  const LookupException(this.message);

  final String message;
}

class OpenFoodFactsService {
  OpenFoodFactsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _host = 'world.openfoodfacts.org';
  static const _userAgent = 'Gondola/1.0 (trabalho academico - UPF)';
  static final _barcodePattern = RegExp(r'^\d{8,14}$');

  Future<ProductInfo?> findByBarcode(String barcode) async {
    if (!_barcodePattern.hasMatch(barcode)) {
      throw const LookupException('Código de barras inválido. Use de 8 a 14 dígitos.');
    }
    final uri = Uri.https(_host, '/api/v2/product/$barcode.json', {'fields': 'product_name,brands'});
    try {
      final response = await _client
          .get(uri, headers: {'User-Agent': _userAgent})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 404) return null;
      if (response.statusCode != 200) {
        throw const LookupException('Serviço indisponível no momento. Tente novamente.');
      }
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (json['status'] != 1) return null;
      final product = json['product'] as Map<String, dynamic>?;
      final name = (product?['product_name'] as String?)?.trim();
      if (name == null || name.isEmpty) return null;
      final brand = (product?['brands'] as String?)?.split(',').first.trim();
      return ProductInfo(name: name, brand: brand == null || brand.isEmpty ? null : brand);
    } on TimeoutException {
      throw const LookupException('A consulta demorou demais. Verifique a conexão.');
    } on http.ClientException {
      throw const LookupException('Sem conexão com a internet.');
    } on FormatException {
      throw const LookupException('Resposta inesperada do serviço.');
    }
  }

  void dispose() => _client.close();
}

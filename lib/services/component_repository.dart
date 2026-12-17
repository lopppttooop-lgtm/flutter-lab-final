import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/pc_component.dart';

/// Data layer encapsulating all REST API CRUD calls.
/// Widgets never call http directly; all network I/O lives in this repository.
class ComponentRepository {
  ComponentRepository({http.Client? client})
      : _client = client ?? http.Client();

  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  final http.Client _client;

  /// READ (GET list): retrieves the list of components from the REST API.
  Future<List<PcComponent>> fetchComponents({int limit = 15}) async {
    final Uri uri = Uri.parse('$_baseUrl?_limit=$limit');
    final http.Response response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load components (HTTP ${response.statusCode}).',
      );
    }

    final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map(
          (dynamic item) => PcComponent.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  /// READ (GET one): retrieves a single component by its ID.
  Future<PcComponent> fetchComponentById(int id) async {
    final Uri uri = Uri.parse('$_baseUrl/$id');
    final http.Response response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load component #$id (HTTP ${response.statusCode}).',
      );
    }

    final Map<String, dynamic> decoded =
        jsonDecode(response.body) as Map<String, dynamic>;
    return PcComponent.fromJson(decoded);
  }

  /// CREATE (POST): creates a new component on the REST API.
  Future<PcComponent> createComponent(PcComponent component) async {
    final Uri uri = Uri.parse(_baseUrl);
    final http.Response response = await _client.post(
      uri,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(component.toJson()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception(
        'Failed to create component (HTTP ${response.statusCode}).',
      );
    }

    final Map<String, dynamic> decoded =
        jsonDecode(response.body) as Map<String, dynamic>;
    return PcComponent.fromJson(decoded);
  }

  /// UPDATE (PUT): updates an existing component on the REST API.
  Future<PcComponent> updateComponent(PcComponent component) async {
    final Uri uri = Uri.parse('$_baseUrl/${component.id}');
    final http.Response response = await _client.put(
      uri,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(component.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update component #${component.id} (HTTP ${response.statusCode}).',
      );
    }

    final Map<String, dynamic> decoded =
        jsonDecode(response.body) as Map<String, dynamic>;
    return PcComponent.fromJson(decoded);
  }

  /// DELETE (DELETE): removes a component by its ID on the REST API.
  Future<void> deleteComponent(int id) async {
    final Uri uri = Uri.parse('$_baseUrl/$id');
    final http.Response response = await _client.delete(uri);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
        'Failed to delete component #$id (HTTP ${response.statusCode}).',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../contract/services.dart';
import '../models/doctor.dart';


class HttpDoctorApi implements DoctorApi {
  final http.Client _client;

  HttpDoctorApi({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final response = await _client.get(
      Uri.parse('https://api.npoint.io/d5efefdc4ac87721263d'),
    );
     //error handling
    if (response.statusCode != 200) {
      throw Exception('Failed to load doctors');
    }

    final List<dynamic> data = jsonDecode(response.body);

    return data.map((item) {
      return Doctor.fromJson(item as Map<String, dynamic>);
    }).toList();
  }
}

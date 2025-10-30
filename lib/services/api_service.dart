import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/hotel_model.dart';

class ApiService {
  final String baseUrl = 'https://api.mytravaly.com/public/v1/';
  final String authToken = '71523fdd8d26f585315b4233e39d9263';

  Future<String> _getVisitorToken() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('visitorToken');
    if (savedToken != null) return savedToken;

    final url = Uri.parse(baseUrl);
    final body = {
      "action": "deviceRegister",
      "deviceRegister": {
        "deviceModel": "motorola edge 50 fusion",
        "deviceFingerprint":
            "motorola/EDGE50FUSION/EDGE50FUSION:14/UQ1A.240205.004/1.0:user/release-keys",
        "deviceBrand": "motorola",
        "deviceId": "EDGE50FUSION",
        "deviceName": "motorola edge 50 fusion",
        "deviceManufacturer": "motorola",
        "deviceProduct": "edge50fusion",
        "deviceSerialNumber": "unknown",
      },
    };

    final response = await http.post(
      url,
      headers: {'authtoken': authToken, 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);
    if (data['status'] == true && data['data'] != null) {
      final visitorToken = data['data']['visitorToken'];
      await prefs.setString('visitorToken', visitorToken);
      return visitorToken;
    } else {
      throw Exception(" Failed to register device: ${response.body}");
    }
  }

  Future<List<Hotel>> fetchHotels({int page = 1}) async {
    final visitorToken = await _getVisitorToken();
    final url = Uri.parse(baseUrl);

    final body = {
      "action": "popularStay",
      "popularStay": {
        "limit": 10,
        "page": page,
        "entityType": "Any",
        "filter": {
          "searchType": "byCountry",
          "searchTypeInfo": {"country": "India"},
        },
        "currency": "INR",
      },
    };

    final response = await http.post(
      url,
      headers: {
        'authtoken': authToken,
        'visitortoken': visitorToken,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final jsonBody = json.decode(response.body);

      final List hotels = jsonBody['data'] ?? [];
      return hotels.map((e) => Hotel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch hotels: ${response.body}');
    }
  }

  Future<List<Hotel>> searchHotels(String query) async {
    final visitorToken = await _getVisitorToken();
    final url = Uri.parse(baseUrl);

    final body = {
      "action": "searchAutoComplete",
      "searchAutoComplete": {
        "inputText": query,
        "searchType": [
          "byCity",
          "byState",
          "byCountry",
          "byRandom",
          "byPropertyName",
        ],
        "limit": 10,
      },
    };

    final response = await http.post(
      url,
      headers: {
        'authtoken': authToken,
        'visitortoken': visitorToken,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final jsonBody = json.decode(response.body);
      final data = jsonBody['data'];

      print(jsonBody);

      if (data is Map<String, dynamic> && data['autoCompleteList'] != null) {
        final autoList = data['autoCompleteList'] as Map<String, dynamic>;
        final List<dynamic> allResults = [];

        for (var section in autoList.values) {
          if (section is Map<String, dynamic> &&
              section['present'] == true &&
              section['listOfResult'] is List) {
            allResults.addAll(section['listOfResult']);
          }
        }

        return allResults.map((e) {
          final address = e['address'] ?? {};
          return Hotel(
            propertyCode: e['searchArray']?['query']?[0]?.toString() ?? '',
            name: e['valueToDisplay'] ?? e['propertyName'] ?? 'Unknown',
            city: address['city'] ?? '',
            star: 0,
            price: 'N/A',
            imageUrl: '',
            showDetails: false,
          );
        }).toList();
      } else {
        throw Exception('Unexpected search response structure');
      }
    } else {
      throw Exception(' Search failed: ${response.body}');
    }
  }
}

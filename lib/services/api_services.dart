import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://cmr247.loca.lt/hms/masterdata/get_lab_tests";
  static const String createUrl = "https://cmr247.loca.lt/hms/masterdata/create_lab_test";

  static Future<List<LabTest>> getLabTests() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      print(response.body);
      List data = jsonDecode(response.body);
      return data.map((e) => LabTest.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load lab tests");
    }
  }

  static Future<bool> createLabTest({
    required String testName,
    required String testCode,
    required String description,
    required int specimenType,
    required int container,
    required String volumeMl,
    required String method,
    required int price,
    required int orderOfDraw,
    required String instrument,
    required String additive,
    required String instruction,
    required String referenceRange,
    required String status,
    required List<Map<String, dynamic>> subTests,
    File? document,
  }) async {
    final Uri url = Uri.parse(createUrl);

    // 1. Handle the Image File (Base64 Encoding for JSON)
    String? base64Image;
    if (document != null) {
      List<int> imageBytes = await document.readAsBytes();
      base64Image = base64Encode(imageBytes);
    }

    // 2. Construct the JSON Payload (Integers remain integers!)
    final Map<String, dynamic> payload = {
      'test_name': testName,
      'test_code': testCode,
      'description': description,
      'specimen_type': specimenType,
      'container': container,
      'volume_ml': volumeMl,
      'method': method,
      'price': price,
      'order_of_draw': orderOfDraw,
      'instrument': instrument,
      'additive': additive,
      'instruction': instruction,
      'reference_range': referenceRange,
      'status': status,
      'sub_tests': subTests,
      // if (base64Image != null) 'document': base64Image,
    };

    print("URL : $url");
    print("Sending Request...");

    try {
      // 3. Send as Standard HTTP POST with JSON headers
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(payload),
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("API Error: $e");
      return false;
    }
  }
}

class LabTest {
  final int id;
  final String testName;
  final String testCode;
  final String description;
  final int specimenType;
  final int container;
  final String volumeMl;
  final String method;
  final int price;
  final String orderOfDraw;
  final String instrument;
  final String additive;
  final String instruction;
  final String referenceRange;
  final String document;
  final String status;
  final List<SubTest> subTests;

  LabTest({
    required this.id,
    required this.testName,
    required this.testCode,
    required this.description,
    required this.specimenType,
    required this.container,
    required this.volumeMl,
    required this.method,
    required this.price,
    required this.orderOfDraw,
    required this.instrument,
    required this.additive,
    required this.instruction,
    required this.referenceRange,
    required this.document,
    required this.status,
    required this.subTests,
  });

  factory LabTest.fromJson(Map<String, dynamic> json) {
    return LabTest(
      id: json['id'],
      testName: json['test_name'],
      testCode: json['test_code'],
      description: json['description'],
      specimenType: json['specimen_type'],
      container: json['container'],
      volumeMl: json['volume_ml'],
      method: json['method'],
      price: json['price'],
      orderOfDraw: json['order_of_draw'],
      instrument: json['instrument'],
      additive: json['additive'],
      instruction: json['instruction'],
      referenceRange: json['reference_range'],
      document: json['document'] ?? "", // Added null fallback just in case
      status: json['status'],
      subTests: (json['sub_tests'] as List)
          .map((e) => SubTest.fromJson(e))
          .toList(),
    );
  }
}

class SubTest {
  final int id;
  final String subTestName;
  final String subOptions;
  final String subChild;

  SubTest({
    required this.id,
    required this.subTestName,
    required this.subOptions,
    required this.subChild,
  });

  factory SubTest.fromJson(Map<String, dynamic> json) {
    return SubTest(
      id: json['id'],
      subTestName: json['sub_test_name'],
      subOptions: json['sub_options'],
      subChild: json['sub_child'],
    );
  }
}
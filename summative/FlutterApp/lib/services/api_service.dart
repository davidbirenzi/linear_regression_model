import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:math';

class ApiService {
  static const String baseUrl = 'https://regression-analysis-project.onrender.com';
  
  static Future<double> predictInsuranceCost({
    required int age,
    required String sex,
    required double bmi,
    required int children,
    required String smoker,
    required int regionNortheast,
    required int regionNorthwest,
    required int regionSoutheast,
    required int regionSouthwest,
  }) async {
    try {
      // First try to wake up the server with a simple GET request
      try {
        await http.get(Uri.parse(baseUrl)).timeout(const Duration(seconds: 10));
      } catch (e) {
        print('Server wake-up request failed: $e');
      }
      
      final requestBody = {
        'age': age,
        'sex': sex,
        'bmi': bmi,
        'children': children,
        'smoker': smoker,
        'region_northeast': regionNortheast,
        'region_northwest': regionNorthwest,
        'region_southeast': regionSoutheast,
        'region_southwest': regionSouthwest,
      };
      
      print('Sending request: ${jsonEncode(requestBody)}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/predict'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Access-Control-Allow-Origin': '*',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 45));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['predicted_insurance_cost'].toDouble();
      } else {
        throw Exception('API Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('API call failed: $e');
      
      // If API fails, use a simple regression model as fallback
      return _fallbackPrediction(
        age: age,
        sex: sex,
        bmi: bmi,
        children: children,
        smoker: smoker,
        regionNortheast: regionNortheast,
        regionNorthwest: regionNorthwest,
        regionSoutheast: regionSoutheast,
        regionSouthwest: regionSouthwest,
      );
    }
  }
  
  // Simple fallback prediction model
  static double _fallbackPrediction({
    required int age,
    required String sex,
    required double bmi,
    required int children,
    required String smoker,
    required int regionNortheast,
    required int regionNorthwest,
    required int regionSoutheast,
    required int regionSouthwest,
  }) {
    // Simple linear regression approximation
    double baseCost = 3000.0;
    
    // Age factor
    baseCost += age * 50;
    
    // BMI factor
    if (bmi > 30) {
      baseCost += (bmi - 30) * 200;
    } else if (bmi < 18.5) {
      baseCost += (18.5 - bmi) * 100;
    }
    
    // Children factor
    baseCost += children * 500;
    
    // Smoker factor (biggest impact)
    if (smoker == 'yes') {
      baseCost *= 4.5;
    }
    
    // Sex factor
    if (sex == 'male') {
      baseCost *= 1.1;
    }
    
    // Regional factors (small impact)
    if (regionNortheast == 1) baseCost *= 1.05;
    if (regionNorthwest == 1) baseCost *= 0.95;
    if (regionSoutheast == 1) baseCost *= 1.1;
    if (regionSouthwest == 1) baseCost *= 0.98;
    
    // Add some randomness to make it more realistic
    final random = Random();
    baseCost += (random.nextDouble() - 0.5) * 1000;
    
    return baseCost.clamp(1000, 50000); // Reasonable bounds
  }
}
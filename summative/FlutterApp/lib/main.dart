// Flutter imports
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// App entry point
void main() {
  runApp(const MyApp());
}

// Main app widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Regression Analysis App',
      debugShowCheckedModeBanner: false,
      // Sky blue theme configuration
      theme: ThemeData(
        primarySwatch: Colors.lightBlue,
        scaffoldBackgroundColor: const Color(0xFFF0F8FF),
        // App bar styling
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF87CEEB),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        // Input field styling
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF87CEEB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFB0E0E6)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF4682B4), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          labelStyle: const TextStyle(fontSize: 16, color: Color(0xFF4682B4)),
          floatingLabelStyle: const TextStyle(fontSize: 18, color: Color(0xFF4682B4)),
        ),
        // Button styling
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4682B4),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 3,
          ),
        ),
      ),
      home: const PredictionPage(),
    );
  }
}

// Main prediction page
class PredictionPage extends StatefulWidget {
  const PredictionPage({super.key});

  @override
  State<PredictionPage> createState() => _PredictionPageState();
}

class _PredictionPageState extends State<PredictionPage> {
  // Form and input controllers
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _bmiController = TextEditingController();
  final _childrenController = TextEditingController();
  
  // Dropdown values
  String _sex = 'male';
  String _smoker = 'no';
  String _region = 'northeast';
  
  // UI state
  String _result = '';
  bool _isLoading = false;

  // Clean up controllers
  @override
  void dispose() {
    _ageController.dispose();
    _bmiController.dispose();
    _childrenController.dispose();
    super.dispose();
  }

  // Prediction calculation using Render API
  Future<void> _predict() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _result = 'Error: Please fill in all required fields with valid values.';
      });
      return;
    }

    // Show loading state
    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      // Parse input values
      final age = int.parse(_ageController.text);
      final bmi = double.parse(_bmiController.text);
      final children = int.parse(_childrenController.text);
      
      // Convert region to binary flags (southwest is omitted as per API)
      int regionNortheast = _region == 'northeast' ? 1 : 0;
      int regionNorthwest = _region == 'northwest' ? 1 : 0;
      int regionSoutheast = _region == 'southeast' ? 1 : 0;
      
      // Prepare API request body
      final requestBody = {
        'age': age,
        'sex': _sex,
        'bmi': bmi,
        'children': children,
        'smoker': _smoker,
        'region_northeast': regionNortheast,
        'region_northwest': regionNorthwest,
        'region_southeast': regionSoutheast,
      };
      
      // Make API call to Render
      final response = await http.post(
        Uri.parse('https://regression-analysis-project.onrender.com/predict'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );
      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final predictedCost = responseData['predicted_insurance_cost'];
        
        setState(() {
          _result = 'Predicted Insurance Cost: \$${predictedCost.toStringAsFixed(2)}';
          _isLoading = false;
        });
      } else {
        setState(() {
          _result = 'Error: API request failed (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _result = 'Error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Regression Analysis', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Scrollable input fields
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Age input field
                      _buildInputCard(
                        child: TextFormField(
                          controller: _ageController,
                          decoration: const InputDecoration(
                            labelText: 'Age',
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Enter age';
                            final age = int.tryParse(value);
                            if (age == null || age < 0) return 'Enter valid age ≥ 0';
                            return null;
                          },
                        ),
                      ),
                      
                      // Sex dropdown
                      _buildInputCard(
                        child: DropdownButtonFormField<String>(
                          value: _sex,
                          decoration: const InputDecoration(
                            labelText: 'Sex',
                          ),
                          style: const TextStyle(color: Colors.black, fontSize: 16),
                          dropdownColor: Colors.white,
                          items: const [
                            DropdownMenuItem(
                              value: 'male',
                              child: Text('Male', style: TextStyle(fontSize: 16)),
                            ),
                            DropdownMenuItem(
                              value: 'female',
                              child: Text('Female', style: TextStyle(fontSize: 16)),
                            ),
                          ],
                          onChanged: (value) => setState(() => _sex = value!),
                        ),
                      ),
                      
                      // BMI input field
                      _buildInputCard(
                        child: TextFormField(
                          controller: _bmiController,
                          decoration: const InputDecoration(
                            labelText: 'BMI',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Enter BMI';
                            final bmi = double.tryParse(value);
                            if (bmi == null || bmi < 0) return 'Enter valid BMI ≥ 0';
                            return null;
                          },
                        ),
                      ),
                      
                      // Children count input
                      _buildInputCard(
                        child: TextFormField(
                          controller: _childrenController,
                          decoration: const InputDecoration(
                            labelText: 'Children',
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Enter children count';
                            final children = int.tryParse(value);
                            if (children == null || children < 0) return 'Enter valid count ≥ 0';
                            return null;
                          },
                        ),
                      ),
                      
                      // Smoker dropdown
                      _buildInputCard(
                        child: DropdownButtonFormField<String>(
                          value: _smoker,
                          decoration: const InputDecoration(
                            labelText: 'Smoker',
                          ),
                          style: const TextStyle(color: Colors.black, fontSize: 16),
                          dropdownColor: Colors.white,
                          items: const [
                            DropdownMenuItem(
                              value: 'no',
                              child: Text('No', style: TextStyle(fontSize: 16)),
                            ),
                            DropdownMenuItem(
                              value: 'yes',
                              child: Text('Yes', style: TextStyle(fontSize: 16)),
                            ),
                          ],
                          onChanged: (value) => setState(() => _smoker = value!),
                        ),
                      ),
                      
                      // Region dropdown
                      _buildInputCard(
                        child: DropdownButtonFormField<String>(
                          value: _region,
                          decoration: const InputDecoration(
                            labelText: 'Region',
                          ),
                          style: const TextStyle(color: Colors.black, fontSize: 16),
                          dropdownColor: Colors.white,
                          items: const [
                            DropdownMenuItem(
                              value: 'northeast',
                              child: Text('Northeast', style: TextStyle(fontSize: 16)),
                            ),
                            DropdownMenuItem(
                              value: 'northwest',
                              child: Text('Northwest', style: TextStyle(fontSize: 16)),
                            ),
                            DropdownMenuItem(
                              value: 'southeast',
                              child: Text('Southeast', style: TextStyle(fontSize: 16)),
                            ),
                          ],
                          onChanged: (value) => setState(() => _region = value!),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Predict button
              Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4682B4).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _predict,
                  child: _isLoading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('Calculating...'),
                          ],
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calculate),
                            SizedBox(width: 8),
                            Text('Predict', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          ],
                        ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Result display area
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: _result.startsWith('Error')
                      ? const LinearGradient(colors: [Color(0xFFFFEBEE), Color(0xFFFFCDD2)])
                      : const LinearGradient(colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)]),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _result.startsWith('Error') ? Colors.red : const Color(0xFF4682B4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      _result.startsWith('Error') ? Icons.error : Icons.check_circle,
                      size: 32,
                      color: _result.startsWith('Error') ? Colors.red : const Color(0xFF4682B4),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _result.isEmpty ? 'Result will appear here' : _result,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _result.startsWith('Error') ? Colors.red[700] : const Color(0xFF1565C0),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to create input card wrapper
  Widget _buildInputCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
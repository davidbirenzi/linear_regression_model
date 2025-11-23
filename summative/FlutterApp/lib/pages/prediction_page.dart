import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

class PredictionPage extends StatefulWidget {
  const PredictionPage({super.key});

  @override
  State<PredictionPage> createState() => _PredictionPageState();
}

class _PredictionPageState extends State<PredictionPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _bmiController = TextEditingController();
  final _childrenController = TextEditingController();
  
  String _sex = 'male';
  String _smoker = 'no';
  String _region = 'northeast';
  
  String _result = '';
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _ageController.dispose();
    _bmiController.dispose();
    _childrenController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      final age = int.parse(_ageController.text);
      final bmi = double.parse(_bmiController.text);
      final children = int.parse(_childrenController.text);

      // Set region flags
      int regionNortheast = _region == 'northeast' ? 1 : 0;
      int regionNorthwest = _region == 'northwest' ? 1 : 0;
      int regionSoutheast = _region == 'southeast' ? 1 : 0;
      int regionSouthwest = _region == 'southwest' ? 1 : 0;

      setState(() {
        _result = 'Connecting to server... This may take a moment if the server is sleeping.';
      });

      final cost = await ApiService.predictInsuranceCost(
        age: age,
        sex: _sex,
        bmi: bmi,
        children: children,
        smoker: _smoker,
        regionNortheast: regionNortheast,
        regionNorthwest: regionNorthwest,
        regionSoutheast: regionSoutheast,
        regionSouthwest: regionSouthwest,
      );

      setState(() {
        _result = 'Predicted Insurance Cost: \$${cost.toStringAsFixed(2)}';
      });
    } catch (e) {
      setState(() {
        _result = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Insurance Prediction',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2E7D32).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.calculate_rounded,
                        size: 40,
                        color: Colors.white,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Enter Your Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Fill in the details below to get your prediction',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Form fields in cards
                _buildInputCard(
                  child: TextFormField(
                    controller: _ageController,
                    decoration: const InputDecoration(
                      labelText: 'Age',
                      hintText: 'Enter your age',
                      prefixIcon: Icon(Icons.cake_rounded),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your age';
                      }
                      final age = int.tryParse(value);
                      if (age == null || age < 18 || age > 100) {
                        return 'Please enter a valid age (18-100)';
                      }
                      return null;
                    },
                  ),
                ),
                
                _buildInputCard(
                  child: DropdownButtonFormField<String>(
                    value: _sex,
                    decoration: const InputDecoration(
                      labelText: 'Gender',
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'male', child: Text('Male')),
                      DropdownMenuItem(value: 'female', child: Text('Female')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _sex = value!;
                      });
                    },
                  ),
                ),
                
                _buildInputCard(
                  child: TextFormField(
                    controller: _bmiController,
                    decoration: const InputDecoration(
                      labelText: 'BMI (Body Mass Index)',
                      hintText: 'e.g., 25.5',
                      prefixIcon: Icon(Icons.monitor_weight_rounded),
                      suffixText: 'kg/m²',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your BMI';
                      }
                      final bmi = double.tryParse(value);
                      if (bmi == null || bmi < 10 || bmi > 50) {
                        return 'Please enter a valid BMI (10-50)';
                      }
                      return null;
                    },
                  ),
                ),
                
                _buildInputCard(
                  child: TextFormField(
                    controller: _childrenController,
                    decoration: const InputDecoration(
                      labelText: 'Number of Children',
                      hintText: '0',
                      prefixIcon: Icon(Icons.child_care_rounded),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter number of children';
                      }
                      final children = int.tryParse(value);
                      if (children == null || children < 0 || children > 10) {
                        return 'Please enter a valid number (0-10)';
                      }
                      return null;
                    },
                  ),
                ),
                
                _buildInputCard(
                  child: DropdownButtonFormField<String>(
                    value: _smoker,
                    decoration: const InputDecoration(
                      labelText: 'Smoking Status',
                      prefixIcon: Icon(Icons.smoking_rooms_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'no', child: Text('Non-smoker')),
                      DropdownMenuItem(value: 'yes', child: Text('Smoker')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _smoker = value!;
                      });
                    },
                  ),
                ),
                
                _buildInputCard(
                  child: DropdownButtonFormField<String>(
                    value: _region,
                    decoration: const InputDecoration(
                      labelText: 'Region',
                      prefixIcon: Icon(Icons.location_on_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'northeast', child: Text('Northeast')),
                      DropdownMenuItem(value: 'northwest', child: Text('Northwest')),
                      DropdownMenuItem(value: 'southeast', child: Text('Southeast')),
                      DropdownMenuItem(value: 'southwest', child: Text('Southwest')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _region = value!;
                      });
                    },
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Predict button
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2E7D32).withOpacity(0.3),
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
                              SizedBox(width: 12),
                              Text('Calculating...'),
                            ],
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calculate_rounded),
                              SizedBox(width: 8),
                              Text(
                                'Calculate Insurance Cost',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Result card
                if (_result.isNotEmpty)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: _result.startsWith('Error')
                          ? const LinearGradient(
                              colors: [Color(0xFFFFEBEE), Color(0xFFFFCDD2)],
                            )
                          : const LinearGradient(
                              colors: [Color(0xFFE8F5E8), Color(0xFFC8E6C9)],
                            ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _result.startsWith('Error')
                            ? const Color(0xFFE57373)
                            : const Color(0xFF4CAF50),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (_result.startsWith('Error')
                                  ? const Color(0xFFE57373)
                                  : const Color(0xFF4CAF50))
                              .withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _result.startsWith('Error')
                              ? Icons.error_rounded
                              : Icons.check_circle_rounded,
                          size: 40,
                          color: _result.startsWith('Error')
                              ? const Color(0xFFD32F2F)
                              : const Color(0xFF2E7D32),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _result.startsWith('Error') ? 'Calculation Error' : 'Prediction Result',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _result.startsWith('Error')
                                ? const Color(0xFFD32F2F)
                                : const Color(0xFF2E7D32),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _result,
                          style: TextStyle(
                            fontSize: _result.startsWith('Predicted') ? 20 : 14,
                            fontWeight: _result.startsWith('Predicted') ? FontWeight.bold : FontWeight.normal,
                            color: _result.startsWith('Error')
                                ? const Color(0xFFD32F2F)
                                : const Color(0xFF1B5E20),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildInputCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
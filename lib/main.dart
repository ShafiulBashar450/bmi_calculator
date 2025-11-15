import 'package:flutter/material.dart';

void main() {
  runApp(const BMICalculatorApp());
}

class BMICalculatorApp extends StatelessWidget {
  const BMICalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BMI Calculator',
      home: const BMICalculatorScreen(),
    );
  }
}

class BMICalculatorScreen extends StatefulWidget {
  const BMICalculatorScreen({super.key});

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen> {
  // Weight
  final TextEditingController weightController = TextEditingController();
  String weightUnit = 'kg';

  // Height
  final TextEditingController heightMeterController = TextEditingController();
  final TextEditingController heightCmController = TextEditingController();
  final TextEditingController heightFeetController = TextEditingController();
  final TextEditingController heightInchController = TextEditingController();
  String heightUnit = 'cm';

  double? bmiResult;
  String bmiCategory = '';
  Color bmiColor = Colors.grey;

  // Auto-adjust inches >= 12
  void _normalizeFeetInches() {
    double feet = double.tryParse(heightFeetController.text) ?? 0;
    double inches = double.tryParse(heightInchController.text) ?? 0;

    if (inches >= 12) {
      feet += (inches ~/ 12);
      inches = inches % 12;

      heightFeetController.text = feet.toStringAsFixed(0);
      heightInchController.text = inches.toStringAsFixed(1);
    }
  }

  void calculateBMI() {
    try {
      double weightKg = 0;

      // Weight Conversion
      if (weightUnit == 'kg') {
        weightKg = double.parse(weightController.text);
      } else {
        weightKg = double.parse(weightController.text) * 0.45359237;
      }

      double heightM = 0;

      // Height Conversion
      if (heightUnit == 'm') {
        heightM = double.parse(heightMeterController.text);
      } else if (heightUnit == 'cm') {
        heightM = (double.parse(heightCmController.text)) / 100;
      } else {
        double feet = double.parse(heightFeetController.text);
        double inch = double.parse(heightInchController.text);
        heightM = ((feet * 12) + inch) * 0.0254;
      }

      if (heightM <= 0) throw Exception('Invalid height');

      double bmi = weightKg / (heightM * heightM);
      bmiResult = double.parse(bmi.toStringAsFixed(1));

      // Category & Colors
      if (bmi < 18.5) {
        bmiCategory = 'Underweight';
        bmiColor = Colors.blue;
      } else if (bmi < 25) {
        bmiCategory = 'Normal';
        bmiColor = Colors.green;
      } else if (bmi < 30) {
        bmiCategory = 'Overweight';
        bmiColor = Colors.orange;
      } else {
        bmiCategory = 'Obese';
        bmiColor = Colors.red;
      }

      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BMI Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Weight'),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Enter weight'),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton(
                  value: weightUnit,
                  items: const [
                    DropdownMenuItem(value: 'kg', child: Text('kg')),
                    DropdownMenuItem(value: 'lb', child: Text('lb')),
                  ],
                  onChanged: (value) {
                    setState(() => weightUnit = value!);
                  },
                )
              ],
            ),
            const SizedBox(height: 25),

            const Text('Height'),
            Row(
              children: [
                DropdownButton(
                  value: heightUnit,
                  items: const [
                    DropdownMenuItem(value: 'm', child: Text('m')),
                    DropdownMenuItem(value: 'cm', child: Text('cm')),
                    DropdownMenuItem(value: 'ft', child: Text('ft + in')),
                  ],
                  onChanged: (value) {
                    setState(() => heightUnit = value!);
                  },
                )
              ],
            ),

            if (heightUnit == 'm')
              TextField(
                controller: heightMeterController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Enter height in meters'),
              ),

            if (heightUnit == 'cm')
              TextField(
                controller: heightCmController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Enter height in cm'),
              ),

            if (heightUnit == 'ft')
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: heightFeetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'Feet'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: heightInchController,
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        _normalizeFeetInches();
                      },
                      decoration: const InputDecoration(hintText: 'Inch'),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: calculateBMI,
              child: const Text('Calculate BMI'),
            ),

            const SizedBox(height: 30),
            if (bmiResult != null)
              Card(
                color: bmiColor.withOpacity(0.2),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('BMI: $bmiResult',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Chip(
                        backgroundColor: bmiColor,
                        label: Text(
                          bmiCategory,
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
n
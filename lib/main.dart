import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = "0";

  void onButtonTap(String label) {
    setState(() {
      // Starter behavior: just show whatever was tapped
      display = label;
    });
  }

  Widget calcButton(String label, {bool isOperator = false}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () => onButtonTap(label),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: isOperator ? Colors.white : null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Calculator")),
      body: SafeArea(
        child: Column(
          children: [
            // Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              alignment: Alignment.bottomRight,
              child: Text(
                display,
                style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w600),
              ),
            ),
            const Divider(height: 1),

            // Buttons (4 columns)
            Expanded(
              child: Column(
                children: [
                  Row(children: [
                    calcButton("AC"),
                    calcButton("C"),
                    calcButton("±"),
                    calcButton("÷", isOperator: true),
                  ]),
                  Row(children: [
                    calcButton("7"),
                    calcButton("8"),
                    calcButton("9"),
                    calcButton("×", isOperator: true),
                  ]),
                  Row(children: [
                    calcButton("4"),
                    calcButton("5"),
                    calcButton("6"),
                    calcButton("-", isOperator: true),
                  ]),
                  Row(children: [
                    calcButton("1"),
                    calcButton("2"),
                    calcButton("3"),
                    calcButton("+", isOperator: true),
                  ]),
                  Row(children: [
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => onButtonTap("0"),
                          child: const Text(
                            "0",
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    calcButton("=", isOperator: true),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
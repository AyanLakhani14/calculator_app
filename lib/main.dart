import 'package:flutter/material.dart';

void main() => runApp(const CalculatorRoot());

/// Root holds theme state so the whole app theme updates.
class CalculatorRoot extends StatefulWidget {
  const CalculatorRoot({super.key});

  @override
  State<CalculatorRoot> createState() => _CalculatorRootState();
}

class _CalculatorRootState extends State<CalculatorRoot> {
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    final theme = darkMode ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: CalculatorScreen(
        darkMode: darkMode,
        onToggleTheme: () => setState(() => darkMode = !darkMode),
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  final bool darkMode;
  final VoidCallback onToggleTheme;

  const CalculatorScreen({
    super.key,
    required this.darkMode,
    required this.onToggleTheme,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = "0";

  String currentInput = "";
  double? firstValue;
  String? op; // "+", "-", "*", "/"
  bool justComputed = false;

  bool _isDigit(String s) => RegExp(r'^\d$').hasMatch(s);

  String _format(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toString();
  }

  void _resetAll() {
    display = "0";
    currentInput = "";
    firstValue = null;
    op = null;
    justComputed = false;
  }

  void _clearEntry() {
    setState(() {
      currentInput = "";
      display = "0";
      justComputed = false;
    });
  }

  void _allClear() {
    setState(() {
      _resetAll();
    });
  }

  void onButtonTap(String label) {
    setState(() {
      // Start fresh if user taps a digit after "="
      if (justComputed && _isDigit(label)) {
        _resetAll();
      }

      // Digits
      if (_isDigit(label)) {
        if (currentInput == "0") {
          currentInput = label;
        } else {
          currentInput += label;
        }
        display = currentInput.isEmpty ? "0" : currentInput;
        return;
      }

      // Operators
      if (label == "+") return _handleOperator("+");
      if (label == "-") return _handleOperator("-");
      if (label == "×") return _handleOperator("*");
      if (label == "÷") return _handleOperator("/");

      // Equals
      if (label == "=") return _handleEquals();

      // C / AC
      if (label == "AC") return _allClear();
      if (label == "C") return _clearEntry();

      // ± placeholder (we’ll implement later)
      if (label == "±") return;
    });
  }

  void _handleOperator(String newOp) {
    final cur = double.tryParse(currentInput);

    // If no number typed and no firstValue yet, ignore operator
    if (cur == null && firstValue == null) return;

    // Store first operand if needed
    if (firstValue == null) {
      firstValue = cur ?? 0.0;
      op = newOp;
      currentInput = "";
      justComputed = false;
      display = _format(firstValue!);
      return;
    }

    // If we already have first + op and a second number typed, compute now
    if (op != null && currentInput.isNotEmpty) {
      final second = double.tryParse(currentInput);
      if (second == null) return;

      final result = _compute(firstValue!, second, op!);
      firstValue = result;
      display = _format(result);
      currentInput = "";
    }

    // Set/replace operator
    op = newOp;
    justComputed = false;
  }

  void _handleEquals() {
    final second = double.tryParse(currentInput);
    if (firstValue == null || op == null || second == null) return;

    final result = _compute(firstValue!, second, op!);
    display = _format(result);

    // Allow continuing from result
    currentInput = _format(result);
    firstValue = null;
    op = null;
    justComputed = true;
  }

  double _compute(double a, double b, String op) {
    switch (op) {
      case "+":
        return a + b;
      case "-":
        return a - b;
      case "*":
        return a * b;
      case "/":
        return a / b;
      default:
        return b;
    }
  }

  Widget calcButton(
    String label, {
    bool isOperator = false,
    bool isWide = false,
  }) {
    return Expanded(
      flex: isWide ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: AnimatedCalcButton(
          label: label,
          isOperator: isOperator,
          onTap: () => onButtonTap(label),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Calculator"),
        actions: [
          IconButton(
            tooltip: "Toggle theme",
            icon: Icon(widget.darkMode ? Icons.dark_mode : Icons.light_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      backgroundColor: scheme.surface,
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

            // Buttons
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
                    calcButton("0", isWide: true),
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

class AnimatedCalcButton extends StatefulWidget {
  final String label;
  final bool isOperator;
  final VoidCallback onTap;

  const AnimatedCalcButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isOperator = false,
  });

  @override
  State<AnimatedCalcButton> createState() => _AnimatedCalcButtonState();
}

class _AnimatedCalcButtonState extends State<AnimatedCalcButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final baseColor = widget.isOperator ? scheme.primary : scheme.surfaceVariant;
    final pressedColor = widget.isOperator ? scheme.primaryContainer : scheme.surfaceVariant.withOpacity(0.75);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: _pressed ? pressedColor : baseColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: _pressed
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: widget.isOperator ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

void main() => runApp(CalculatorApp());

class CalculatorApp extends StatefulWidget {
  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  bool _isDark = false; // For Theme Switching
  String _input = '';   // User input expression
  String _output = '';  // Calculation result

  // All calculator buttons
  final List<String> _buttons = [
    'AC', '⌫', '÷', '×',
    '7', '8', '9', '−',
    '4', '5', '6', '+',
    '1', '2', '3', '=',
    '0', '.',
  ];

  // Handles button presses
  void _onButtonPressed(String text) {
    setState(() {
      if (text == 'AC') {
        _input = '';
        _output = '';
      }
      else if (text == '⌫') {
        if (_input.isNotEmpty) {
          _input = _input.substring(0, _input.length - 1);
        }
      }
      else if (text == '=') {
        _calculate();
      }
      else {
        // Prevent multiple operators in a row
        if (_input.isNotEmpty &&
            '+−×÷.'.contains(text) &&
            '+−×÷.'.contains(_input[_input.length - 1])) {
          return;
        }
        _input += text;
      }
    });
  }

  // Core calculation logic
  void _calculate() {
    try {
      String expression = _input
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-');

      double result = _evaluate(expression);
      _output = result.toStringAsFixed(result.truncateToDouble() == result ? 0 : 4);
    } catch (e) {
      _output = 'Error';
    }
  }

  // Simple evaluator (no external package)
  double _evaluate(String exp) {
    // Tokenize numbers & operators
    List<String> tokens = exp.split(RegExp(r'([+\-*/])')).map((e) => e.trim()).toList();
    List<String> ops = RegExp(r'[+\-*/]').allMatches(exp).map((e) => e.group(0)!).toList();

    if (tokens.isEmpty) return 0;
    double total = double.parse(tokens[0]);

    for (int i = 0; i < ops.length; i++) {
      double next = double.tryParse(tokens[i + 1]) ?? 0;
      switch (ops[i]) {
        case '+':
          total += next;
          break;
        case '-':
          total -= next;
          break;
        case '*':
          total *= next;
          break;
        case '/':
          total = next == 0 ? double.nan : total / next;
          break;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final theme = _isDark ? ThemeData.dark() : ThemeData.light();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Calculator'),
          actions: [
            IconButton(
              icon: Icon(_isDark ? Icons.wb_sunny : Icons.dark_mode),
              tooltip: 'Toggle Theme',
              onPressed: () => setState(() => _isDark = !_isDark),
            ),
          ],
        ),
        body: Column(
          children: [
            // Display Area
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_input,
                        style: const TextStyle(fontSize: 32, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text(
                      _output,
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Buttons Grid
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.all(12),
                child: GridView.builder(
                  itemCount: _buttons.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final btn = _buttons[index];
                    final isOperator = ['÷', '×', '−', '+', '='].contains(btn);
                    return ElevatedButton(
                      onPressed: () => _onButtonPressed(btn),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isOperator
                            ? Colors.orangeAccent
                            : (_isDark ? Colors.grey[850] : Colors.grey[300]),
                        foregroundColor:
                        isOperator ? Colors.white : Colors.black87,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(16),
                      ),
                      child: Text(
                        btn,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

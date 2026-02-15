import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const CounterImageToggleApp());
}

class CounterImageToggleApp extends StatelessWidget {
  const CounterImageToggleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CW1 Counter & Toggle',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  static const String _counterKey = 'counter';
  static const String _isFirstImageKey = 'isFirstImage';

  int _counter = 0;
  int _step = 1; // Multi-step: +1, +5, +10
  bool _isDark = false;
  bool _isFirstImage = true;

  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _fadeReverse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _fadeReverse = Tween<double>(begin: 1.0, end: 0.0).animate(_fade);
    _loadState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter = prefs.getInt(_counterKey) ?? 0;
      _isFirstImage = prefs.getBool(_isFirstImageKey) ?? true;
      if (!_isFirstImage) {
        _controller.value = 1.0; // Sync controller with loaded state
      }
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_counterKey, _counter);
    await prefs.setBool(_isFirstImageKey, _isFirstImage);
  }

  Future<void> _clearState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_counterKey);
    await prefs.remove(_isFirstImageKey);
  }

  void _incrementCounter() {
    setState(() {
      _counter += _step;
      _saveState();
    });
  }

  void _decrementCounter() {
    if (_counter > 0) {
      setState(() {
        _counter -= _step;
        if (_counter < 0) _counter = 0;
        _saveState();
      });
    }
  }

  void _resetCounter() {
    setState(() {
      _counter = 0;
      _saveState();
    });
  }

  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
  }

  void _toggleImage() {
    if (_isFirstImage) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    setState(() {
      _isFirstImage = !_isFirstImage;
      _saveState();
    });
  }

  void _resetApp() {
    setState(() {
      _counter = 0;
      _isFirstImage = true;
      _controller.value = 0.0;
    });
    _clearState();
  }

  Future<void> _showResetDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Reset'),
          content: const Text(
            'Are you sure you want to clear all data? This cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Reset'),
              onPressed: () {
                _resetApp();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Color _getCounterColor() {
    if (_counter == 0) return Colors.grey;
    if (_counter < 10) return Colors.green;
    if (_counter < 50) return Colors.teal;
    if (_counter < 100) return Colors.orange;
    return Colors.red; // Bonus: color changes as counter gets higher
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('CW1 Counter & Toggle'),
          actions: [
            IconButton(
              onPressed: _toggleTheme,
              icon: Icon(_isDark ? Icons.light_mode : Icons.dark_mode),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Counter Section
                Text(
                  'Counter: $_counter',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: _getCounterColor(),
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Step: +$_step',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                // Multi-step selector
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _StepButton(
                      label: '+1',
                      isSelected: _step == 1,
                      onPressed: () => setState(() => _step = 1),
                    ),
                    const SizedBox(width: 8),
                    _StepButton(
                      label: '+5',
                      isSelected: _step == 5,
                      onPressed: () => setState(() => _step = 5),
                    ),
                    const SizedBox(width: 8),
                    _StepButton(
                      label: '+10',
                      isSelected: _step == 10,
                      onPressed: () => setState(() => _step = 10),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Increment, Decrement, Reset buttons
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _incrementCounter,
                      icon: const Icon(Icons.add),
                      label: Text('+$_step'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _counter > 0 ? _decrementCounter : null,
                      icon: const Icon(Icons.remove),
                      label: Text('-$_step'),
                    ),
                    ElevatedButton(
                      onPressed: _counter > 0 ? _resetCounter : null,
                      child: const Text('Reset Counter'),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                // Image Toggle Section with crossfade animation
                SizedBox(
                  width: 200,
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      FadeTransition(
                        opacity: _fadeReverse,
                        child: Image.asset(
                          'assets/image1.png',
                          width: 180,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                      FadeTransition(
                        opacity: _fade,
                        child: Image.asset(
                          'assets/image2.png',
                          width: 180,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _toggleImage,
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Toggle Image'),
                ),
                const SizedBox(height: 32),
                // Graduate: Reset All button
                OutlinedButton.icon(
                  onPressed: _showResetDialog,
                  icon: const Icon(Icons.delete_forever),
                  label: const Text('Reset All Data'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  const _StepButton({
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onPressed(),
    );
  }
}

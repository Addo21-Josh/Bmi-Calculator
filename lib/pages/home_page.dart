import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/bmi_calculator.dart';
import '../utils/bmi_tips.dart';
import 'history_page.dart';
import 'package:screenshot/screenshot.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class HomePage extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;

  const HomePage({super.key, required this.toggleTheme, required this.isDarkMode});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final ScreenshotController screenshotController = ScreenshotController();

  String bmiResult = '';
  String bmiCategory = '';
  String healthTip = '';

  void calculateBMI() async {
    final double? height = double.tryParse(_heightController.text);
    final double? weight = double.tryParse(_weightController.text);

    if (height != null && weight != null && height > 0 && weight > 0) {
      final bmi = BMICalculator.calculateBMI(height, weight);
      final category = BMICalculator.getBMICategory(bmi);

      final prefs = await SharedPreferences.getInstance();
      final lastDate = prefs.getString('lastDate');
      final today = DateTime.now().toString().substring(0, 10);

      if (lastDate != today) {
        await prefs.setString('lastDate', today);
        int streak = prefs.getInt('streak') ?? 0;
        streak += 1;
        await prefs.setInt('streak', streak);

        if (streak == 1) {
          showBadge('First BMI Recorded', 'You started your fitness journey!');
        } else if (streak == 7) {
          showBadge('7-Day Streak', 'One full week of health tracking!');
        } else if (bmi >= 18.5 && bmi <= 24.9) {
          showBadge('Healthy BMI', 'You’ve reached the healthy zone!');
        }
      }

      setState(() {
        bmiResult = bmi.toStringAsFixed(1);
        bmiCategory = category;
        healthTip = BMITips.getTip(category);
      });
    }
  }

  void showBadge(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('🏆 $title'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Awesome!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('BMI Calculator'),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.toggleTheme,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _heightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Height (cm)',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: calculateBMI,
              child: Text('Calculate BMI'),
            ),
            ElevatedButton.icon(
              icon: Icon(Icons.show_chart),
              label: Text('View History'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HistoryPage()),
                );
              },
            ),
            if (bmiResult.isNotEmpty) ...[
              SizedBox(height: 24),
              Screenshot(
                controller: screenshotController,
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          'Your BMI is: $bmiResult',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Category: $bmiCategory',
                          style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ElevatedButton.icon(
                icon: Icon(Icons.share),
                label: Text('Share Result'),
                onPressed: () async {
                  final image = await screenshotController.capture();
                  if (image != null) {
                    final directory = await getApplicationDocumentsDirectory();
                    final imagePath = File('${directory.path}/bmi_result.png');
                    await imagePath.writeAsBytes(image);
                    await SharePlus.instance.share(
                      ShareParams(
                        text:  'My BMI is $bmiResult – $bmiCategory!',
                      ),
                      //[XFile(imagePath.path)],
                      //text: 'My BMI is $bmiResult – $bmiCategory!',
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to capture screenshot')),
                    );
                  }
                },
              ),
            ],
            if (healthTip.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Colors.deepPurpleAccent.withAlpha((0.2 * 255).round()),
                  elevation: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: Colors.yellowAccent),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            healthTip,
                            style: TextStyle(
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
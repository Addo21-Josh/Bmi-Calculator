class BMITips {
  static Map<String, List<String>> tipsByCategory = {
    'Underweight': [
      'Increase your calorie intake with nutrient-rich foods.',
      'Add healthy snacks between meals.',
      'Include strength training to build muscle mass.',
    ],
    'Normal': [
      'Maintain a balanced diet and keep active.',
      'Keep track of your weight monthly.',
      'Stay hydrated and get enough sleep.',
    ],
    'Overweight': [
      'Incorporate 30 minutes of cardio 5x a week.',
      'Reduce sugar and processed food intake.',
      'Drink more water before meals.',
    ],
    'Obese': [
      'Consult a doctor or nutritionist for a tailored plan.',
      'Start with light walking and build up activity.',
      'Adopt a sustainable eating habit — not crash diets.',
    ],
  };

  static String getTip(String category) {
    final tips = tipsByCategory[category] ?? ['Stay healthy!'];
    tips.shuffle();
    return tips.first;
  }
}

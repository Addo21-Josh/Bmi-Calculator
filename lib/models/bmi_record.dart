class BMIRecord {
  final String date;
  final double bmi;

  BMIRecord({required this.date, required this.bmi});

  Map<String, dynamic> toMap() => {
    'date': date,
    'bmi': bmi,
  };

  static BMIRecord fromMap(Map<String, dynamic> map) => BMIRecord(
    date: map['date'],
    bmi: map['bmi'],
  );
}

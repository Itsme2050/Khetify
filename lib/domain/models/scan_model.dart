enum DiseaseSeverity { low, medium, high, critical }

class ScanResultModel {
  final String id;
  final String plantName;
  final String plantHindiName;
  final String diseaseName;
  final String diseaseHindiName;
  final double confidenceScore;
  final String description;
  final String symptoms;
  final String causes;
  final String treatment;
  final String organicTreatment;
  final String prevention;
  final DiseaseSeverity severity;
  final DateTime timestamp;
  final String? imagePath;
  final bool isHealthy;

  const ScanResultModel({
    required this.id,
    required this.plantName,
    required this.plantHindiName,
    required this.diseaseName,
    required this.diseaseHindiName,
    required this.confidenceScore,
    required this.description,
    required this.symptoms,
    required this.causes,
    required this.treatment,
    required this.organicTreatment,
    required this.prevention,
    required this.severity,
    required this.timestamp,
    this.imagePath,
    this.isHealthy = false,
  });

  // Sample healthy result
  static const healthy = ScanResultModel(
    id: '0',
    plantName: 'Tomato',
    plantHindiName: 'टमाटर',
    diseaseName: 'Healthy',
    diseaseHindiName: 'स्वस्थ',
    confidenceScore: 98.5,
    description: 'The plant appears healthy with no signs of disease.',
    symptoms: 'Normal growth, vibrant green leaves, no spots or discoloration.',
    causes: 'Good farming practices, proper nutrition, and optimal growing conditions.',
    treatment: 'Continue current practices.',
    organicTreatment: 'Apply neem cake monthly as preventive measure.',
    prevention: 'Maintain proper spacing, regular watering, and balanced fertilization.',
    severity: DiseaseSeverity.low,
    timestamp: DateTime(2026, 7, 21),
    isHealthy: true,
  );

  // Sample disease
  static const lateBlight = ScanResultModel(
    id: '1',
    plantName: 'Tomato',
    plantHindiName: 'टमाटर',
    diseaseName: 'Late Blight',
    diseaseHindiName: 'आधुनिक झुलसा',
    confidenceScore: 94.2,
    description: 'Late blight is a fungal disease caused by Phytophthora infestans. It affects tomatoes and potatoes, causing rapid decay of leaves and fruits.',
    symptoms: 'Water-soaked spots on leaves that turn brown. White fuzzy growth on underside of leaves. Dark brown lesions on stems. Firm, dark spots on fruits.',
    causes: 'Cool, wet weather conditions. Overhead irrigation. Poor air circulation. Infected seeds or transplants.',
    treatment: 'Apply copper-based fungicide every 7-10 days. Remove and destroy infected plant parts. Improve air circulation through proper spacing.',
    organicTreatment: 'Spray neem oil solution (5ml/L water). Apply baking soda solution (1 tsp/L). Use compost tea as foliar spray.',
    prevention: 'Plant resistant varieties. Ensure proper plant spacing. Water at base of plants. Practice crop rotation. Use mulch to prevent soil splash.',
    severity: DiseaseSeverity.high,
    timestamp: DateTime(2026, 7, 21),
  );

  static const samples = [healthy, lateBlight];
}

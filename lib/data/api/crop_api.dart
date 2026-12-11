import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/data/api/api_client.dart';

/// DTO for a single crop from the API
class CropApiDto {
  final String id;
  final String name;
  final String hindiName;
  final String localName;
  final String season;
  final String soilType;
  final int growingDays;
  final double waterRequirement;
  final double minTemperature;
  final double maxTemperature;
  final double minRainfall;
  final double maxRainfall;
  final String description;
  final String tips;
  final List<String> diseases;
  final double estimatedYieldPerAcre;
  final double marketPricePerKg;

  CropApiDto({
    required this.id,
    required this.name,
    required this.hindiName,
    required this.localName,
    required this.season,
    required this.soilType,
    required this.growingDays,
    required this.waterRequirement,
    required this.minTemperature,
    required this.maxTemperature,
    required this.minRainfall,
    required this.maxRainfall,
    required this.description,
    required this.tips,
    required this.diseases,
    required this.estimatedYieldPerAcre,
    required this.marketPricePerKg,
  });

  factory CropApiDto.fromJson(Map<String, dynamic> json) {
    return CropApiDto(
      id: (json['id'] ?? '').toString(),
      name: json['crop_name'] as String? ?? json['name'] as String? ?? '',
      hindiName: json['hindi_name'] as String? ?? '',
      localName: json['local_name'] as String? ?? '',
      season: json['season'] as String? ?? 'All',
      soilType: json['soil_type'] as String? ?? 'Loamy',
      growingDays: (json['growing_days'] as num?)?.toInt() ?? 120,
      waterRequirement: (json['water_requirement_mm'] as num?)?.toDouble() ?? 500,
      minTemperature: (json['min_temperature_c'] as num?)?.toDouble() ?? 15,
      maxTemperature: (json['max_temperature_c'] as num?)?.toDouble() ?? 35,
      minRainfall: (json['min_rainfall_mm'] as num?)?.toDouble() ?? 400,
      maxRainfall: (json['max_rainfall_mm'] as num?)?.toDouble() ?? 1000,
      description: json['description'] as String? ?? '',
      tips: json['growing_tips'] as String? ?? json['tips'] as String? ?? '',
      diseases: (json['common_diseases'] as List<dynamic>?)
              ?.map((d) => d.toString())
              .toList() ??
          [],
      estimatedYieldPerAcre:
          (json['yield_per_acre_kg'] as num?)?.toDouble() ?? 0,
      marketPricePerKg:
          (json['market_price_per_kg'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// API service for fetching crop data from data.gov.in
class CropApi {
  final ApiClient _client;

  CropApi()
      : _client = ApiClient(
          baseUrl: AppConstants.cropApiUrl,
        );

  /// Fetch all recommended crops for a region/season
  Future<List<CropApiDto>> getRecommendedCrops({
    String? season,
    String? soilType,
    String? state,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'api-key': 'YOUR_API_KEY', // Replace with actual data.gov.in key
        'format': 'json',
        'limit': 50,
      };

      if (season != null) queryParams['season'] = season;
      if (soilType != null) queryParams['soil_type'] = soilType;
      if (state != null) queryParams['state'] = state;

      final response = await _client.get(
        '/crop-data', // Replace with actual endpoint
        queryParameters: queryParams,
        useCache: true,
        cacheKey: 'crops_${season ?? 'all'}_${soilType ?? 'all'}',
      );

      final json = response.data as Map<String, dynamic>;
      final records = json['records'] as List<dynamic>? ?? [];

      return records
          .map((r) => CropApiDto.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Return empty list on error - caller handles fallback to sample data
      return [];
    }
  }

  /// Fetch crop by ID
  Future<CropApiDto?> getCropById(String id) async {
    try {
      final response = await _client.get(
        '/crop-data/$id',
        useCache: true,
        cacheKey: 'crop_$id',
      );

      final json = response.data as Map<String, dynamic>;
      return CropApiDto.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// Search crops by name
  Future<List<CropApiDto>> searchCrops(String query) async {
    try {
      final response = await _client.get(
        '/crop-data',
        queryParameters: {
          'api-key': 'YOUR_API_KEY',
          'format': 'json',
          'search': query,
          'limit': 20,
        },
        useCache: true,
        cacheKey: 'crop_search_$query',
      );

      final json = response.data as Map<String, dynamic>;
      final records = json['records'] as List<dynamic>? ?? [];

      return records
          .map((r) => CropApiDto.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }
}

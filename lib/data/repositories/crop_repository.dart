import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/data/api/crop_api.dart';
import 'package:khetify/domain/models/crop_model.dart';

/// Repository for crop data with API integration and local fallback
class CropRepository {
  final CropApi _api;

  CropRepository() : _api = CropApi();

  /// Get recommended crops with API-first approach, falling back to local data
  Future<List<CropModel>> getRecommendedCrops({
    String? season,
    String? soilType,
    String? state,
  }) async {
    try {
      final apiCrops = await _api.getRecommendedCrops(
        season: season,
        soilType: soilType,
        state: state,
      );

      if (apiCrops.isNotEmpty) {
        return apiCrops.map(_dtoToModel).toList();
      }
    } catch (_) {
      // API failed, fall through to sample data
    }

    // Fall back to local sample data with optional filtering
    var crops = CropModel.samples;
    if (season != null && season != 'All') {
      crops = crops.where((c) => c.season == season).toList();
    }
    if (soilType != null) {
      crops = crops.where((c) =>
          c.soilType.toLowerCase().contains(soilType.toLowerCase())).toList();
    }
    return crops;
  }

  /// Search crops with API, falling back to local filtering
  Future<List<CropModel>> searchCrops(String query) async {
    try {
      final apiResults = await _api.searchCrops(query);
      if (apiResults.isNotEmpty) {
        return apiResults.map(_dtoToModel).toList();
      }
    } catch (_) {}

    // Local fallback search
    final lowerQuery = query.toLowerCase();
    return CropModel.samples.where((crop) {
      return crop.name.toLowerCase().contains(lowerQuery) ||
          crop.hindiName.contains(query) ||
          crop.season.toLowerCase().contains(lowerQuery) ||
          crop.soilType.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get crops by season
  List<CropModel> getCropsBySeason(String season) {
    if (season == 'All') return CropModel.samples;
    return CropModel.samples.where((c) => c.season == season).toList();
  }

  /// Convert API DTO to domain model
  CropModel _dtoToModel(CropApiDto dto) {
    return CropModel(
      id: dto.id,
      name: dto.name,
      hindiName: dto.hindiName,
      localName: dto.localName,
      imageUrl: 'assets/images/crops/${dto.name.toLowerCase()}.png',
      season: dto.season,
      soilType: dto.soilType,
      growingDays: dto.growingDays,
      waterRequirement: dto.waterRequirement,
      minTemperature: dto.minTemperature,
      maxTemperature: dto.maxTemperature,
      minRainfall: dto.minRainfall,
      maxRainfall: dto.maxRainfall,
      description: dto.description,
      tips: dto.tips,
      diseases: dto.diseases,
      estimatedYieldPerAcre: dto.estimatedYieldPerAcre,
      marketPricePerKg: dto.marketPricePerKg,
    );
  }
}

/// Riverpod provider for CropRepository
final cropRepositoryProvider = Provider<CropRepository>((ref) {
  return CropRepository();
});

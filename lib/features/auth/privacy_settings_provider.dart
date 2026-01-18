import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Data sharing preference levels - how much of YOUR data is shared with sellers
enum DataShareLevel {
  anonymous, // No personal details shared with sellers
  limited, // Partial info (e.g., partial postcode, first name initial)
  extended, // More details shared (first name, full postcode area)
}

/// Privacy settings state
class PrivacySettings {
  final bool marketplaceEnabled;
  final bool marketplaceRecommendationsEnabled;
  final bool financialProductRecommendationsEnabled;
  final DataShareLevel dataShareLevel;

  const PrivacySettings({
    this.marketplaceEnabled = true,
    this.marketplaceRecommendationsEnabled = true,
    this.financialProductRecommendationsEnabled = true,
    this.dataShareLevel = DataShareLevel.anonymous,
  });

  PrivacySettings copyWith({
    bool? marketplaceEnabled,
    bool? marketplaceRecommendationsEnabled,
    bool? financialProductRecommendationsEnabled,
    DataShareLevel? dataShareLevel,
  }) {
    return PrivacySettings(
      marketplaceEnabled: marketplaceEnabled ?? this.marketplaceEnabled,
      marketplaceRecommendationsEnabled:
          marketplaceRecommendationsEnabled ??
          this.marketplaceRecommendationsEnabled,
      financialProductRecommendationsEnabled:
          financialProductRecommendationsEnabled ??
          this.financialProductRecommendationsEnabled,
      dataShareLevel: dataShareLevel ?? this.dataShareLevel,
    );
  }
}

/// Provider for privacy settings
final privacySettingsProvider =
    AsyncNotifierProvider<PrivacySettingsNotifier, PrivacySettings>(
      PrivacySettingsNotifier.new,
    );

class PrivacySettingsNotifier extends AsyncNotifier<PrivacySettings> {
  static const _keyMarketplaceEnabled = 'privacy_marketplace_enabled';
  static const _keyMarketplaceRecommendations =
      'privacy_marketplace_recommendations';
  static const _keyFinancialRecommendations =
      'privacy_financial_recommendations';
  static const _keyDataShareLevel = 'privacy_data_share_level';

  @override
  Future<PrivacySettings> build() async {
    final prefs = await SharedPreferences.getInstance();

    return PrivacySettings(
      marketplaceEnabled: prefs.getBool(_keyMarketplaceEnabled) ?? true,
      marketplaceRecommendationsEnabled:
          prefs.getBool(_keyMarketplaceRecommendations) ?? true,
      financialProductRecommendationsEnabled:
          prefs.getBool(_keyFinancialRecommendations) ?? true,
      dataShareLevel:
          DataShareLevel.values[prefs.getInt(_keyDataShareLevel) ??
              DataShareLevel.anonymous.index],
    );
  }

  Future<void> setMarketplaceEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMarketplaceEnabled, value);
    state = AsyncData(state.value!.copyWith(marketplaceEnabled: value));
  }

  Future<void> setMarketplaceRecommendationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMarketplaceRecommendations, value);
    state = AsyncData(
      state.value!.copyWith(marketplaceRecommendationsEnabled: value),
    );
  }

  Future<void> setFinancialProductRecommendationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFinancialRecommendations, value);
    state = AsyncData(
      state.value!.copyWith(financialProductRecommendationsEnabled: value),
    );
  }

  Future<void> setDataShareLevel(DataShareLevel level) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyDataShareLevel, level.index);
    state = AsyncData(state.value!.copyWith(dataShareLevel: level));
  }
}

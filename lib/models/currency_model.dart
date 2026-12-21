class CurrencyModel {
  final String code;
  final String name;
  final double buyingRate;
  final double sellingRate;
  final double changePercentage;

  CurrencyModel({
    required this.code,
    required this.name,
    required this.buyingRate,
    required this.sellingRate,
    required this.changePercentage,
  });
}

// Aşama 1 için geçici (mock) döviz verileri - Aşama 2'de canlı API bağlanacak
final List<CurrencyModel> mockCurrencies = [
  CurrencyModel(
    code: 'USD',
    name: 'ABD Doları',
    buyingRate: 35.10,
    sellingRate: 35.25,
    changePercentage: 0.42,
  ),
  CurrencyModel(
    code: 'EUR',
    name: 'Euro',
    buyingRate: 36.80,
    sellingRate: 36.98,
    changePercentage: -0.15,
  ),
  CurrencyModel(
    code: 'GBP',
    name: 'İngiliz Sterlini',
    buyingRate: 44.15,
    sellingRate: 44.40,
    changePercentage: 0.28,
  ),
  CurrencyModel(
    code: 'ALTIN',
    name: 'Gram Altın',
    buyingRate: 2980.0,
    sellingRate: 2995.0,
    changePercentage: 1.12,
  ),
];
// services/yahoo_finance_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '/screens/shrifal_screens/stock_analyst.dart';

class YahooFinanceService {
  /// Normalize symbols for Yahoo Finance (adds .NS for NSE, .BO for BSE)
  static String normalizeSymbol(String symbol) {
    symbol = symbol.trim().toUpperCase();

    // If already has suffix
    if (symbol.endsWith(".NS") || symbol.endsWith(".BO")) return symbol;

    // Simple NSE/BSE mapping
    final nseList = ["RELIANCE","TCS","INFY","HDFCBANK","ICICIBANK","INFY"];
    final bseList = ["SBIN","RELIANCE"];

    if (nseList.contains(symbol)) return "$symbol.NS";
    if (bseList.contains(symbol)) return "$symbol.BO";

    // Default fallback
    return symbol;
  }

  /// Autocomplete suggestions
  static List<String> getSuggestions(String query) {
    query = query.trim().toUpperCase();
    final allSymbols = ["RELIANCE", "TCS", "INFY", "HDFCBANK", "ICICIBANK", "SBIN"];
    return allSymbols
        .where((s) => s.startsWith(query))
        .map(normalizeSymbol)
        .toList();
  }

  /// Generic fetch for candles
  static Future<List<CandleStickSample>> fetchCandles(
      String symbol, String interval, String range) async {
    final normalized = normalizeSymbol(symbol);
    final url = Uri.parse(
      'https://query1.finance.yahoo.com/v8/finance/chart/$normalized?interval=$interval&range=$range',
    );

    final response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception("HTTP ${response.statusCode}");
    }

    final data = json.decode(response.body);
    final result = data['chart']['result']?[0];
    if (result == null) throw Exception("No data for $normalized");

    final timestamps = List<int>.from(result['timestamp'] ?? []);
    final indicators = result['indicators']?['quote']?[0];
    if (timestamps.isEmpty || indicators == null) throw Exception("Incomplete data");

    final opens = List<double>.from(indicators['open'].map((v) => (v ?? 0).toDouble()));
    final highs = List<double>.from(indicators['high'].map((v) => (v ?? 0).toDouble()));
    final lows = List<double>.from(indicators['low'].map((v) => (v ?? 0).toDouble()));
    final closes = List<double>.from(indicators['close'].map((v) => (v ?? 0).toDouble()));

    List<CandleStickSample> candles = [];
    for (int i = 0; i < timestamps.length; i++) {
      candles.add(CandleStickSample(
        time: i.toDouble(),
        open: opens[i],
        high: highs[i],
        low: lows[i],
        close: closes[i],
      ));
    }

    return candles;
  }

  /// Fetch daily candles
  static Future<List<CandleStickSample>> fetchDailyCandles(String symbol) =>
      fetchCandles(symbol, "1d", "3mo");

  /// Fetch intraday candles (5-min)
  static Future<List<CandleStickSample>> fetchIntradayCandles(String symbol) =>
      fetchCandles(symbol, "5m", "7d");
}

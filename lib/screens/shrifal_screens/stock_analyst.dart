import 'dart:math' as math;
import 'package:flutter/material.dart';
import '/services/openai_service.dart';
import '/services/gemini_service.dart';
import '/services/yahoo_finance_service.dart';
import '/services/my_analysis_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StockAnalystScreen extends StatefulWidget {
  const StockAnalystScreen({super.key});

  @override
  State<StockAnalystScreen> createState() => _StockAnalystScreenState();
}

class _StockAnalystScreenState extends State<StockAnalystScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  late TabController _tabController;

  String _selectedStock = "";
  bool _loading = false;
  bool _showIntraday = true;

  User? user;

  // GPT sections
  Map<String, String> _aiSections = {
    "fundamentals": "",
    "technicals": "",
    "news": "",
    "liveInsights": "",
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    user = FirebaseAuth.instance.currentUser;
  }

  Future<void> _analyzeStock() async {
    final stock = _controller.text.trim();
    if (stock.isEmpty) return;

    setState(() {
      _selectedStock = stock;
      _loading = true;
      _aiSections = {
        "fundamentals": "",
        "technicals": "",
        "news": "",
        "liveInsights": "",
      };
    });

    try {
      final newsData = await GeminiService.fetchRealtimeAnswer(
          "Latest financial news and updates about $stock");

      final candles = await YahooFinanceService.fetchIntradayCandles(stock);
      final closes = candles.map((c) => c.close).toList();

      final rsi = _calculateRSI(closes);
      final sma = _calculateEMA(closes, 20);
      final ema = _calculateEMA(closes, 20);
      final macd = _calculateMACD(closes);

      final techSummary = """
Last Close: ${closes.isNotEmpty ? closes.last.toStringAsFixed(2) : "N/A"}
RSI(14): ${rsi.isNotEmpty ? rsi.last.toStringAsFixed(2) : "N/A"}
SMA(20): ${sma.isNotEmpty ? sma.last.toStringAsFixed(2) : "N/A"}
EMA(20): ${ema.isNotEmpty ? ema.last.toStringAsFixed(2) : "N/A"}
MACD: ${macd["macd"]!.isNotEmpty ? macd["macd"]!.last.toStringAsFixed(2) : "N/A"}
Signal: ${macd["signal"]!.isNotEmpty ? macd["signal"]!.last.toStringAsFixed(2) : "N/A"}
Histogram: ${macd["hist"]!.isNotEmpty ? macd["hist"]!.last.toStringAsFixed(2) : "N/A"}
""";

      final gptResponse = await OpenAIService.createChatCompletion([
        {
          "role": "system",
          "content":
          "You are a world-class stock analyst. Always provide markdown output with sections and bullet points."
        },
        {
          "role": "user",
          "content": """
Analyze stock $stock.

### Latest News
$newsData

### Technical Indicators
$techSummary

Format the output exactly like this:

### Fundamentals
- Key company fundamentals

### Technicals
- Interpret RSI, SMA, EMA, MACD signals

### News & Sentiment
- Positive news points
- Negative news points
- Overall sentiment (bullish/bearish/neutral)

### Live Insights
- Short-term outlook
- Medium-term outlook
- Long-term outlook
"""
        },
      ]);

      setState(() {
        _aiSections = _parseGPTSections(gptResponse ?? "");
      });
    } catch (e) {
      setState(() {
        _aiSections = {
          "fundamentals": "❌ Error: $e",
          "technicals": "❌ Error: $e",
          "news": "❌ Error: $e",
          "liveInsights": "❌ Error: $e",
        };
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Map<String, String> _parseGPTSections(String text) {
    final Map<String, String> sections = {
      "fundamentals": "",
      "technicals": "",
      "news": "",
      "liveInsights": "",
    };

    final regex = RegExp(
        r'### (Fundamentals|Technicals|News & Sentiment|Live Insights)\s*([\s\S]*?)(?=###|$)',
        multiLine: true);
    final matches = regex.allMatches(text);

    for (final m in matches) {
      final key = m.group(1) ?? "";
      final value = m.group(2)?.trim() ?? "";
      switch (key) {
        case "Fundamentals":
          sections["fundamentals"] = value;
          break;
        case "Technicals":
          sections["technicals"] = value;
          break;
        case "News & Sentiment":
          sections["news"] = value;
          break;
        case "Live Insights":
          sections["liveInsights"] = value;
          break;
      }
    }

    return sections;
  }

  // ---------- TAB BUILDERS ----------
  Widget _buildFundamentals() => SingleChildScrollView(
    padding: const EdgeInsets.all(12),
    child: Text(_aiSections["fundamentals"]!.isNotEmpty
        ? _aiSections["fundamentals"]!
        : "Enter a stock to see fundamentals"),
  );

  Widget _buildTechnicals() {
    if (_selectedStock.isEmpty) {
      return const Center(child: Text("Enter a stock to see technicals"));
    }

    return LayoutBuilder(builder: (context, constraints) {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChoiceChip(
                label: const Text("Daily"),
                selected: !_showIntraday,
                onSelected: (_) => setState(() => _showIntraday = false),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text("5-min Intraday"),
                selected: _showIntraday,
                onSelected: (_) => setState(() => _showIntraday = true),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<CandleStickSample>>(
              future: _showIntraday
                  ? YahooFinanceService.fetchIntradayCandles(_selectedStock)
                  : YahooFinanceService.fetchDailyCandles(_selectedStock),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("❌ Error: ${snapshot.error}"));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No data available"));
                }

                final candles = snapshot.data!;
                final closes = candles.map((c) => c.close).toList();
                final rsiValues = _calculateRSI(closes);
                final macd = _calculateMACD(closes);

                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _showIntraday
                              ? "📈 Intraday (5-min) Chart"
                              : "📈 Daily Chart",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                            height: 250, child: _buildCandleChart(candles)),
                        const SizedBox(height: 20),
                        const Text("📉 RSI Indicator",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 150, child: _buildRSIChart(rsiValues)),
                        const SizedBox(height: 20),
                        const Text("📊 MACD Indicator",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 150, child: _buildMACDChart(macd)),
                        const SizedBox(height: 20),
                        Text(
                          _aiSections["technicals"]!.isNotEmpty
                              ? _aiSections["technicals"]!
                              : "No technical insights yet",
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildNews() => SingleChildScrollView(
    padding: const EdgeInsets.all(12),
    child: Text(_aiSections["news"]!.isNotEmpty
        ? _aiSections["news"]!
        : "Enter a stock to see news"),
  );

  Widget _buildAIInsights() => SingleChildScrollView(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_aiSections["liveInsights"]!.isNotEmpty
            ? _aiSections["liveInsights"]!
            : "Enter a stock to get AI insights"),
        if (_aiSections["liveInsights"]!.isNotEmpty && user != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text("Save Analysis"),
              onPressed: () async {
                await MyAnalysisService.saveAnalysis(
                    user!.uid, _selectedStock, _aiSections["liveInsights"]!);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Analysis saved!")),
                );
              },
            ),
          ),
      ],
    ),
  );

  Widget _buildMyAnalyses() {
    if (user == null) {
      return const Center(child: Text("Please log in to see saved analyses"));
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: MyAnalysisService.fetchAnalyses(user!.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final analyses = snapshot.data ?? [];
        if (analyses.isEmpty) return const Center(child: Text("No analyses saved yet"));

        return ListView.builder(
          shrinkWrap: true,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: analyses.length,
          itemBuilder: (context, index) {
            final item = analyses[index];
            final stock = item['stock'];
            final summary = item['summary'];
            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                title: Text(stock),
                subtitle: Text(summary, maxLines: 4, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    await MyAnalysisService.deleteAnalysis(user!.uid, index);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ---------- INDICATORS ----------
  List<double> _calculateRSI(List<double> closes, {int period = 14}) {
    if (closes.length < period + 1) return [];
    List<double> rsi = [];
    for (int i = period; i < closes.length; i++) {
      double gain = 0, loss = 0;
      for (int j = i - period + 1; j <= i; j++) {
        double change = closes[j] - closes[j - 1];
        if (change >= 0) gain += change;
        else loss -= change;
      }
      double rs = (loss == 0) ? 100 : (gain / period) / (loss / period);
      rsi.add(100 - (100 / (1 + rs)));
    }
    return rsi;
  }

  Map<String, List<double>> _calculateMACD(List<double> closes) {
    final ema12 = _calculateEMA(closes, 12);
    final ema26 = _calculateEMA(closes, 26);
    List<double> macdLine = [];
    for (int i = 0; i < closes.length; i++) {
      if (i < 26) macdLine.add(double.nan);
      else macdLine.add(ema12[i] - ema26[i]);
    }
    final validMacd = macdLine.where((x) => !x.isNaN).toList();
    final signalLine = _calculateEMA(validMacd, 9);
    final hist = <double>[];
    for (int i = 0; i < signalLine.length; i++) {
      hist.add(validMacd[i] - signalLine[i]);
    }
    return {
      "macd": macdLine,
      "signal": List<double>.filled(26, double.nan) + signalLine,
      "hist": List<double>.filled(26, double.nan) + hist,
    };
  }

  List<double> _calculateEMA(List<double> closes, int period) {
    if (closes.length < period) return List.filled(closes.length, double.nan);
    List<double> ema = [];
    double k = 2 / (period + 1);
    double prevEma = closes.take(period).reduce((a, b) => a + b) / period;
    ema.addAll(List<double>.filled(period - 1, double.nan));
    ema.add(prevEma);
    for (int i = period; i < closes.length; i++) {
      prevEma = closes[i] * k + prevEma * (1 - k);
      ema.add(prevEma);
    }
    return ema;
  }

  Widget _buildCandleChart(List<CandleStickSample> candles) {
    final closes = candles.map((c) => c.close).toList();
    final sma = _calculateEMA(closes, 20);
    final ema = _calculateEMA(closes, 20);
    return CandlestickChart(candles: candles, sma: sma, ema: ema);
  }

  Widget _buildRSIChart(List<double> rsiValues) {
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (int i = 0; i < rsiValues.length; i++)
                if (!rsiValues[i].isNaN) FlSpot(i.toDouble(), rsiValues[i])
            ],
            isCurved: true,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
            color: Colors.blue,
          ),
        ],
        gridData: FlGridData(show: true, horizontalInterval: 20),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 20)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
      ),
    );
  }

  Widget _buildMACDChart(Map<String, List<double>> macd) {
    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (int i = 0; i < macd["macd"]!.length; i++)
                if (!macd["macd"]![i].isNaN) FlSpot(i.toDouble(), macd["macd"]![i]),
            ],
            color: Colors.blue,
            isCurved: true,
            dotData: FlDotData(show: false),
          ),
          LineChartBarData(
            spots: [
              for (int i = 0; i < macd["signal"]!.length; i++)
                if (!macd["signal"]![i].isNaN) FlSpot(i.toDouble(), macd["signal"]![i]),
            ],
            color: Colors.red,
            isCurved: true,
            dotData: FlDotData(show: false),
          ),
        ],
        gridData: FlGridData(show: true, horizontalInterval: 1),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock Analyst"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Fundamentals"),
            Tab(text: "Technicals"),
            Tab(text: "News"),
            Tab(text: "AI Insights"),
            Tab(text: "My Analyses"),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) return const Iterable<String>.empty();
                      return YahooFinanceService.getSuggestions(textEditingValue.text);
                    },
                    onSelected: (String selection) {
                      _controller.text = selection;
                    },
                    fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
                      _controller.text = controller.text;
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: const InputDecoration(
                          hintText: "Enter stock symbol (e.g. RELIANCE, TCS)",
                          border: OutlineInputBorder(),
                        ),
                        onEditingComplete: onEditingComplete,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _analyzeStock,
                  child: const Text("Analyze"),
                ),
              ],
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          if (_selectedStock.isNotEmpty && !_loading)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Analysis for: $_selectedStock",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFundamentals(),
                _buildTechnicals(),
                _buildNews(),
                _buildAIInsights(),
                _buildMyAnalyses(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// ---------- SUPPORTING CLASSES ----------
class CandleStickSample {
  final double time, open, high, low, close;
  CandleStickSample({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
  });
}

class CandlestickChart extends StatelessWidget {
  final List<CandleStickSample> candles;
  final List<double>? sma;
  final List<double>? ema;

  const CandlestickChart({
    super.key,
    required this.candles,
    this.sma,
    this.ema,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CandlestickPainter(candles, sma, ema),
      child: Container(),
    );
  }
}

class _CandlestickPainter extends CustomPainter {
  final List<CandleStickSample> candles;
  final List<double>? sma;
  final List<double>? ema;

  _CandlestickPainter(this.candles, this.sma, this.ema);

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;
    final paint = Paint()..strokeWidth = 2;
    final candleWidth = size.width / (candles.length * 1.5);

    final maxPrice = candles.map((c) => c.high).reduce(math.max);
    final minPrice = candles.map((c) => c.low).reduce(math.min);
    double scaleY(double price) =>
        size.height - ((price - minPrice) / (maxPrice - minPrice)) * size.height;

    for (int i = 0; i < candles.length; i++) {
      final c = candles[i];
      final x = (i + 1) * candleWidth * 1.5;
      paint.color = c.close >= c.open ? Colors.green : Colors.red;
      canvas.drawLine(Offset(x, scaleY(c.low)), Offset(x, scaleY(c.high)), paint);
      canvas.drawRect(
          Rect.fromLTRB(
            x - candleWidth / 2,
            scaleY(math.max(c.open, c.close)),
            x + candleWidth / 2,
            scaleY(math.min(c.open, c.close)),
          ),
          paint);
    }

    final linePaint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (sma != null) {
      linePaint.color = Colors.blue;
      for (int i = 1; i < sma!.length; i++) {
        if (sma![i].isNaN || sma![i - 1].isNaN) continue;
        canvas.drawLine(
          Offset((i - 1) * candleWidth * 1.5, scaleY(sma![i - 1])),
          Offset(i * candleWidth * 1.5, scaleY(sma![i])),
          linePaint,
        );
      }
    }
    if (ema != null) {
      linePaint.color = Colors.orange;
      for (int i = 1; i < ema!.length; i++) {
        if (ema![i].isNaN || ema![i - 1].isNaN) continue;
        canvas.drawLine(
          Offset((i - 1) * candleWidth * 1.5, scaleY(ema![i - 1])),
          Offset(i * candleWidth * 1.5, scaleY(ema![i])),
          linePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
git remote add origin https://github.com/Harshal0110/shrifal_ai.git
import 'package:flutter/material.dart';
import 'dart:convert';
import '../../core/api_client.dart';
import '../../widgets/circular_score_indicator.dart';
import '../../widgets/rounded_card.dart';
import '../../widgets/loading_indicator.dart';

class PredictionDetailPage extends StatefulWidget {
  final String predictionId;
  const PredictionDetailPage({required this.predictionId, Key? key}) : super(key: key);
  @override
  State<PredictionDetailPage> createState() => _PredictionDetailPageState();
}

class _PredictionDetailPageState extends State<PredictionDetailPage> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final response = await ApiClient.get('/predictions/${widget.predictionId}', auth: true);
    if (response.statusCode == 200) {
      setState(() {
        _data = jsonDecode(response.body);
        _loading = false;
      });
    } else {
      setState(() {
        _error = 'Failed to fetch prediction details.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prediction Detail')),
      body: _loading
          ? const LoadingIndicator()
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
              : _data == null
                  ? const Center(child: Text('No data found.'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircularScoreIndicator(
                            score: ((_data!['risk_score'] as num?)?.toDouble() ?? 0.0) / 100,
                            label: 'Risk Score',
                          ),
                          const SizedBox(height: 24),
                          RoundedCard(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Top Features', style: TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  ...((_data!['shap_values'] as Map<String, dynamic>? ?? {}).entries.map((e) => Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(e.key),
                                          Text(e.value.toString(), style: const TextStyle(color: Colors.green)),
                                        ],
                                      ))),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          RoundedCard(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Recommendation', style: TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Text(_data!['recommendation'] ?? ''),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          RoundedCard(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Input Features', style: TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  ...((_data!['feature_input'] as Map<String, dynamic>? ?? {}).entries.map((e) => Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(e.key),
                                          Text(e.value.toString()),
                                        ],
                                      ))),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
} 
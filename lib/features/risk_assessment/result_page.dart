import 'package:flutter/material.dart';
import '../../widgets/circular_score_indicator.dart';
import '../../widgets/rounded_card.dart';
import 'risk_form_controller.dart';
import '../../core/api_client.dart';

class ResultPage extends StatefulWidget {
  final RiskResult result;
  const ResultPage({Key? key, required this.result}) : super(key: key);

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> with SingleTickerProviderStateMixin {
  bool _saving = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(_controller);
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveResult() async {
    setState(() => _saving = true);
    // Compose the data to save (you may want to adjust this to match your backend model)
    final data = {
      'risk_score': widget.result.riskScore,
      'shap_values': {for (var f in widget.result.shapValues) f['feature']: f['contribution']},
      'recommendation': widget.result.recommendation,
      'timestamp': DateTime.now().toIso8601String(),
    };
    final response = await ApiClient.post('/predictions', data, auth: true);
    setState(() => _saving = false);
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Result saved!')));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save result'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final riskScore = widget.result.riskScore;
    final shapFeatures = widget.result.shapValues;
    final recommendation = widget.result.recommendation;
    return Scaffold(
      appBar: AppBar(title: const Text('Prediction Result')),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircularScoreIndicator(score: riskScore / 100, label: 'Risk Score'),
                const SizedBox(height: 24),
                RoundedCard(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Top Features', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ...shapFeatures.map((f) => Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(f['feature'] ?? ''),
                                  Text(f['contribution'] ?? '', style: const TextStyle(color: Colors.green)),
                                ],
                              )),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                RoundedCard(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Recommendation', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(recommendation),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: SizedBox(
                    width: double.infinity,
                    key: ValueKey(_saving),
                    child: ElevatedButton.icon(
                      icon: _saving
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.save),
                      label: const Text('Save Result'),
                      onPressed: _saving ? null : _saveResult,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        textStyle: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 